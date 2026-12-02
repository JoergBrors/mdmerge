# Installation

## Homebrew (nach der ersten Veröffentlichung)

```bash
brew install joergbrors/tap/mdmerge
brew update && brew upgrade mdmerge
brew uninstall mdmerge
```

Homebrew verlangt Vertrauen für fremde Taps. Falls „untrusted tap“ erscheint:

```bash
brew trust --formula joergbrors/tap/mdmerge
```

macOS auf Apple Silicon und Intel; keine Signatur oder Notarisierung nötig (reines Shell-Skript).

## Aus dem Quellcode

```bash
git clone https://github.com/JoergBrors/mdmerge.git
mdmerge/bin/mdmerge --version
```

## Ältere lokale Kopien

Eine von Hand installierte Datei wie `~/.local/bin/mdmerge` verdeckt die Homebrew-Version, wenn ihr
Verzeichnis früher im `PATH` steht. Mit `type -a mdmerge` prüfen und die alte Datei entfernen oder umbenennen.
