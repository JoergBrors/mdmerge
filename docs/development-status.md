# Entwicklungsstand (2026-12-01)

| Thema | Stand |
| --- | --- |
| CLI 1.0.2 | implementiert; lokal getestet (macOS 27.2, ARM64, Bash 3.2) |
| Release-Skripte | implementiert; offline getestet |
| Homebrew `prepare v1.0.0`, `candidate` 1.0.2 | lokal bestanden (ARM64) |
| Neue Workflows | actionlint bestanden; **noch nie auf GitHub ausgeführt** |
| Intel, Linux, macos-15/26 mit neuem Stand | **offen** |
| Push in den Tap, Tap-Validate für mdmerge | **offen** |
| `brew install joergbrors/tap/mdmerge` | **nicht verfügbar** |
| Release v1.0.2 | nicht erstellt |
| Lizenz | **Entscheidung offen** |

## Nächste Schritte

1. Lizenz entscheiden.
2. Branch pushen, Pull Request, CI abwarten, mergen.
3. Trockenlauf, dann `v1.0.2` taggen.
4. Installation und Upgrade aus dem echten Tap prüfen; README-Hinweis entfernen; Tap-README ergänzen.
