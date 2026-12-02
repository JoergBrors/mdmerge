# ADR 0002: Getrennte Validierung und Veröffentlichung

## Status
Vorgeschlagen (mit Merge angenommen); auf GitHub noch nicht ausgeführt.

## Kontext
Tag-getriebene Releases liefern in einen gemeinsam genutzten Tap. Der erste Lauf scheiterte am Audit.

## Problemstellung
Ein Fehlschlag ließ sich nicht wiederholen, ohne den Tag zu ändern. Installationstests und Token-Schritt
teilten sich einen Runner.

## Entscheidung
`prepare` (ARM64 und Intel, ohne Schreib-Token) erzeugt und testet die Formula. `publish` erzeugt sie auf
einem frischen Runner erneut aus dem Release, vergleicht byteweise und pusht. Manueller Start auf `main` mit
Tag und Modus. Quelle bleibt das Tag-Quellarchiv.

## Alternativen
Ein Job (geringere Trennung); eigenes Release-Asset (stabilere Prüfsumme, aber `v1.0.0` hat keines);
Pull Request in den Tap (manueller Schritt).

## Konsequenzen
Längere Läufe; Downloads erfolgen mehrfach. Erzeugt GitHub Quellarchive neu, bricht die Prüfsummenprüfung ab.

## Sicherheitsbetrachtung
Token nur in einem Schritt, kein Brew-Code im Publish-Job, nur Eigentümer, kein Force-Push, kein Downgrade.

## Akzeptanzkriterien
Trockenlauf ändert nichts; Wiederholung erzeugt keinen Commit; Tap-Validate wird abgewartet.

## Implementierung
`.github/workflows/release.yml`, `Scripts/homebrew.sh`, `Scripts/lib.sh`.

## Testnachweise
`tests/release.sh`; lokaler Lauf `prepare v1.0.0`. Workflow-Lauf offen.
