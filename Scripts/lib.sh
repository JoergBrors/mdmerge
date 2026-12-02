# shellcheck shell=bash
# Shared helpers of the release scripts (sourced).
set -euo pipefail
ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
REPO=JoergBrors/mdmerge
# shellcheck disable=SC2034 # used by the sourcing script
TAP_REPO=JoergBrors/homebrew-tap

die() {
  echo "error: $*" >&2
  exit 1
}

semver='(0|[1-9][0-9]{0,8})\.(0|[1-9][0-9]{0,8})\.(0|[1-9][0-9]{0,8})'

check_tag() {
  local re="^v$semver\$"
  [[ "$1" =~ $re ]] || die "invalid release tag (expected vMAJOR.MINOR.PATCH): '$1'"
}

check_sha256() {
  [[ "$1" =~ ^[0-9a-f]{64}$ ]] || die "invalid SHA-256: '$1'"
}

# True when version $1 is older than version $2.
version_older() {
  [ "$1" != "$2" ] &&
    [ "$(printf '%s\n%s\n' "$1" "$2" | sort -t. -k1,1n -k2,2n -k3,3n | head -1)" = "$1" ]
}

archive_url() { echo "https://github.com/$REPO/archive/refs/tags/$1.tar.gz"; }

# Version and checksum of an existing formula; empty output if the file does not exist.
formula_version() {
  [ -f "$1" ] || return 0
  local v
  v=$(sed -nE 's#^  url ".*/v?([0-9]+\.[0-9]+\.[0-9]+)\.tar\.gz"$#\1#p' "$1")
  [ -n "$v" ] || die "cannot read the version of $1; refusing to overwrite it"
  echo "$v"
}
formula_sha256() { sed -nE 's/^  sha256 "([0-9a-f]{64})"$/\1/p' "$1"; }

# check_update <formula> <version> <sha256>: refuse downgrades and changed content of a released version.
check_update() {
  local old
  old=$(formula_version "$1") || exit 1
  [ -n "$old" ] || return 0
  ! version_older "$2" "$old" || die "refusing to downgrade mdmerge from $old to $2"
  [ "$old" != "$2" ] || [ "$(formula_sha256 "$1")" = "$3" ] ||
    die "checksum of the released version $2 changed (was the tag moved?)"
}

sha256_of() { shasum -a 256 "$1" | cut -d ' ' -f 1; }

# download_release <tag> <file>: only published, final releases.
download_release() {
  local state
  state=$(gh release view "$1" --repo "$REPO" --json isDraft,isPrerelease --jq '"\(.isDraft) \(.isPrerelease)"') ||
    die "no GitHub release for $1"
  [ "$state" = "false false" ] || die "release $1 is a draft or pre-release"
  curl --proto '=https' --tlsv1.2 -fLsS --retry 5 --retry-delay 3 --retry-all-errors \
    "$(archive_url "$1")" -o "$2" || die "release archive of $1 is not downloadable"
}

# License identifier approved by the repository owner (SPDX), empty while undecided.
license_id() {
  local id
  id=$(sed -e '/^#/d' -e '/^[[:space:]]*$/d' "$ROOT/Scripts/license.spdx" | head -1)
  [[ -z "$id" || "$id" =~ ^[A-Za-z0-9.+-]+$ ]] || die "invalid SPDX identifier in Scripts/license.spdx"
  echo "$id"
}
