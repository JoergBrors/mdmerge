# Prüf- und Abschlussbericht mdmerge (2026-12-01)

**Gesamtstatus: nicht abgeschlossen.** Die Fehler sind lokal behoben und getestet. Veröffentlichung, CI-Lauf
des neuen Stands und Installation aus dem echten Tap stehen aus.

## 1. Ausgangsstand

`main` bei `4ab28cf`, Tag und Release `v1.0.0` (ohne Assets). 7 Dateien, ein Testskript, keine Lizenz.
Tap ohne `Formula/mdmerge.rb`. `main` ungeschützt, keine Rulesets, Standard-Token nur lesend.

| Lauf | Ergebnis |
| --- | --- |
| [46680423876](https://github.com/JoergBrors/mdmerge/actions/runs/46680423876) Release v1.0.0 | Fehler im Job `homebrew` |
| [46680151097](https://github.com/JoergBrors/mdmerge/actions/runs/46680151097) CI | `macos-15` nicht zugeteilt |
| [46680007277](https://github.com/JoergBrors/mdmerge/actions/runs/46680007277) CI | `macos-15` nicht zugeteilt |
| [46680145522](https://github.com/JoergBrors/mdmerge/actions/runs/46680145522), [46680009329](https://github.com/JoergBrors/mdmerge/actions/runs/46680009329), [46680007738](https://github.com/JoergBrors/mdmerge/actions/runs/46680007738) CI | erfolgreich |

## 2. Root Cause des Homebrew-Fehlers

Aus dem Log von Lauf 46680423876, Schritt *Generate and test formula*:

```text
== brew audit (online)
joergbrors/tap-under-test/mdmerge
  * Stable: `version 1.0.0` is redundant with version scanned from URL
Error: 1 problem in 1 formula detected.
```

`Scripts/update-homebrew.sh` schrieb eine `version`-Zeile, obwohl die URL die Version enthält. Der
Publish-Schritt wurde übersprungen; das Token war nie beteiligt. Behoben durch Entfernen der Zeile
(Regressionstest in `tests/release.sh`). Nachweis: `prepare v1.0.0` besteht lokal einschließlich
Online-Audit, Installation, `brew test`, Neuinstallation und Deinstallation.

Die CI-Abbrüche haben eine andere Ursache: GitHub teilte keinen ARM64-Runner zu. Das liegt außerhalb des
Repositorys und kann wieder auftreten.

## 3. Fehlerliste

| Prio | Fehler | Auswirkung | Datei (alt) | Lösung | Beleg |
| --- | --- | --- | --- | --- | --- |
| 1 | redundante `version` | kein Homebrew-Release | `update-homebrew.sh` | entfernt | Log, lokal bestanden |
| 1 | Downgrade-Schutz las die `version`-Zeile | wäre nach der Korrektur wirkungslos | `update-homebrew.sh` | Version aus URL, unlesbar = Abbruch | Test |
| 1 | keine Wiederholung für bestehende Releases; manueller Start lief ins Leere | v1.0.0 nicht reparierbar | `release.yml` | Start mit Tag und Modus | Codeprüfung |
| 1 | keine Lizenz | Verteilung rechtlich ungeklärt | – | Sperre, Entscheidung offen | Repository |
| 2 | Token-Schritt auf demselben Runner wie Installationstests | größere Angriffsfläche | `release.yml` | getrennter Job | Codeprüfung |
| 2 | keine Prüfung von Release-Zustand, Abstammung, Tap-Workflow, Intel | Fehler unbemerkt | `release.yml` | ergänzt | Codeprüfung |
| 2 | Zieldatei Modus 0600 | Ergebnis für andere nicht lesbar | `bin/mdmerge` | Rechte/`umask` | reproduziert, Test |
| 2 | `CDPATH` | Abbruch oder falsches Verzeichnis | `bin/mdmerge` | `unset CDPATH` | reproduziert, Test |
| 3 | doppelte Anker bei erneutem Zusammenführen | falsche Sprungziele | `bin/mdmerge` | Präfixwahl | reproduziert, Test |
| 3 | Bash ≥ 5.2 ersetzt `&` in Ersetzungen | falsche Escapes (Linux) | `bin/mdmerge` | Option abgeschaltet | Codeprüfung, **nicht reproduziert** |
| 3 | Quelle `-` führte nach `OLDPWD`; Verzeichnisse trotz Fehlschlag angelegt | unerwartetes Verhalten | `bin/mdmerge` | korrigiert | Test |
| 3 | `bin/mdmerge` nicht ausführbar; kein Lint; Version doppelt gepflegt | Wartbarkeit | diverse | korrigiert | Test |

Zum früheren `syntax error near unexpected token '<'`: Der geprüfte Stand enthält keine
Prozesssubstitution; die Ursache der früheren Version ließ sich nicht nachvollziehen. Ein Regressionstest
prüft Syntax (auch POSIX-Modus) und verbietet Prozesssubstitution.

Befund außerhalb des Repositorys: `~/.local/bin/mdmerge` ist ein anderes Skript (Version 1.0.1), verdeckt die
Homebrew-Installation und wurde nicht verändert.

## 4. Änderungen

Commits auf `fix/homebrew-release-audit` (`git log main..`). Geändert: `bin/mdmerge`, `tests/test.sh`, beide
Workflows, `README.md`, ADR 0001. Neu: `Scripts/{lib,check,check-release,generate-formula,homebrew}.sh`,
`Scripts/license.spdx`, `tests/release.sh`, `.editorconfig`, Dokumentation, ADR 0002–0004. Entfernt:
`Scripts/update-homebrew.sh`. Entscheidungen: [ADRs](adr/).

## 5. Sicherheitsprüfung

Manuelle Durchsicht, kein externer Scanner. Action-SHAs den Tags zugeordnet (checkout v7.0.1,
upload-artifact v7.0.2, download-artifact v8.0.2). Linter-Downloads mit Prüfsumme. Eingaben validiert und nur
über Umgebungsvariablen. Es wurde kein Token-Wert ausgegeben oder gespeichert. Grenzen: [SECURITY.md](../SECURITY.md).

## 6. Testergebnisse (lokal: macOS 27.2, ARM64, Bash 3.2.57, Homebrew 7.0.18)

| Prüfung | Ergebnis |
| --- | --- |
| shellcheck, shfmt 3.15.0, actionlint | bestanden |
| `tests/test.sh` | 17 Gruppen bestanden |
| `tests/release.sh` | bestanden |
| `homebrew.sh candidate` (1.0.0 → 1.0.2, Test, Neuinstallation, Entfernen) | bestanden |
| `homebrew.sh prepare v1.0.0` (Style, Online-Audit, Download, Installation) | bestanden |
| `homebrew.sh verify-tap` gegen vorhandenen Tap-Commit, lesend | [Lauf 46657817669](https://github.com/JoergBrors/homebrew-tap/actions/runs/46657817669) erfolgreich erkannt |
| echtes Quellverzeichnis `usenetstudio` (139 Dateien, Ausgabe in temporären Pfad, erster Korrekturstand) | erfolgreich |

## 7. Nur implementiert, nicht verifiziert

- Neue Workflows auf GitHub, einschließlich Intel, Linux, `macos-26`.
- Push mit `HOMEBREW_TAP_TOKEN` (Rechte des Tokens unbekannt; nur sein Vorhandensein geprüft).
- Release-Erstellung, Trockenlauf über Actions, Tap-Validate für mdmerge.
- `brew install joergbrors/tap/mdmerge` und `brew upgrade` aus dem echten Tap.

## 8. MacSnip

Keine Änderung an MacSnip oder am Tap; beide wurden nur gelesen. MacSnip selbst wurde nicht neu getestet.

## 9. Release-Status, Risiken, offene Punkte

Kein neues Release, kein Tag, kein Push.

- Lizenzentscheidung (blockiert die Veröffentlichung).
- `v1.0.0` enthält die CLI-Fehler; empfohlen ist `v1.0.2` statt einer Nachlieferung von `v1.0.0`.
- Tag-Schutz fehlt; Ablauf des Tokens überwachen.
- GitHub-Quellarchive sind nicht dauerhaft bytegleich garantiert.
- ARM64-Runner-Engpässe.
- Tap-README um mdmerge ergänzen.
