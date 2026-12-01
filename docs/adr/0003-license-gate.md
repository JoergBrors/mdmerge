# ADR 0003: Keine Veröffentlichung ohne freigegebene Lizenz

## Status
Vorgeschlagen; Lizenzentscheidung des Eigentümers offen.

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
Bis zur Entscheidung keine Installation über Homebrew.

## Sicherheitsbetrachtung
Keine direkte Auswirkung.

## Akzeptanzkriterien
Ohne Kennung kein Push; mit Kennung enthält die Formula `license`.

## Implementierung
`Scripts/lib.sh` (`license_id`), `Scripts/homebrew.sh`.

## Testnachweise
`tests/release.sh`.
