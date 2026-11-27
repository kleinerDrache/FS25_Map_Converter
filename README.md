# FS25 Map Converter (Linux)

> **[English](#english)** | **[Deutsch](#deutsch)**

---

## English

A Linux Bash/Python automation tool for **Farming Simulator 25 (FS25)** that upgrades mod maps from **32 to 64 fruit types** and fixes `densityMapHeightTypes` XML limits (up to **255 heightType slots**). Designed specifically for Linux users running FS25 and GIANTS Editor 10 via Wine, Steam Proton, or Heroic Games Launcher.

### Features

* **Bulk Folder & Single-Directory Scanning:** Scans entire mod directories by reading `modDesc.xml` directly from closed `.zip` archives without extracting every mod upfront. Can also process maps located in the same folder as the script.
* **32 → 64 Fruit Slots Conversion:**
  * Unpacks `densityMap_fruits.gdm` using `grleConverter.exe`.
  * Recalculates bit-shifts using Python (`Pillow` + `numpy`).
  * Updates `map.i3d` channel settings (`numChannels`, `numTypeIndexChannels`, and `compressionChannels` incremented by `+1`).
  * Recompiles the updated `.gdm` via **GIANTS Editor 10** (auto-saved via `xdotool`, or manually via `Ctrl+S`) through Wine/Proton.
* **HeightType XML Fix (up to 255 Slots):** Automatically adjusts `numChannels` inside map XML files (`densityMapHeightTypes`) whenever the map's `.i3d` already supports higher channel counts—without needing to launch the editor.
* **Savegame & ModHub Update Protection:**
  * Preserves the exact `.zip` filename so existing savegames continue to load seamlessly.
  * Sets `<version>` in `modDesc.xml` to `99.x.x.x` *(Note: Do **not** click Update for official ModHub maps in the in-game ModHub, or it will overwrite the expanded map with the original!)* to prevent the in-game ModHub from accidentally overwriting your converted map.
  * Appends `[ExpandedSlots]` to the map title in `modDesc.xml` for clear identification in-game.
* **Auto-Detection & RAM-Disk Cleanup:** Automatically locates Wine/Proton environments (System Wine, Heroic, Steam Proton) and GIANTS Editor 10. Processes files in `/dev/shm` (RAM disk) for speed and automatically cleans up temporary files and editor shader caches afterward.

### Prerequisites

1. **Linux System Packages:**
   Ensure `bash`, `python3`, `zip`, `unzip`, `Pillow`, and `numpy` are installed.
   * **Debian / Ubuntu / Mint:**
     ```bash
     sudo apt update && sudo apt install bash python3 zip unzip python3-pil python3-numpy
     ```
   * **Arch / Manjaro / EndeavourOS:**
     ```bash
     sudo pacman -S bash python zip unzip python-pillow python-numpy
     ```
   * **Fedora:**
     ```bash
     sudo dnf install bash python3 zip unzip python3-pillow python3-numpy
     ```
2. **GIANTS Editor 10 (FS25):**
   Installed on your system via Wine, Heroic Games Launcher, or Steam Proton.
3. **grleConverter.exe:**
   Download `grleConverter` from the official [GIANTS Developer Network (GDN)](https://giants-software.com) and place `grleConverter.exe` in the **exact same directory** as `FS25_Map_Converter.sh`.

### Usage

Make the script executable once:
```bash
chmod +x FS25_Map_Converter.sh
```

Run the script without arguments to process maps in the same folder, or pass a specific `mods` folder path (optionally with `--no-backup`):
```bash
./FS25_Map_Converter.sh
./FS25_Map_Converter.sh "/path/to/your/mods_folder/"
./FS25_Map_Converter.sh "/path/to/your/mods_folder/" --no-backup
```

### Important Notes

* **Multiplayer:** Because the map files (`modDesc.xml`, `map.i3d`, `.gdm`) are modified, all players in a multiplayer session must use the exact same converted `.zip` file.
* **Backups:** Unless `--no-backup` is passed, the script creates backups before modifying your map archives. Keep them in a safe place if you ever want to revert to the original ModHub version.

### Bug Reports & Support

Found a bug, a map that fails to convert, or an edge case with a specific Wine/Proton setup?
* Open an issue directly on **[GitHub Issues](https://github.com)**.
* When reporting a problem, please include the **map name** (and download source if possible), your **Linux distribution**, **Wine/Proton setup**, and the **terminal output**.

### License

This project is licensed under the **MIT License** – see the [LICENSE](LICENSE) file for details.

---

## Deutsch

Ein Linux-Bash/Python-Automatisierungstool für den **Landwirtschafts-Simulator 25 (FS25)**, das Mod-Maps von **32 auf 64 Fruchtsorten** erweitert und `densityMapHeightTypes`-XML-Limits (bis zu **255 HeightType-Slots**) korrigiert. Speziell entwickelt für Linux-Nutzer, die FS25 und den GIANTS Editor 10 über Wine, Steam Proton oder den Heroic Games Launcher ausführen.

### Funktionen

* **Bulk-Modus & Ordner-Scan:** Durchsucht ganze Mod-Ordner, indem die `modDesc.xml` direkt aus geschlossenen `.zip`-Archiven ausgelesen wird, ohne vorab jeden Mod entpacken zu müssen. Alternativ werden Maps verarbeitet, die im selben Ordner wie das Skript liegen.
* **32 → 64 Frucht-Slots Konvertierung:**
  * Entpackt `densityMap_fruits.gdm` mithilfe der `grleConverter.exe`.
  * Berechnet die Bit-Shifts per Python (`Pillow` + `numpy`) neu.
  * Passt die Kanal-Einstellungen in der `map.i3d` an (`numChannels`, `numTypeIndexChannels` und `compressionChannels` jeweils um `+1`).
  * Kompiliert die neue `.gdm`-Datei über den **GIANTS Editor 10** (automatisches Speichern per `xdotool`, oder manuell per `Strg+S`) via Wine/Proton.
* **HeightType-XML-Fix (bis 255 Slots):** Korrigiert automatisch `numChannels` in den Karten-XMLs (`densityMapHeightTypes`), sofern die `.i3d` der Karte bereits mehr Kanäle unterstützt – ganz ohne Start des Editors.
* **Savegame- & ModHub-Schutz:**
  * Behält den exakten `.zip`-Dateinamen bei, damit bestehende Spielstände problemlos weiter geladen werden können.
  * Setzt `<version>` in der `modDesc.xml` auf `99.x.x.x` *(Hinweis: Bei offiziellen ModHub-Karten im Ingame-ModHub **nicht** auf Aktualisieren klicken, sonst wird die erweiterte Karte wieder überschrieben!)*, damit der Ingame-ModHub die angepasste Karte nicht versehentlich überschreibt.
  * Hängt `[ExpandedSlots]` an den Kartentitel in der `modDesc.xml` an, um die konvertierte Version im Spiel sofort zu erkennen.
* **Auto-Detection & Cleanup:** Erkennt Wine/Proton-Umgebungen (System-Wine, Heroic, Steam Proton) sowie den GIANTS Editor 10 automatisch. Arbeitet extrem schnell im Arbeitsspeicher (`/dev/shm`) und räumt temporäre Dateien sowie Editor-Shader-Caches selbstständig wieder auf.

### Voraussetzungen

1. **Linux-Systempakete:**
   Stelle sicher, dass `bash`, `python3`, `zip`, `unzip`, `Pillow` und `numpy` installiert sind.
   * **Debian / Ubuntu / Mint:**
     ```bash
     sudo apt update && sudo apt install bash python3 zip unzip python3-pil python3-numpy
     ```
   * **Arch / Manjaro / EndeavourOS:**
     ```bash
     sudo pacman -S bash python zip unzip python-pillow python-numpy
     ```
   * **Fedora:**
     ```bash
     sudo dnf install bash python3 zip unzip python3-pillow python3-numpy
     ```
2. **GIANTS Editor 10 (FS25):**
   Muss über Wine, Heroic Games Launcher oder Steam Proton installiert sein.
3. **grleConverter.exe:**
   Lade den `grleConverter` aus dem offiziellen [GIANTS Developer Network (GDN)](https://giants-software.com) herunter und lege die `grleConverter.exe` in **denselben Ordner** wie `FS25_Map_Converter.sh`.

### Verwendung

Du kannst das Skript einmalig ausführbar machen:
```bash
chmod +x FS25_Map_Converter.sh
```

Starte es ohne Parameter (verarbeitet alle Karten im gleichen Ordner) oder gib den Pfad zu einem Mods-Ordner an (optional mit `--no-backup`):
```bash
./FS25_Map_Converter.sh
./FS25_Map_Converter.sh "/pfad/zum/mods_ordner/"
./FS25_Map_Converter.sh "/pfad/zum/mods_ordner/" --no-backup
```

### Wichtige Hinweise

* **Multiplayer:** Da die Kartendateien (`modDesc.xml`, `map.i3d`, `.gdm`) verändert werden, müssen im Multiplayer alle Mitspieler exakt dieselbe konvertierte `.zip`-Datei verwenden.
* **Backups:** Sofern `--no-backup` nicht angegeben wird, legt das Skript vor der Bearbeitung Backups der Original-Archive an. Bewahre diese auf, falls du später zur unveränderten ModHub-Version zurückkehren möchtest.

### Fehler melden & Support

Du hast einen Bug gefunden, eine Karte lässt sich nicht konvertieren oder es gibt ein Problem mit deinem Wine/Proton-Setup?
* Erstelle einfach ein Ticket unter **[GitHub Issues](https://github.com)**.
* Bitte gib dabei nach Möglichkeit den **Namen der Karte** (und die Download-Quelle), deine **Linux-Distribution**, dein **Wine/Proton-Setup** sowie die **Terminal-Ausgabe** an.

### Lizenz

Dieses Projekt steht unter der **MIT-Lizenz** – Details findest du in der Datei [LICENSE](LICENSE).
