# Fehlerbehebung

Logs: `gh run view <id> --log-failed`

| Meldung / Symptom | Ursache und Abhilfe |
| --- | --- |
| `version X is redundant with version scanned from URL` | alte Skripte; neu über `main` starten, kein „Re-run“ |
| `The job was not acquired by Runner of type hosted` | Runner-Engpass bei GitHub; fehlgeschlagene Jobs neu starten |
| `no approved license` | [Voraussetzungen](release.md#voraussetzungen-einmalig). Danach manuell mit Tag veröffentlichen; ein Tag, der vor der Lizenz entstand, enthält keine Lizenzdatei, daher besser neue Version |
| `HOMEBREW_TAP_TOKEN is not available` | Secret fehlt |
| `push failed` | Token abgelaufen, falsches Repository, fehlendes Schreibrecht oder Branch-Regel; beheben, neu starten |
| `refusing to downgrade` | Der Tap hat eine neuere Version; so gewollt |
| `checksum of the released version changed` | Tag wurde verschoben oder GitHub-Archiv neu erzeugt; untersuchen, neue Version veröffentlichen |
| `tag … does not match version` / `no section` / `not part of main` | Release-Tor; Version, Changelog oder Merge korrigieren und neue Version taggen |
| `tap validation failed` | Formula ist veröffentlicht; Tap-Lauf prüfen, Korrektur als neue Version. Wurde der Lauf nur durch einen neueren Push abgebrochen, genügt dessen Ergebnis |
| `mdmerge is already installed` (lokal) | `candidate`/`prepare` nur ohne installiertes mdmerge ausführen |
| `syntax error near unexpected token '<'` | Skript wurde mit `sh` oder aus einer beschädigten Kopie gestartet; `type -a mdmerge` prüfen |
| Falsche Version nach `brew install` | ältere Kopie im `PATH`, siehe [Installation](installation.md) |
