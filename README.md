# mdmerge

Fügt Markdown-Dateien zu einem Dokument mit klickbarem Inhaltsverzeichnis zusammen.
Benötigt nur macOS-Bordmittel (Bash 3.2, BSD-Werkzeuge).

## Installation

> **Noch nicht verfügbar:** Die Formula ist noch nicht im Tap veröffentlicht
> ([Stand](docs/development-status.md)).

```bash
brew install joergbrors/tap/mdmerge
```

Details: [Installation](docs/installation.md)

## Verwendung

```bash
mdmerge SOURCE_DIR TARGET_MD_FILE
mdmerge ~/repro/usenetstudio ~/Downloads/usenetstudio.md
mdmerge --norecursive ./docs ./merged.md
```

Alle Optionen und Regeln: [Verwendung](docs/usage.md)

## Entwicklung

```bash
Scripts/check.sh
```

## Dokumentation

[Architektur](docs/architecture.md) · [Tests](docs/testing.md) · [Release](docs/release.md) ·
[Homebrew](docs/homebrew.md) · [Fehlerbehebung](docs/troubleshooting.md) · [Prüfbericht](docs/review-report.md) ·
[ADRs](docs/adr/) · [Mitwirken](CONTRIBUTING.md) · [Sicherheit](SECURITY.md) · [Changelog](CHANGELOG.md)

## Lizenz

Noch nicht festgelegt. Ohne Lizenzdatei sind alle Rechte vorbehalten; die Entscheidung liegt beim
Eigentümer des Repositorys ([ADR 0003](docs/adr/0003-license-gate.md)).
