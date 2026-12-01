# ADR 0004: Robustheit der CLI

## Status
Vorgeschlagen (mit Merge angenommen).

## Kontext
Prüfung von Version 1.0.0.

## Problemstellung
Dateirechte 0600, `CDPATH`-Fehlleitung, mögliche doppelte Anker, abweichendes Verhalten unter Bash 5.2.

## Entscheidung
Rechte erhalten bzw. `umask` anwenden; `CDPATH` und `patsub_replacement` abschalten; Ankerpräfix bei Kollision
wechseln; Aufruffehler mit Exit-Code 2. Architektur und Ausgabeformat bleiben.

## Alternativen
Anker aus Dateipfaden (ändert bestehende Links); vorhandenes Ziel kopieren (scheitert bei fehlenden Leserechten).

## Konsequenzen
Skripte, die bei Aufruffehlern genau Exit-Code 1 erwarten, müssen angepasst werden. ACLs und erweiterte
Attribute des Ziels werden nicht übernommen. Die Kollisionsprüfung liest die Quellen zusätzlich einmal.

## Sicherheitsbetrachtung
Neue Dateien sind gemäß `umask` lesbar statt nur für den Besitzer.

## Akzeptanzkriterien
Je Fehler ein Test.

## Implementierung
`bin/mdmerge`.

## Testnachweise
`tests/test.sh`.
