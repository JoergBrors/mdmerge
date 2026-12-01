# Sicherheit

## Schwachstellen melden

Bitte vertraulich über
[GitHub Security Advisories](https://github.com/JoergBrors/mdmerge/security/advisories/new), nicht als
öffentliches Issue. Wird das nicht angeboten: Issue nur mit der Bitte um einen vertraulichen Kontakt.

## Unterstützte Versionen

Nur die neueste Version.

## Schutzmaßnahmen

- CLI: kein `eval`, Dateinamen werden nie als Code ausgeführt, symbolische Links in der Quelle werden nicht
  verfolgt, ein symbolischer Link als Ziel wird abgelehnt, Ausgabe erst nach Erfolg ersetzt.
- Workflows: standardmäßig nur Leserechte; `contents: write` nur im Release-Job; Actions per SHA fixiert;
  Linter mit Prüfsumme geladen; Eingaben nur über Umgebungsvariablen und validiert.
- `HOMEBREW_TAP_TOKEN`: nur im Publish-Schritt, auf einem frischen Runner, an `git` nur über `gh`;
  nie ausgegeben oder gespeichert. Fine-grained Token, nur `JoergBrors/homebrew-tap`, Contents read/write.
- Kein Force-Push, kein Downgrade, keine geänderte Prüfsumme einer veröffentlichten Version.

## Grenzen

- `main` und Tags sind derzeit serverseitig nicht geschützt. Empfohlen: Ruleset gegen Ändern und Löschen
  von `v*`-Tags.
- Der Inhalt zusammengeführter Dateien wird unverändert übernommen, einschließlich eingebettetem HTML.
- Das Ergebnis enthält auch Inhalte versteckter Verzeichnisse. Vor dem Weitergeben prüfen.
