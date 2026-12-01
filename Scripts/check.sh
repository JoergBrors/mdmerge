#!/bin/bash
# All local checks: syntax, linters (required in CI, otherwise skipped with a notice) and tests.
set -euo pipefail
cd "$(dirname "$0")/.."
files=(bin/mdmerge Scripts/*.sh tests/*.sh)
for f in "${files[@]}"; do /bin/bash -n "$f"; done
lint() {
  if command -v "$1" >/dev/null 2>&1; then
    echo "== $1"
    "$@"
  elif [ -n "${CI:-}" ] && [ -n "${REQUIRE_LINTERS:-}" ]; then
    echo "error: $1 is missing" >&2
    exit 1
  else
    echo "SKIPPED: $1 is not installed"
  fi
}
lint shellcheck -x "${files[@]}"
lint shfmt -d -i 2 "${files[@]}"
lint actionlint
/bin/bash tests/test.sh
/bin/bash tests/release.sh
