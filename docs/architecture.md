# Architektur

| Datei | Aufgabe |
| --- | --- |
| `bin/mdmerge` | das gesamte Programm |
| `Scripts/lib.sh` | Validierung, Versionsvergleich, Release-Download |
| `Scripts/check-release.sh` | Tor vor dem GitHub Release |
| `Scripts/generate-formula.sh` | erzeugt die Formula |
| `Scripts/homebrew.sh` | `prepare`, `candidate`, `publish`, `verify-tap` |
| `Scripts/license.spdx` | freigegebene Lizenz (leer = Veröffentlichung gesperrt) |
| `tests/` | CLI-Tests und Offline-Tests der Release-Skripte |

## Ablauf der CLI

1. Argumente prüfen, Quell- und Zielpfad auflösen.
2. `find -print0 | sort -z` (Locale `C`) in eine temporäre Liste.
3. Zieldatei und ihre Hardlinks ausschließen.
4. Freies Ankerpräfix wählen; je Datei mit `awk` die Überschriften ermitteln (Inhaltsverzeichnis) und beim Kopieren mit Ankern versehen; Dokument in eine temporäre Datei im Zielverzeichnis schreiben.
5. Rechte setzen, mit `mv` ersetzen. Bei Fehlern und Signalen räumt ein `trap` auf.

Im Speicher liegen nur die Pfade; Dateiinhalte werden durchgereicht.

## Release

```mermaid
flowchart TD
  T[Tag vX.Y.Z] --> G[guard]
  D[Manueller Start auf main] --> G
  G --> C[test: Lint, Tests, Homebrew-Kandidat]
  C -->|nur Tag-Push| R[release: Version, Changelog, Abstammung, GitHub Release]
  R --> P[prepare ARM64 und Intel: Download, SHA-256, Audit, Installation]
  C -->|manuell mit Tag| P
  P -->|Modus publish| U[publish: Formula neu erzeugen und vergleichen, Push]
  P -->|Modus dry-run| E[Ende ohne Veröffentlichung]
  U --> V[Validate-Workflow des Taps abwarten]
  S[(HOMEBREW_TAP_TOKEN)] -.-> U
  U --> TAP[(JoergBrors/homebrew-tap)]
```
