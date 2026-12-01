#!/bin/bash
# Homebrew distribution of mdmerge.
#   homebrew.sh prepare <tag> <formula-out>   validate and test-install a published release (no credentials)
#   homebrew.sh candidate                     test the checked-out commit, including an upgrade (no publishing)
#   homebrew.sh publish <tag> <formula>       push a prepared formula to the tap (HOMEBREW_TAP_TOKEN)
#   homebrew.sh verify-tap <commit>           wait for the tap's Validate workflow
# prepare and candidate install and uninstall mdmerge; they refuse to run if it is already installed.
# shellcheck source=Scripts/lib.sh
source "$(dirname "$0")/lib.sh"
TAP_URL=${TAP_URL:-https://github.com/$TAP_REPO.git}
work=$(mktemp -d)
tapdir=
installed_by_us=
cleanup() {
  if [ -n "$installed_by_us" ]; then brew uninstall --force --formula mdmerge >/dev/null 2>&1 || true; fi
  if [ -n "$tapdir" ]; then
    brew untrust --tap "$test_tap" >/dev/null 2>&1 || true
    rm -rf "${tapdir:?}"
  fi
  rm -rf "${work:?}"
}
trap cleanup EXIT

clone_tap() { git clone -q "$TAP_URL" "$1" || die "cannot clone the tap"; }

# Registers a copy of the tap under a temporary name.
setup_test_tap() {
  ! brew list --formula mdmerge >/dev/null 2>&1 ||
    die "mdmerge is already installed by Homebrew; refusing to replace it (use a disposable machine)"
  test_tap="joergbrors/mdmerge-test-$$"
  local dir
  dir="$(brew --repository)/Library/Taps/joergbrors/homebrew-mdmerge-test-$$"
  [ ! -e "$dir" ] || die "$dir already exists"
  mkdir -p "$(dirname "$dir")"
  clone_tap "$dir"
  tapdir=$dir
  mkdir -p "$tapdir/Formula"
  if brew commands --quiet | grep -qx trust; then brew trust --tap "$test_tap"; fi
  installed_by_us=1
}

# validate_published <tag> <formula-out>
validate_published() {
  local tag=$1 version=${1#v} sha
  download_release "$tag" "$work/release.tar.gz"
  sha=$(sha256_of "$work/release.tar.gz")
  mkdir "$work/src"
  tar -xzf "$work/release.tar.gz" -C "$work/src" --strip-components 1
  [ "$(/bin/bash "$work/src/bin/mdmerge" --version)" = "$version" ] ||
    die "bin/mdmerge in release $tag reports a different version"
  check_update "$tapdir/Formula/mdmerge.rb" "$version" "$sha"
  "$ROOT/Scripts/generate-formula.sh" "$(archive_url "$tag")" "$sha" "$tapdir/Formula/mdmerge.rb"
  cp "$tapdir/Formula/mdmerge.rb" "$2"
  (cd "$tapdir" && Scripts/validate-formula.sh --install "$test_tap" Formula/mdmerge.rb)
}

case "${1:-}" in
prepare)
  [ $# = 3 ] || die "usage: $0 prepare <tag> <formula-out>"
  check_tag "$2"
  setup_test_tap
  validate_published "$2" "$3"
  ;;
candidate)
  export HOMEBREW_NO_AUTO_UPDATE=1 HOMEBREW_NO_INSTALL_CLEANUP=1 HOMEBREW_NO_ENV_HINTS=1
  version=$(/bin/bash "$ROOT/bin/mdmerge" --version)
  setup_test_tap
  name="$test_tap/mdmerge"
  formula="$tapdir/Formula/mdmerge.rb"
  # Start from the newest published release older than the candidate, to test the upgrade path.
  previous=$(gh release list --repo "$REPO" --exclude-drafts --exclude-pre-releases --limit 100 \
    --json tagName --jq '.[].tagName' | sed -nE 's/^v([0-9]+\.[0-9]+\.[0-9]+)$/\1/p' |
    sort -t. -k1,1nr -k2,2nr -k3,3nr | while read -r v; do
      if version_older "$v" "$version"; then echo "$v"; fi
    done | sed -n 1p)
  if [ -n "$previous" ]; then
    echo "== Install published $previous"
    download_release "v$previous" "$work/previous.tar.gz"
    "$ROOT/Scripts/generate-formula.sh" "$(archive_url "v$previous")" "$(sha256_of "$work/previous.tar.gz")" "$formula"
    brew install --formula "$name"
    brew test "$name"
  fi
  archive="$work/mdmerge-$version.tar.gz"
  git -C "$ROOT" archive --format=tar.gz --prefix="mdmerge-$version/" -o "$archive" HEAD
  "$ROOT/Scripts/generate-formula.sh" "file://$archive" "$(sha256_of "$archive")" "$formula"
  echo "== Ruby syntax and style"
  ruby -c "$formula"
  brew style --formula "$name"
  # Online audit needs a published URL; "prepare" runs it.
  if [ -n "$previous" ]; then
    echo "== Upgrade $previous -> $version"
    brew upgrade --formula "$name"
  else
    brew install --formula "$name"
  fi
  [ "$("$(brew --prefix)/bin/mdmerge" --version)" = "$version" ] || die "installed version is not $version"
  brew test "$name"
  echo "== Reinstall and uninstall"
  brew reinstall --formula "$name"
  brew uninstall --force --formula "$name"
  ! brew list --formula mdmerge >/dev/null 2>&1 || die "a mdmerge version is still installed"
  [ ! -e "$(brew --prefix)/bin/mdmerge" ] || die "mdmerge still present after uninstall"
  echo "Candidate $version passed."
  ;;
publish)
  [ $# = 3 ] || die "usage: $0 publish <tag> <formula>"
  tag=$2
  formula=$3
  check_tag "$tag"
  [ -f "$formula" ] || die "no such formula: $formula"
  [ -n "$(license_id)" ] ||
    die "no approved license: the owner must add LICENSE and set Scripts/license.spdx before publishing"
  [ -n "${HOMEBREW_TAP_TOKEN:-}" ] || die "HOMEBREW_TAP_TOKEN is not available"
  # Never publish a file merely because an earlier job produced it: rebuild it from the release.
  download_release "$tag" "$work/release.tar.gz"
  sha=$(sha256_of "$work/release.tar.gz")
  "$ROOT/Scripts/generate-formula.sh" "$(archive_url "$tag")" "$sha" "$work/mdmerge.rb"
  cmp -s "$work/mdmerge.rb" "$formula" || die "tested formula differs from the published release"
  for attempt in 1 2 3; do
    tap="$work/tap$attempt"
    clone_tap "$tap"
    check_update "$tap/Formula/mdmerge.rb" "${tag#v}" "$sha"
    mkdir -p "$tap/Formula"
    cp "$work/mdmerge.rb" "$tap/Formula/mdmerge.rb"
    git -C "$tap" add Formula/mdmerge.rb
    if git -C "$tap" diff --cached --quiet; then
      echo "The tap already provides mdmerge ${tag#v}; nothing to push."
      commit=$(git -C "$tap" log -1 --format=%H -- Formula/mdmerge.rb)
      break
    fi
    git -C "$tap" -c user.name='github-actions[bot]' \
      -c user.email='41898282+github-actions[bot]@users.noreply.github.com' commit -q -m "mdmerge ${tag#v}"
    commit=$(git -C "$tap" rev-parse HEAD)
    # The token reaches git only through gh, for this command; it is never written or printed.
    if GH_TOKEN="$HOMEBREW_TAP_TOKEN" git -C "$tap" -c credential.helper= \
      -c 'credential.helper=!gh auth git-credential' push -q origin HEAD:refs/heads/main; then
      echo "Pushed mdmerge ${tag#v} to $TAP_REPO."
      break
    fi
    [ "$attempt" != 3 ] ||
      die "push failed: check the token (Contents: read and write on $TAP_REPO) and branch rules"
    echo "Push rejected; retrying on the current tap state."
    sleep "${RETRY_DELAY:-5}"
  done
  echo "Tap commit: $commit"
  if [ -n "${GITHUB_OUTPUT:-}" ]; then echo "commit=$commit" >>"$GITHUB_OUTPUT"; fi
  ;;
verify-tap)
  commit=${2:-}
  [[ "$commit" =~ ^[0-9a-f]{40}$ ]] || die "usage: $0 verify-tap <commit>"
  run=
  for _ in $(seq 1 30); do
    run=$(gh run list --repo "$TAP_REPO" --workflow validate.yml --commit "$commit" --limit 1 \
      --json databaseId --jq '.[0].databaseId // empty')
    [ -z "$run" ] || break
    sleep "${RETRY_DELAY:-10}"
  done
  [ -n "$run" ] || die "no Validate run found for tap commit $commit"
  url="https://github.com/$TAP_REPO/actions/runs/$run"
  echo "Tap validation: $url"
  gh run watch "$run" --repo "$TAP_REPO" --exit-status --interval 20 >/dev/null ||
    die "tap validation failed or was cancelled: $url"
  echo "Tap validation succeeded: $url"
  if [ -n "${GITHUB_STEP_SUMMARY:-}" ]; then
    echo "mdmerge published. [Tap validation]($url) succeeded." >>"$GITHUB_STEP_SUMMARY"
  fi
  ;;
*) die "usage: $0 prepare|candidate|publish|verify-tap" ;;
esac
