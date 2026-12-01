# Verwendung

```text
mdmerge [--norecursive|-n] SOURCE_DIR TARGET_MD_FILE
```

| Option | Wirkung |
| --- | --- |
| `-n`, `--norecursive`, `norecursive` | keine Unterverzeichnisse |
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

## Grenzen

- Inhalte bleiben unverändert: relative Links und Bilder werden nicht angepasst, Überschriften nicht verschoben.
- Ein nicht geschlossener Codeblock oder HTML-Kommentar in einer Quelle wirkt auf die folgenden Abschnitte.
- Das Inhaltsverzeichnis listet Dateien, nicht deren Überschriften.
