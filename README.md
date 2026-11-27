# FS25 Map Converter (Linux)

> **[English](#english)** | **[Deutsch](#deutsch)**

---

## English

Automated Bash/Python tool for **Farming Simulator 25** on Linux to bulk-expand mod maps from 32 to **64 fruit slots** (`densityMap_fruits.gdm`) and fix restrictive **HeightType limits** (`densityMapHeightTypes` -> up to 255 slots) in map XML files.

### Features
- **Bulk Folder Scanning:** Scans entire mod folders in milliseconds (reads `modDesc.xml` directly from closed `.zip` archives) and only touches maps with `< 64` fruit slots or mismatched HeightType XMLs.
- **HeightType XML Fix:** Automatically updates `numChannels` in map XMLs if the map's `.i3d` already supports more channels (fixes `maximum number (63) of height types already registered` errors with DLCs & TerraFarm).
- **Savegame & ModHub Friendly:** Keeps the exact `.zip` filename intact, bumps the `modDesc.xml` version to `99.x.x.x` (preventing false in-game ModHub update prompts), and appends `[ExpandedSlots]` to the map title.
- **RAM Disk & Auto-Cleanup:** Processes everything in `/dev/shm` and cleans up temporary files and GIANTS Editor shader caches automatically.
- **Auto-Detection:** Automatically locates Wine/Proton (System Wine, Heroic, Steam Proton) and GIANTS Editor prefixes.

### Requirements
1. **Linux** with `bash`, `python3`, `zip`, `unzip`, `Pillow`, and `numpy`:
   ```bash
   sudo apt install python3-pil python3-numpy zip unzip
   ```
2. **GIANTS Editor 10 (FS25)** installed via Wine, Heroic Games Launcher, or Steam Proton (with the FS25 Game Installation Path configured once in Preferences).
3. **GIANTS GRLE Converter** (free download from the GIANTS Developer Network / GDN). Place `grleConverter.exe` in the same folder as `FS25_Map_Converter.sh`.

### Usage
```bash
# Convert map(s) placed in the same folder as the script:
./FS25_Map_Converter.sh

# Scan and convert all maps inside a specific mods folder:
./FS25_Map_Converter.sh "/path/to/your/mods_folder/"

# Run completely unattended without backup deletion prompt:
./FS25_Map_Converter.sh --no-backup "/path/to/your/mods_folder/"
```

---

## Deutsch

Automatisiertes Bash/Python-Werkzeug für den **Landwirtschafts-Simulator 25 (FS25)** unter Linux, um Mod-Karten im Bulk-Verfahren von 32 auf **64 Frucht-Slots** (`densityMap_fruits.gdm`) zu erweitern und fehlerhafte **HeightType-Limits** (`densityMapHeightTypes` -> bis zu 255 Slots) in Karten-XMLs zu reparieren.

### Funktionen
- **Bulk-Modus:** Durchsucht komplette Mod-Ordner in Sekundenbruchteilen (liest `modDesc.xml` direkt aus geschlossenen `.zip`-Dateien) und bearbeitet ausschließlich Karten mit `< 64` Frucht-Slots oder unpassenden HeightType-XMLs.
- **HeightType-XML-Fix:** Passt `numChannels` in Karten-XMLs automatisch an, wenn die `.i3d` bereits mehr Kanäle unterstützt (behebt `maximum number (63) of height types already registered`-Fehler bei DLCs & TerraFarm).
- **Savegame- & ModHub-kompatibel:** Behält den exakten `.zip`-Dateinamen bei, setzt die Version in der `modDesc.xml` auf `99.x.x.x` (verhindert falsche ModHub-Update-Meldungen im Spiel) und ergänzt `[ExpandedSlots]` im Kartentitel.
- **RAM-Disk & Auto-Cleanup:** Arbeitet komplett im Arbeitsspeicher (`/dev/shm`) und räumt temporäre Dateien sowie GIANTS-Editor-Shader-Caches selbstständig auf.
- **Automatische Pfaderkennung:** Findet Wine/Proton (System-Wine, Heroic, Steam Proton) und den GIANTS Editor automatisch.

### Voraussetzungen
1. **Linux** mit `bash`, `python3`, `zip`, `unzip`, `Pillow` und `numpy`:
   ```bash
   sudo apt install python3-pil python3-numpy zip unzip
   ```
2. **GIANTS Editor 10 (FS25)** installiert über Wine, Heroic Games Launcher oder Steam Proton (Spiel-Installationspfad einmalig in den Einstellungen hinterlegen).
3. **GIANTS GRLE Converter** (kostenloser Download im GIANTS Developer Network / GDN). Die `grleConverter.exe` einfach in denselben Ordner wie `FS25_Map_Converter.sh` legen.

### Verwendung
```bash
# Karte(n) im selben Ordner wie das Skript konvertieren:
./FS25_Map_Converter.sh

# Kompletten Mod-Ordner scannen und alle passenden Karten erweitern:
./FS25_Map_Converter.sh "/pfad/zum/mods_ordner/"

# Komplett unbeaufsichtigt ohne Rückfrage zu .bak-Sicherungsdateien:
./FS25_Map_Converter.sh --no-backup "/pfad/zum/mods_ordner/"
```
