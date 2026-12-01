# Mitwirken

1. Branch von `main` anlegen, Änderungen per Pull Request.
2. `Scripts/check.sh` muss bestehen. Werkzeuge: `brew install shellcheck shfmt actionlint`
   (fehlende Linter werden lokal übersprungen, in CI sind sie Pflicht).
3. Jede Fehlerbehebung bekommt einen Regressionstest in `tests/`.
4. Shell: Bash 3.2 (keine assoziativen Arrays, kein `mapfile`), BSD-kompatible Werkzeuge, `shfmt -i 2`.
5. GitHub Actions nur mit vollständiger Commit-SHA und Versionskommentar einbinden.
6. Wesentliche Architekturentscheidungen als ADR in `docs/adr/`; Änderungen an der Architektur vorher abstimmen.
7. Nutzerrelevantes in `CHANGELOG.md` eintragen.

Solange keine Lizenz festgelegt ist, sollten keine externen Beiträge angenommen werden.
