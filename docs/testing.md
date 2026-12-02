# Tests

```bash
Scripts/check.sh               # Syntax, shellcheck, shfmt, actionlint, beide Testsuiten
/bin/bash tests/test.sh        # CLI
/bin/bash tests/release.sh     # Release-Skripte, offline
Scripts/homebrew.sh candidate  # echtes Homebrew: Installation, Upgrade, Test, Neuinstallation, Entfernen
```

| Bereich | Abdeckung |
| --- | --- |
| CLI | Kapitel-Inhaltsverzeichnis (Codeblöcke, Front Matter, Ankerziele), Syntax (auch POSIX-Modus, Regression „unexpected token '<'“), Optionen, Exit-Codes, Rekursion, Pfade, Unicode und Sonderzeichen, bytegenauer Inhalt, Anker, Reihenfolge, Ziel-Ausschluss, Links, Rechte, Signale, Schreibfehler, 50-MB-Datei, 2000 Dateien |
| Release | Tags, Versionsvergleich, Formula (Regression Lauf 46680423876), Prüfsummen, Lizenzsperre, Entwurfs-Release, Wiederholung, Downgrade, abgelehnter Push, Release-Tor |
| Homebrew | `prepare` (Online-Audit) und `candidate` (Upgrade) |

CI: Tests auf `macos-15`, `macos-26` (ARM64), `macos-15-intel` und `ubuntu-24.04`; Homebrew-Kandidat auf
`macos-15` und `macos-15-intel`. Runner laut
[GitHub-Dokumentation](https://docs.github.com/en/actions/reference/runners/github-hosted-runners).
Berechtigungstests entfallen, wenn die Tests als root laufen.

Nicht automatisiert getestet: volle Festplatte (nur simulierter Schreibfehler), echter Push mit dem Token.
