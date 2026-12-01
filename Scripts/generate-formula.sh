#!/bin/bash
# Writes the Homebrew formula. Usage: generate-formula.sh <url> <sha256> <output-file>
# shellcheck source=Scripts/lib.sh
source "$(dirname "$0")/lib.sh"
[ $# = 3 ] || die "usage: $0 <url> <sha256> <output-file>"
url=$1
sha=$2
output=$3
# Both values end up in Ruby string literals: allow no quotes, backslashes or "#".
[[ "$url" =~ ^(https|file)://[A-Za-z0-9./_~%+-]+\.tar\.gz$ ]] || die "invalid URL: '$url'"
check_sha256 "$sha"
license=$(license_id)
{
  cat <<EOT
class Mdmerge < Formula
  desc "Merge Markdown files with a clickable table of contents"
  homepage "https://github.com/$REPO"
  url "$url"
  sha256 "$sha"
EOT
  [ -z "$license" ] || printf '  license "%s"\n' "$license"
  # Quoted delimiter: the Ruby code below is written literally.
  cat <<'EOT'

  depends_on :macos

  def install
    bin.install "bin/mdmerge"
  end

  test do
    (testpath/"source/sub").mkpath
    (testpath/"source/one.md").write("# One\n")
    (testpath/"source/sub/two.MD").write("# Two\n")
    system bin/"mdmerge", testpath/"source", testpath/"merged.md"
    merged = (testpath/"merged.md").read
    assert_match "[sub/two.MD](#mdmerge-0002)", merged
    assert_match "# Two", merged
    system bin/"mdmerge", "--norecursive", testpath/"source", testpath/"flat.md"
    refute_match "# Two", (testpath/"flat.md").read
    assert_equal version.to_s, shell_output("#{bin}/mdmerge --version").strip
  end
end
EOT
} >"$output"
