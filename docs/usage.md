# Verwendung

```text
mdmerge [--norecursive|-n] SOURCE_DIR TARGET_MD_FILE
```

| Option | Wirkung |
| --- | --- |
| `-n`, `--norecursive`, `norecursive` | keine Unterverzeichnisse |
| `-f`, `--files-only` | nur Dateien im Inhaltsverzeichnis, Inhalt byteweise unverändert |
| `-h`, `--help` | Hilfe |
| `-v`, `--version` | Version |
| `--` | Ende der Optionen (z. B. für ein Verzeichnis namens `norecursive`) |

| Exit-Code | Bedeutung |
| --- | --- |
| 0 | Erfolg |
| 1 | Verarbeitungsfehler, z. B. keine Dateien oder fehlende Rechte |
| 2 | Aufruffehler |
| 129, 130, 143 | abgebrochen (HUP, INT, TERM) |

## Regeln

- Alle Dateien mit Endung `.md` in beliebiger Schreibweise, auch in versteckten Verzeichnissen.
- Sortierung nach Pfad in Byte-Reihenfolge (`LC_ALL=C`): Großbuchstaben vor Kleinbuchstaben.
- Das Ziel muss auf `.md` enden. Fehlende Zielverzeichnisse werden angelegt.
- **Eine vorhandene Zieldatei wird ohne Rückfrage ersetzt**, auch wenn sie in der Quelle liegt und auch wenn
  sie schreibgeschützt ist (entscheidend sind die Rechte des Verzeichnisses). Bei Fehlern bleibt sie erhalten.
- Die Zieldatei und ihre Hardlinks werden nicht eingelesen. Zwei Hardlinks derselben Quelle erscheinen beide.
- Symbolischen Links innerhalb der Quelle wird nicht gefolgt; die Quelle selbst darf ein Link sein.
- Ein symbolischer Link als Ziel wird abgelehnt.
- Anker heißen `mdmerge-0001`, …; enthalten Quellen solche Anker bereits, wird `mdmerge1-` usw. verwendet.

## Kapitel im Inhaltsverzeichnis

Standardmäßig steht unter jeder Datei die Liste ihrer Überschriften (`# …` bis `###### …`), verschachtelt nach
Ebene und klickbar. Vor jede dieser Überschriften fügt mdmerge eine Leerzeile, einen Anker
(`<a id="mdmerge-0001-h001"></a>`) und eine Leerzeile ein; der übrige Text bleibt unverändert. Dateien ohne
Überschriften werden unverändert kopiert. Eine Datei, die mit Überschriften verarbeitet wird, endet immer mit
einem Zeilenumbruch.

Nicht als Überschrift zählen: Zeilen in Codeblöcken (` ``` ` und `~~~`), YAML-Kopf (`---` in Zeile 1),
mehr als drei Leerzeichen Einrückung, `#` ohne Leerzeichen, Zeilen in Zitaten oder Listen und
Setext-Überschriften (Unterstreichung mit `===`/`---`). Überschriften in HTML-Kommentaren werden
fälschlich erkannt. Der Text im Inhaltsverzeichnis ist unformatiert (Sonderzeichen maskiert).
Mit `--files-only` entfällt dies.

## Grenzen

- Relative Links und Bilder werden nicht angepasst, Überschriften nicht verschoben oder umnummeriert.
- Ein nicht geschlossener Codeblock oder HTML-Kommentar in einer Quelle wirkt auf die folgenden Abschnitte.
