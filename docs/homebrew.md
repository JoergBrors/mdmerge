# Homebrew

Tap: [JoergBrors/homebrew-tap](https://github.com/JoergBrors/homebrew-tap), Datei `Formula/mdmerge.rb`.

- Quelle ist das GitHub-Quellarchiv des Tags; die SHA-256 wird aus dem Download berechnet.
- Keine `version`-Zeile: Homebrew liest die Version aus der URL, `brew audit --strict` lehnt die Doppelung ab.
- `depends_on :macos`; ein Skript, daher für ARM64 und Intel gleich.
- `license` erscheint, sobald `Scripts/license.spdx` gesetzt ist.
- Kein `livecheck`-Block: Die Standardstrategie für GitHub-Tags soll genügen (nicht separat geprüft).
- Validiert wird mit `Scripts/validate-formula.sh --install` des Taps, in einem temporären Tap.
- Nach dem Push prüft der Workflow *Validate* des Taps erneut (`macos-15`, `macos-26`).

Der Tap wird nur um `Formula/mdmerge.rb` ergänzt. Casks und Skripte bleiben unberührt. Die README des Taps
nennt noch keine Kommandozeilenwerkzeuge; dieser Eintrag ist eine manuelle Folgearbeit.
