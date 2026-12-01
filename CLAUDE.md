# Hinweise für Claude Code

- Prüfen: `Scripts/check.sh`. Echter Homebrew-Test: `Scripts/homebrew.sh candidate` (testet den letzten
  Commit, installiert und deinstalliert mdmerge; bricht ab, wenn es per Homebrew installiert ist).
- `bin/mdmerge` muss unter `/bin/bash` 3.2 und Bash 5 laufen. Keine Prozesssubstitution.
- Die Version steht nur in `bin/mdmerge` (`VERSION=`) und als Abschnitt in `CHANGELOG.md`.
- Die Formula entsteht ausschließlich aus `Scripts/generate-formula.sh`; keine `version`-Zeile.
- Vorhandene Tags und Releases nie verschieben oder ändern. Nichts an MacSnip ändern.
- Tags, Releases, Pushes in den Tap und die Lizenzwahl brauchen die Freigabe des Eigentümers.
- Token nie ausgeben. `HOMEBREW_TAP_TOKEN` nur im Publish-Schritt.
