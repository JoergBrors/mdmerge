# ADR 0003: Keine Veröffentlichung ohne freigegebene Lizenz

## Status
Angenommen. Der Eigentümer hat am 2026-12-01 MIT freigegeben; die Sperre bleibt bestehen. Kontext und
Problemstellung beschreiben den Stand davor.

## Kontext
Das Repository ist öffentlich und enthält keine Lizenz.

## Problemstellung
Ohne Lizenz ist die Nutzung rechtlich nicht erlaubt; die Pipeline würde dennoch verteilen.

## Entscheidung
`publish` bricht ab, solange `Scripts/license.spdx` keine Kennung nennt.

## Alternativen
Ohne Lizenz veröffentlichen; eine Lizenz vorwegnehmen (steht nur dem Eigentümer zu). Zur Wahl stehen z. B.
MIT (wie Tap und MacSnip) oder Apache-2.0.

## Konsequenzen
`v1.0.0` entstand vor der Entscheidung und enthält keine `LICENSE`.

## Sicherheitsbetrachtung
Keine direkte Auswirkung.

## Akzeptanzkriterien
Ohne Kennung kein Push; mit Kennung enthält die Formula `license`.

## Implementierung
`Scripts/lib.sh` (`license_id`), `Scripts/homebrew.sh`.

## Testnachweise
`tests/release.sh`.
