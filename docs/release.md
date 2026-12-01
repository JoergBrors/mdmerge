# Release

Diagramm: [Architektur](architecture.md#release).

## Voraussetzungen (einmalig)

1. Lizenz festlegen: `LICENSE` anlegen und die SPDX-Kennung in `Scripts/license.spdx` eintragen.
2. Secret `HOMEBREW_TAP_TOKEN` (Contents read/write, nur `JoergBrors/homebrew-tap`). Ablaufdatum beachten.

## Neue Version

1. `VERSION` in `bin/mdmerge` und Abschnitt `## [X.Y.Z]` in `CHANGELOG.md` setzen.
2. Pull Request, CI grün, nach `main` mergen.
3. Trockenlauf: Actions → *Release and Homebrew* → Branch `main`, Tag leer, `dry-run`.
4. Tag setzen:

```bash
git switch main && git pull --ff-only
git tag -a vX.Y.Z -m "Release vX.Y.Z"
git push origin vX.Y.Z
```

Der Tag-Push veröffentlicht ohne weitere Rückfrage. Schlägt ein Schritt fehl, wird der Tap nicht geändert
(Ausnahme: scheitert erst die Tap-Prüfung, ist die Formula bereits gepusht).

## Bestehendes Release erneut an Homebrew liefern

*Release and Homebrew* auf `main` starten, Tag angeben, zuerst `dry-run`, dann `publish`. Tags und Releases
bleiben unverändert; verwendet werden die Skripte von `main`.

Ein „Re-run“ eines alten Laufs nutzt dagegen die Skripte des alten Commits. Der Lauf zu `v1.0.0` lässt sich
so nicht reparieren.

## Idempotenz und Parallelität

- Vorhandenes Release: bleibt. Identische Formula: kein Commit.
- Ältere Version oder andere Prüfsumme bei gleicher Version: Abbruch.
- Läufe sind serialisiert. GitHub hält nur einen wartenden Lauf; weitere ersetzen ihn, dann neu starten.
- Abgelehnter Push: bis zu drei Versuche auf dem aktuellen Stand, nie mit Force.
