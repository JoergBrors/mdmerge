#!/bin/bash
# shellcheck disable=SC2016 # literal "$" is intended in fixtures
# Offline tests of the release scripts: gh and curl are replaced, the tap is a local bare repository.
set -eo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
unset GITHUB_OUTPUT GITHUB_STEP_SUMMARY
die() {
  echo "FAIL: $*" >&2
  exit 1
}
ok() { "$@" >"$work/log" 2>&1 || die "$* -> $(cat "$work/log")"; }
refused() {
  local pattern=$1
  shift
  if "$@" >"$work/log" 2>&1; then die "should have failed: $*"; fi
  grep -q -e "$pattern" "$work/log" || die "'$pattern' not in: $(cat "$work/log")"
}

# A copy of the repository, so that the license gate can be tested both ways.
repo="$work/repo"
mkdir -p "$repo"
cp -R "$root/Scripts" "$root/bin" "$repo/"
echo '# none' >"$repo/Scripts/license.spdx"
gen="$repo/Scripts/generate-formula.sh"
brewsh="$repo/Scripts/homebrew.sh"
sha_a=$(printf 'a%.0s' {1..64})
url() { echo "https://github.com/JoergBrors/mdmerge/archive/refs/tags/v$1.tar.gz"; }

# shellcheck disable=SC1091
lib() { (source "$repo/Scripts/lib.sh" && "$@"); }
for tag in v1.0.0 v0.1.0 v10.20.30; do ok lib check_tag "$tag"; done
for tag in "" 1.0.0 v1.0 v1.0.0-rc1 v01.0.0 'v1.0.0;id' $'v1.0.0\nv2.0.0' v1.0.0.0; do
  refused 'invalid release tag' lib check_tag "$tag"
done
ok lib version_older 1.9.0 1.10.0
if lib version_older 1.0.0 1.0.0 || lib version_older 2.0.0 1.99.99; then die "version order"; fi

ok "$gen" "$(url 1.0.0)" "$sha_a" "$work/f.rb"
ok ruby -c "$work/f.rb"
# Regression of release run 46680423876: "version" is redundant with the version scanned from the URL.
if grep -Eq '^  version ' "$work/f.rb"; then die "redundant version line"; fi
if grep -q license "$work/f.rb"; then die "license without approval"; fi
grep -Fq 'shell_output("#{bin}/mdmerge --version")' "$work/f.rb" || die "Ruby interpolation expanded by the shell"
grep -Fq '.write("# One\n")' "$work/f.rb" || die "Ruby escapes changed"
[ "$(lib formula_version "$work/f.rb")" = 1.0.0 ] || die "version not read back"
refused 'invalid SHA-256' "$gen" "$(url 1.0.0)" abc "$work/x.rb"
refused 'invalid URL' "$gen" 'https://e.invalid/#{`id`}.tar.gz' "$sha_a" "$work/x.rb"

echo 'class Mdmerge < Formula' >"$work/odd.rb"
refused 'cannot read the version' lib check_update "$work/odd.rb" 1.0.0 "$sha_a"
refused 'refusing to downgrade' lib check_update "$work/f.rb" 0.9.0 "$sha_a"
refused 'checksum of the released version' lib check_update "$work/f.rb" 1.0.0 "${sha_a/a/b}"
ok lib check_update "$work/f.rb" 1.0.0 "$sha_a"
ok lib check_update "$work/f.rb" 1.0.1 "${sha_a/a/b}"

# Publishing against a local tap.
mkdir "$work/fake"
cat >"$work/fake/gh" <<'EOT'
#!/bin/sh
echo "${FAKE_STATE:-false false}"
EOT
cat >"$work/fake/curl" <<'EOT'
#!/bin/sh
while [ $# -gt 1 ]; do [ "$1" = -o ] && out=$2; shift; done
echo "${FAKE_ARCHIVE:-archive}" >"$out"
EOT
chmod +x "$work/fake/gh" "$work/fake/curl"
export PATH="$work/fake:$PATH" RETRY_DELAY=0
export TAP_URL="$work/tap.git"
git init -q --bare -b main "$TAP_URL"
git clone -q "$TAP_URL" "$work/seed" 2>/dev/null
git -C "$work/seed" -c user.name=t -c user.email=t@example.invalid commit -q --allow-empty -m seed
git -C "$work/seed" push -q origin HEAD:main
commits() { git -C "$TAP_URL" rev-list --count main; }
formula_for() {
  echo "${2:-archive}" >"$work/archive"
  "$gen" "$(url "$1")" "$(shasum -a 256 "$work/archive" | cut -d ' ' -f 1)" "$work/$1.rb"
}

formula_for 1.0.1
export HOMEBREW_TAP_TOKEN=dummy-token-value
refused 'no approved license' "$brewsh" publish v1.0.1 "$work/1.0.1.rb"
echo MIT >"$repo/Scripts/license.spdx"
refused 'differs from the published release' "$brewsh" publish v1.0.1 "$work/1.0.1.rb"
formula_for 1.0.1
grep -Fxq '  license "MIT"' "$work/1.0.1.rb" || die "license line missing"
refused 'HOMEBREW_TAP_TOKEN' env HOMEBREW_TAP_TOKEN= "$brewsh" publish v1.0.1 "$work/1.0.1.rb"
FAKE_STATE='true false' refused 'draft or pre-release' "$brewsh" publish v1.0.1 "$work/1.0.1.rb"
FAKE_ARCHIVE=changed refused 'differs from the published release' "$brewsh" publish v1.0.1 "$work/1.0.1.rb"
[ "$(commits)" = 1 ] || die "tap changed by a refused publish"

ok "$brewsh" publish v1.0.1 "$work/1.0.1.rb"
! grep -q dummy-token-value "$work/log" || die "token printed"
[ "$(commits)" = 2 ] || die "not published"
ok "$brewsh" publish v1.0.1 "$work/1.0.1.rb"
grep -q 'nothing to push' "$work/log" || die "repeat not detected"
[ "$(commits)" = 2 ] || die "repeated deployment created a commit"
formula_for 1.0.0
refused 'refusing to downgrade' "$brewsh" publish v1.0.0 "$work/1.0.0.rb"
formula_for 1.0.1 moved
FAKE_ARCHIVE=moved refused 'checksum of the released version' "$brewsh" publish v1.0.1 "$work/1.0.1.rb"

# A concurrent change rejects the first push; the retry succeeds without force.
cat >"$TAP_URL/hooks/pre-receive" <<EOT
#!/bin/sh
[ -f "$work/rejected" ] && exit 0
touch "$work/rejected"
exit 1
EOT
chmod +x "$TAP_URL/hooks/pre-receive"
formula_for 1.1.0
ok "$brewsh" publish v1.1.0 "$work/1.1.0.rb"
grep -q retrying "$work/log" || die "no retry"
[ "$(commits)" = 3 ] || die "retry did not publish"
printf '#!/bin/sh\nexit 1\n' >"$TAP_URL/hooks/pre-receive"
formula_for 1.2.0
refused 'push failed' "$brewsh" publish v1.2.0 "$work/1.2.0.rb"

# Release gate: version, changelog and ancestry.
gate="$work/gate"
mkdir -p "$gate"
cp -R "$root/Scripts" "$root/bin" "$gate/"
v=$(/bin/bash "$gate/bin/mdmerge" --version)
echo "## [$v]" >"$gate/CHANGELOG.md"
g() { git -C "$gate" -c user.name=t -c user.email=t@example.invalid "$@"; }
g init -q
g add .
g commit -qm one
g update-ref refs/remotes/origin/main HEAD
ok "$gate/Scripts/check-release.sh" "v$v"
refused 'does not match version' "$gate/Scripts/check-release.sh" v9.9.9
g commit -qm two --allow-empty
refused 'not part of main' "$gate/Scripts/check-release.sh" "v$v"
echo '# empty' >"$gate/CHANGELOG.md"
refused 'CHANGELOG' "$gate/Scripts/check-release.sh" "v$v"

echo "Release scripts: all tests passed"
