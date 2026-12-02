# Changelog

Format nach [Keep a Changelog](https://keepachangelog.com/de/1.1.0/), Versionen nach
[Semantic Versioning](https://semver.org/lang/de/).

## [1.1.0] – noch nicht veröffentlicht

### Hinzugefügt

- Das Inhaltsverzeichnis verlinkt zusätzlich die Kapitel (Überschriften) jeder Datei, verschachtelt nach Ebene.
  Vor jede Überschrift setzt mdmerge einen Anker. Mit `-f`/`--files-only` entsteht wie bisher nur die Dateiliste
  und der Inhalt wird unverändert übernommen.

## [1.0.2] – 2026-12-02

Die Nummer 1.0.1 wird übersprungen: Ein lokales Skript außerhalb dieses Repositorys trägt sie bereits.

### Behoben

- Zieldatei erhielt immer die Rechte 0600. Jetzt: bestehende Rechte bleiben, neue Dateien folgen der `umask`.
- Gesetztes `CDPATH` oder ein Quellverzeichnis namens `-` konnte in ein falsches Verzeichnis führen.
- Doppelte Anker, wenn Quellen bereits mdmerge-Anker enthalten.
- Bash ab 5.2 konnte HTML-Escapes in Dateinamen verfälschen.
- Fehlgeschlagene Läufe legen keine Zielverzeichnisse mehr an, wenn keine Quelle gefunden wird.
- Homebrew-Veröffentlichung: `brew audit` lehnte die redundante Zeile `version` ab.

### Geändert

- Lizenz: MIT.
- Aufruffehler (unbekannte Option, falsche Zielendung) liefern Exit-Code 2 statt 1.
- `bin/mdmerge` ist ausführbar; verständlichere Fehlermeldungen; Wagenrücklauf in Dateinamen wird maskiert.
- Release-Pipeline: Trockenlauf, erneutes Veröffentlichen bestehender Releases, getrennter Publish-Job,
  Lizenzsperre, Prüfung des Tap-Workflows, Lint und Offline-Tests.

## [1.0.0] – 2026-12-01

Erste Version. GitHub Release vorhanden, Homebrew-Formula nicht veröffentlicht.
