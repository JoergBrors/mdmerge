#!/bin/bash
set -eo pipefail
: "${TAG:?TAG required}"
[[ "$TAG" =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]]
version=${TAG#v}
tap="$RUNNER_TEMP/mdmerge-tap"
url="https://github.com/JoergBrors/mdmerge/archive/refs/tags/$TAG.tar.gz"
case "${1:-}" in
prepare)
  git clone https://github.com/JoergBrors/homebrew-tap.git "$tap"
  curl -fLsS --retry 3 "$url" -o "$RUNNER_TEMP/mdmerge.tar.gz"
  sha=$(shasum -a 256 "$RUNNER_TEMP/mdmerge.tar.gz" | cut -d ' ' -f 1)
  old=$(sed -nE 's/^ *version "([0-9.]+)"/\1/p' "$tap/Formula/mdmerge.rb" 2>/dev/null || true)
  if [ -n "$old" ]; then
    ruby -rrubygems -e 'abort "Refusing downgrade" if Gem::Version.new(ARGV[0]) < Gem::Version.new(ARGV[1])' "$version" "$old"
  fi
  cat > "$tap/Formula/mdmerge.rb" <<EOF
class Mdmerge < Formula
  desc "Merge Markdown files with a clickable table of contents"
  homepage "https://github.com/JoergBrors/mdmerge"
  url "$url"
  version "$version"
  sha256 "$sha"

  depends_on :macos

  def install
    bin.install "bin/mdmerge"
    chmod 0755, bin/"mdmerge"
  end

  test do
    (testpath/"source").mkpath
    (testpath/"source/one.md").write("# One\n")
    system bin/"mdmerge", testpath/"source", testpath/"merged.md"
    assert_match "# One", (testpath/"merged.md").read
    assert_match "mdmerge-0001", (testpath/"merged.md").read
    assert_equal version.to_s, shell_output("#{bin}/mdmerge --version").strip
  end
end
EOF
  name=joergbrors/tap-under-test
  location="$(brew --repository)/Library/Taps/joergbrors/homebrew-tap-under-test"
  mkdir -p "$(dirname "$location")"
  cp -R "$tap" "$location"
  if brew commands --quiet | grep -qx trust; then brew trust --tap "$name"; fi
  cd "$location"
  bash Scripts/validate-formula.sh --install "$name" Formula/mdmerge.rb
  ;;
publish)
  : "${HOMEBREW_TAP_TOKEN:?Missing HOMEBREW_TAP_TOKEN}"
  cd "$tap"
  git add Formula/mdmerge.rb
  if git diff --cached --quiet; then exit 0; fi
  git -c user.name='github-actions[bot]' -c user.email='41898282+github-actions[bot]@users.noreply.github.com' commit -m "mdmerge $version"
  GH_TOKEN="$HOMEBREW_TAP_TOKEN" git -c credential.helper= -c 'credential.helper=!gh auth git-credential' push origin HEAD:refs/heads/main
  ;;
*) exit 2 ;;
esac
