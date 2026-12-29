# Herkunft der Bilder in diesem Ordner
Alle Bilder wurden im Dezember 2026 am eigenen Rechner mit ComfyUI für dieses Spiel erzeugt. Es wurden keine fremden Bilder als Vorlage benutzt.

- Vorlage: die eigenen, mit `tools/make_art.py` programmierten Zeichnungen aus `art/`. Das Eselbaby (`donkey_*`) entstand aus dem Bild des Welpen, das Schafbaby (`lamb_*`) aus dem Bild des Esels, je mit einer Textbeschreibung.
- Bildmodell: FLUX.2 [klein] 4B von Black Forest Labs, Lizenz Apache 2.0, kommerzielle Nutzung erlaubt: https://huggingface.co/black-forest-labs/FLUX.2-klein-4B
  (Nicht benutzt: FLUX.2 [klein] 9B und [dev], deren Lizenz ist nicht kommerziell.)
- Freistellen: BiRefNet von Peng Zheng, Lizenz MIT: https://huggingface.co/ZhengPeng7/BiRefNet
- Seifenblasen, Knopf, Wassertropfen, Schatten, Licht, Ring, Seil, Krümel, Milch und Thermometersäule sind ohne Bildmodell mit einem eigenen Python-Skript berechnet.
- Danach mit eigenen Python-Skripten zugeschnitten, eingefärbt und in Lagen zerlegt (Gesichter, Kleider, Xylophonstäbe, Karottenbrei).

Auch die App-Symbole in `art/launcher/` sind aus diesen Figuren zusammengesetzt.

Lizenzangaben geprüft am 26.12.2026.
