# Puppyino, Version 0.13.1

Pflegespiel mit Welpe, Kätzchen, Häschen, Eselbaby, Schafbaby und drei Babys für Kinder von 2 bis 5 Jahren. Godot 4.8, GDScript, 2D, offline, Store-Version ohne Berechtigungen, Testversion nur mit Internet für Updates.

- `main.gd`: Auswahl der Figur, Tagesablauf (`DOG_DAY`, `BABY_DAY`), alle Aufgaben, Eingabe, Effekte
- `puppy.gd`: Figur (Welpe oder Baby) aus einem Gesamtbild mit Lagen (Gesicht, Kleider), bewegt durch `figur.gdshader`; Lage und Masse stehen in `bild/figuren.json`
- `bild/`: alle Bilder im heutigen Look (Herkunft in `bild/QUELLEN.md`). Fehlt dort eines, nimmt das Spiel die ältere Zeichnung aus `art/`
- `tools/make_art.py`: erzeugt die älteren Zeichnungen in `art/`, die Vorlage der heutigen Bilder. Anderer Welpe: `--dog flecki` oder `--dog wolke`; die App-Symbole in `art/launcher` zeigen den heutigen Look und werden davon nicht verändert
- `tools/make_audio.py`: erzeugt Geräusche und Musik. Stimmen, Wasser und Kauen stammen aus CC0-Aufnahmen in `tools/aufnahmen/` (Herkunft in `QUELLEN.md`), alles andere ist berechnet
- `test/autotest.tscn`: spielt alles durch, `godot --path . res://test/autotest.tscn -- <Bildordner>`; zweites Argument `a`, `b` (Tag des Welpen), `c`, `d` (Babys, Zahnarzt, Spital) `l`, `m` (Antippen, Streicheln, Blick zum Finger) oder `formate`

Die Zeichnungen in `art/` sind selbst programmiert. Die Bilder in `bild/` sind daraus mit einem KI-Bildmodell unter Apache-2.0-Lizenz am eigenen Rechner erzeugt, Einzelheiten in `bild/QUELLEN.md`. Die Töne sind berechnet oder stammen aus CC0-Aufnahmen (`tools/aufnahmen/QUELLEN.md`).

Android-Export: Presets "Android Test" (mit Updates) und "Android Store" (ohne Updates, für Google Play), Vorlagen 4.8, build-tools 36.1.0 (apksigner aus dem Ubuntu-Paket genügt), Ordner platforms/android-36 muss existieren.
Der Signaturschlüssel für die APK liegt nicht in diesem Repository. Nur mit demselben Schlüssel lässt sich eine neue APK über die alte installieren. Für Google Play einen neuen, geheimen Schlüssel anlegen.

## Automatische Updates (nur Testversion)

- `boot.gd` prüft und aktiviert ein geladenes Update, `updater.gd` sucht danach: 3 Sekunden nach dem Start und bei Rückkehr in die App, höchstens alle 30 Minuten.
- Quelle: `https://raw.githubusercontent.com/TappinoApps/Puppyino/main/update/version.json` und `<build>.pck`. Das Repository muss öffentlich sein.
- Neues Update: in `version.json` `build` und `name` erhöhen, `tools/release_update.sh ZIEL` aufrufen (`GODOT`, `KEY` setzen), beide Dateien nach `update/` hochladen.
- Aktiv wird ein Update beim nächsten vollständigen Start. Startet es dreimal nicht, gilt wieder die installierte Version.
- Updates ändern Skripte, Bilder und Töne. Neue Engine, Berechtigungen, `boot.gd`, `project.godot` oder neue `class_name` brauchen eine neue APK; dann die kleinste nötige App-Build-Nummer als zweites Argument angeben.
- Der private Update-Schlüssel (`KEY`) unterschreibt Updates. Er liegt nicht in diesem Repository und darf nie hinein.
- Google Play verbietet Updates an Play vorbei, deshalb hat "Android Store" weder Updater noch Internet.

Neue Figur: Bilder `<name>_*.webp` und den Eintrag in `bild/figuren.json` anlegen, in `main.gd` den Namen in `FIGURES` eintragen und bei Tieren Tag, Stimme und Gähnen (`DAYS`, `VOICES`, `YAWNS`) sowie Futter und Fellbüschel (`_suffix`) ergänzen.
