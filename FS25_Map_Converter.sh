#!/bin/bash

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE}")" && pwd)"
GRLE_CONV="$SCRIPT_DIR/grleConverter.exe"

# --- AUTO-DETECT WINE / PROTON ---
PROTON_WINE=$(find "$HOME/.local/share/Steam/compatibilitytools.d" "$HOME/.config/heroic/tools" "$HOME/.local/share/Steam/steamapps/common" -path "*Proton*" -name "wine" -type f 2>/dev/null | sort -V | tail -n 1)
if [ -z "$PROTON_WINE" ] && command -v wine >/dev/null 2>&1; then
    PROTON_WINE="$(command -v wine)"
fi

# --- AUTO-DETECT GIANTS EDITOR & PREFIX ---
GE_EXE=$(python3 -c "
import os, glob
cands = []
for base in [os.path.expanduser('~/Games/Heroic/Prefixes'), os.path.expanduser('~/.local/share/Steam/steamapps/compatdata'), os.path.expanduser('~/.wine')]:
    cands.extend(glob.glob(os.path.join(base, '*', 'drive_c', 'Program Files*', 'GIANTS Software', 'GIANTS_Editor*', 'editor.exe')))
best = ''
for exe in cands:
    pfx = exe.split('/drive_c/').pop(0)
    xmls = glob.glob(os.path.join(pfx, 'drive_c/users/*/AppData/Local/GIANTS Editor*/editor.xml'))
    for x in xmls:
        t = open(x, errors='ignore').read()
        if '<gameinstallationpath>Z:' in t or '<gameinstallationpath>C:' in t:
            best = exe
            break
    if best:
        break
print(best if best else (cands[0] if cands else ''))
")
if [ -n "$GE_EXE" ]; then
    GE_PREFIX="${GE_EXE%%/drive_c/*}"
fi

if ! command -v xdotool >/dev/null 2>&1; then
    echo "Note: 'xdotool' is not installed. For hands-free auto-save install 'xdotool', otherwise press Ctrl+S in GIANTS Editor once the map is loaded."
fi

if [ ! -f "$GRLE_CONV" ]; then
    echo "ERROR: grleConverter.exe not found in $SCRIPT_DIR!"
    echo "Please download it from GIANTS Developer Network (GDN) and place it next to this script."
    exit 1
fi

if [ -z "$PROTON_WINE" ] || [ ! -f "$PROTON_WINE" ]; then
    echo "ERROR: No Wine or Proton binary found! Please install Wine, Heroic, or Steam Proton."
    exit 1
fi

if [ -z "$GE_EXE" ] || [ ! -f "$GE_EXE" ]; then
    echo "ERROR: GIANTS Editor (editor.exe) not found in Heroic, Steam, or ~/.wine prefixes!"
    exit 1
fi

NO_BACKUP=0
FILES=()
TARGETS=()

for arg in "$@"; do
    if [ "$arg" == "--no-backup" ]; then
        NO_BACKUP=1
    else
        TARGETS+=("$arg")
    fi
done

if [ ${#TARGETS[@]} -eq 0 ]; then
    TARGETS=("$SCRIPT_DIR")
fi

for target in "${TARGETS[@]}"; do
    target="${target%/}"
    if [ -d "$target" ]; then
        for z in "$target"/*.zip; do
            [ -f "$z" ] && FILES+=("$z")
        done
    elif [ -f "$target" ] && [[ "$target" == *.zip ]]; then
        FILES+=("$target")
    fi
done

if [ ${#FILES[@]} -eq 0 ]; then
    echo "No .zip files found!"
    exit 0
fi

WORK_DIR="/dev/shm/fs25_map_build_$$"
BAK_LIST=()
SUCCESS_COUNT=0
SKIP_COUNT=0
FAIL_COUNT=0

draw_bar() {
    local pct=$1
    local msg=$2
    local filled=$((pct / 5))
    printf "\r[%-20s] %3d%% - %-52s" "$(printf '#%.0s' $(seq 1 $filled 2>/dev/null))" "$pct" "$msg"
}

cleanup() {
    rm -rf "$WORK_DIR"
    rm -rf /dev/shm/fs25_map_build_* 2>/dev/null || true
    rm -rf "$GE_PREFIX/drive_c/users/"*/AppData/Local/GIANTS*/shader_cache/* 2>/dev/null || true
}
trap cleanup EXIT INT TERM

process_map() {
    local MAP_ZIP="$(realpath "$1")"
    local MAP_FILENAME="$(basename "$MAP_ZIP")"
    local OUT_ZIP="$(dirname "$MAP_ZIP")/$MAP_FILENAME"
    local BAK_ZIP="${MAP_ZIP}.bak"

    IS_MAP=$(python3 -c "
import zipfile, xml.etree.ElementTree as ET
try:
    with zipfile.ZipFile('$MAP_ZIP', 'r') as z:
        if 'modDesc.xml' not in z.namelist():
            print('')
        else:
            root = ET.fromstring(z.read('modDesc.xml'))
            m = root.find('.//map')
            print('1' if m is not None else '')
except Exception:
    print('')
")

    if [ -z "$IS_MAP" ]; then
        ((SKIP_COUNT++))
        return 0
    fi

    echo -e "\n[Map found] $MAP_FILENAME"
    rm -rf "$WORK_DIR"
    mkdir -p "$WORK_DIR/map" "$WORK_DIR/pfx"

    draw_bar 10 "Extracting map to RAM disk..."
    unzip -q "$MAP_ZIP" -d "$WORK_DIR/map" || return 1

    I3D_PATH=$(python3 -c "
import os, glob, xml.etree.ElementTree as ET

base = '$WORK_DIR/map'
md = ET.parse(os.path.join(base, 'modDesc.xml')).getroot()
m = md.find('.//map')
cfg = m.attrib.get('configFilename', '') if m is not None else ''

i3d_rel = ''
if cfg and not cfg.startswith('\$data'):
    xml_path = os.path.join(base, cfg)
    if os.path.isfile(xml_path):
        mroot = ET.parse(xml_path).getroot()
        i3d_rel = mroot.attrib.get('filename', '')
        if not i3d_rel:
            fn = mroot.find('.//filename')
            if fn is not None and fn.text:
                i3d_rel = fn.text.strip()

if i3d_rel and not i3d_rel.startswith('\$data'):
    cand = os.path.join(base, i3d_rel)
    if os.path.isfile(cand):
        print(cand)
        raise SystemExit(0)

i3ds = glob.glob(os.path.join(base, '**', '*.i3d'), recursive=True)
if i3ds:
    i3ds.sort(key=lambda p: os.path.getsize(p), reverse=True)
    print(i3ds.pop(0))
" 2>/dev/null)

    if [ -z "$I3D_PATH" ] || [ ! -f "$I3D_PATH" ]; then
        draw_bar 100 "Skipped (no custom map.i3d found)"
        echo ""
        ((SKIP_COUNT++))
        return 0
    fi

    I3D_DIR="$(dirname "$I3D_PATH")"

    HEIGHT_FIXED=$(python3 -c "
import os, re, xml.etree.ElementTree as ET

base = '$WORK_DIR/map'
i3d_root = ET.parse('$I3D_PATH').getroot()
i3d_h_ch = 6
for dl in i3d_root.findall('.//DetailLayer'):
    if dl.attrib.get('name') == 'terrainDetailHeight':
        cv = dl.attrib.get('combinedValuesChannels', '0 6 0').split()
        if len(cv) >= 2:
            i3d_h_ch = int(cv.pop(1))
        break

fixed = 0
if i3d_h_ch >= 7:
    for root_dir, _, files in os.walk(base):
        for fn in files:
            if fn.endswith('.xml'):
                p = os.path.join(root_dir, fn)
                with open(p, 'r', encoding='utf-8', errors='ignore') as f:
                    txt = f.read()
                if '<densityMapHeightTypes' in txt:
                    new_txt, n = re.subn(
                        r'(<densityMapHeightTypes[^>]*numChannels=\")([1-7])(\")',
                        lambda m: f'{m.group(1)}{i3d_h_ch}{m.group(3)}',
                        txt
                    )
                    if n > 0:
                        with open(p, 'w', encoding='utf-8') as f:
                            f.write(new_txt)
                        fixed += n
print(fixed)
")

    read -r FILE_ID CUR_CH CUR_TYPE CUR_COMP GDM_REL <<< $(python3 -c "
import xml.etree.ElementTree as ET
tree = ET.parse('$I3D_PATH')
root = tree.getroot()
fid, gdm = '', ''
for f in root.findall('.//File'):
    if 'densityMap_fruits.gdm' in f.attrib.get('filename', ''):
        fid = f.attrib['fileId']
        gdm = f.attrib['filename']
        break
for ml in root.findall('.//FoliageMultiLayer'):
    if ml.attrib.get('densityMapId') == fid:
        ch = int(ml.attrib['numChannels'])
        tc = int(ml.attrib['numTypeIndexChannels'])
        cc = int(ml.attrib.get('compressionChannels', tc))
        print(fid, ch, tc, cc, gdm)
        break
")

    NEED_FRUITS=0
    if [ -n "$CUR_TYPE" ] && [ "$CUR_TYPE" -lt 6 ]; then
        NEED_FRUITS=1
    fi

    if [ "$NEED_FRUITS" -eq 0 ] && [ "$HEIGHT_FIXED" -eq 0 ]; then
        draw_bar 100 "Skipped (Fruits & HeightTypes already expanded)"
        echo ""
        ((SKIP_COUNT++))
        return 0
    fi

    if [ "$NO_BACKUP" -eq 0 ]; then
        draw_bar 26 "Creating backup (.bak)..."
        cp "$MAP_ZIP" "$BAK_ZIP"
        BAK_LIST+=("$BAK_ZIP")
    fi

    draw_bar 32 "Tagging modDesc.xml ([ExpandedSlots] & version)..."
    python3 -c "
import re
md_path = '$WORK_DIR/map/modDesc.xml'
with open(md_path, 'r', encoding='utf-8') as f:
    content = f.read()

def bump_ver(m):
    ver = m.group(1).strip()
    if not ver.startswith('99.'):
        parts = ver.split('.')
        parts.pop(0)
        ver = '99.' + '.'.join(parts) if parts else '99.0.0.0'
    return f'<version>{ver}</version>'

content = re.sub(r'<version>(.*?)</version>', bump_ver, content, count=1)

def tag_title(m):
    block = m.group(0)
    def add_tag(t):
        lang, txt = t.group(1), t.group(2).strip()
        if '[ExpandedSlots]' not in txt and '[64Fruits]' not in txt:
            txt = f'{txt} [ExpandedSlots]'
        return f'<{lang}>{txt}</{lang}>'
    return re.sub(r'<([a-z]{2})>(.*?)</\1>', add_tag, block, flags=re.DOTALL)

content = re.sub(r'<title>.*?</title>', tag_title, content, flags=re.DOTALL)
with open(md_path, 'w', encoding='utf-8') as f:
    f.write(content)
"

    if [ "$NEED_FRUITS" -eq 1 ]; then
        NEW_CH=$((CUR_CH + 1))
        NEW_TYPE=$((CUR_TYPE + 1))
        NEW_COMP=$((CUR_COMP + 1))
        GDM_PATH="$I3D_DIR/$GDM_REL"
        PNG_PATH="${GDM_PATH%.gdm}.png"

        draw_bar 38 "Converting GDM -> PNG ($((1 << CUR_TYPE)) -> $((1 << NEW_TYPE)) slots)..."
        WINEPREFIX="$WORK_DIR/pfx" "$PROTON_WINE" "$GRLE_CONV" "$GDM_PATH" -out "$PNG_PATH" >/dev/null 2>&1 || return 1

        draw_bar 46 "Recalculating bit-shifts in PNG..."
        python3 -c "
from PIL import Image
import numpy as np

img = Image.open('$PNG_PATH')
arr = np.array(img, dtype=np.uint32)
val = arr[:, :, 0] | (arr[:, :, 1] << 8) | (arr[:, :, 2] << 16)
mask = (1 << $CUR_TYPE) - 1
fruit_type = val & mask
growth_state = val >> $CUR_TYPE
new_val = fruit_type | (growth_state << $NEW_TYPE)

out = np.zeros_like(arr, dtype=np.uint8)
out[:, :, 0] = new_val & 0xFF
out[:, :, 1] = (new_val >> 8) & 0xFF
out[:, :, 2] = (new_val >> 16) & 0xFF
Image.fromarray(out, mode='RGB').save('$PNG_PATH')
" || return 1

        draw_bar 52 "Updating map.i3d ($CUR_CH/$CUR_TYPE -> $NEW_CH/$NEW_TYPE)..."
        python3 -c "
with open('$I3D_PATH', 'r', encoding='utf-8') as f:
    txt = f.read()
old = f'densityMapId=\"$FILE_ID\" numChannels=\"$CUR_CH\" numTypeIndexChannels=\"$CUR_TYPE\" compressionChannels=\"$CUR_COMP\"'
new = f'densityMapId=\"$FILE_ID\" numChannels=\"$NEW_CH\" numTypeIndexChannels=\"$NEW_TYPE\" compressionChannels=\"$NEW_COMP\"'
assert old in txt
with open('$I3D_PATH', 'w', encoding='utf-8') as f:
    f.write(txt.replace(old, new, 1).replace('$GDM_REL', '${GDM_REL%.gdm}.png', 1))
" || return 1
        rm -f "$GDM_PATH"

        printf "saveI3D()\nexit()\n" > "$WORK_DIR/autosave.lua"

        # Ensure FS25 game installation path is set in editor.xml
        python3 -c "
import os, glob, re
game_dirs = [
    os.path.expanduser('~/.local/share/Steam/steamapps/common/Farming Simulator 25'),
    os.path.expanduser('~/Games/Heroic/Farming Simulator 25'),
    os.path.expanduser('~/Games/FarmingSimulator25')
]
gpath = next((d for d in game_dirs if os.path.isdir(d)), '')
if gpath:
    zpath = 'Z:' + gpath.rstrip('/').replace('/', chr(92)) + chr(92)
    for x in glob.glob(os.path.join('', 'drive_c/users/*/AppData/Local/GIANTS Editor*/editor.xml')):
        t = open(x, encoding='utf-8', errors='ignore').read()
        if '<gameinstallationpath></gameinstallationpath>' in t:
            open(x, 'w', encoding='utf-8').write(t.replace('<gameinstallationpath></gameinstallationpath>', f'<gameinstallationpath>{zpath}</gameinstallationpath>'))
"
        draw_bar 58 "Running GIANTS Editor (Headless Save)..."
        WINEPREFIX="$GE_PREFIX" "$PROTON_WINE" "$GE_EXE" "Z:$I3D_PATH" -script "Z:$WORK_DIR/autosave.lua" >/dev/null 2>&1 &
        GE_PID=$!

        PCT=60
        IDLE_COUNT=0
        LAST_SIZE=0
        while kill -0 $GE_PID 2>/dev/null; do
            if [ -f "$GDM_PATH" ]; then
                CUR_SIZE=$(stat -c%s "$GDM_PATH" 2>/dev/null || echo 0)
                if [ "$CUR_SIZE" -gt 1000000 ] && [ "$CUR_SIZE" -eq "$LAST_SIZE" ]; then
                    IDLE_COUNT=$((IDLE_COUNT + 1))
                    draw_bar 90 "New GDM ready ($((CUR_SIZE/1024/1024)) MB), waiting for exit..."
                    if [ "$IDLE_COUNT" -ge 5 ]; then
                        kill -9 $GE_PID 2>/dev/null || true
                        pkill -9 -f "editor.exe" 2>/dev/null || true
                        break
                    fi
                else
                    LAST_SIZE=$CUR_SIZE
                    IDLE_COUNT=0
                    [ $PCT -lt 88 ] && PCT=$((PCT + 2))
                    draw_bar $PCT "Editor compiling terrain & GDM layers..."
                fi
            else
                [ $PCT -lt 75 ] && PCT=$((PCT + 1))
                draw_bar $PCT "Editor loading map & shaders..."
            fi
            sleep 3
        done

        [ ! -f "$GDM_PATH" ] && return 1
        sed -i "s|${GDM_REL%.gdm}.png|$GDM_REL|g" "$I3D_PATH"
        rm -f "$PNG_PATH"
    else
        draw_bar 85 "Fixed HeightTypes XML to 255 slots (no Editor needed)..."
    fi

    draw_bar 95 "Packing final ZIP..."
    (cd "$WORK_DIR/map" && zip -qr "$OUT_ZIP" .) || return 1

    draw_bar 100 "Successfully expanded: $MAP_FILENAME"
    echo ""
    ((SUCCESS_COUNT++))
    return 0
}

TOTAL=${#FILES[@]}
echo "=== Scanning $TOTAL ZIP files for expandable maps ==="
for zfile in "${FILES[@]}"; do
    if ! process_map "$zfile"; then
        echo -e "\nERROR processing $(basename "$zfile") – continuing with next file..."
        ((FAIL_COUNT++))
    fi
    cleanup
done

echo -e "\n======================================================="
echo "Done! Expanded: $SUCCESS_COUNT | Skipped: $SKIP_COUNT | Failed: $FAIL_COUNT"
echo "======================================================="

if [ ${#BAK_LIST[@]} -gt 0 ]; then
    read -r -p "Delete all ${#BAK_LIST[@]} backup files (.bak) now? [y/N] " DEL_BAK
    if [[ "$DEL_BAK" =~ ^[yYjJ]$ ]]; then
        rm -f "${BAK_LIST[@]}"
        echo "All backups deleted!"
    else
        echo "Backups kept."
    fi
fi
