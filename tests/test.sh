#!/bin/bash
# shellcheck disable=SC2016 # literal "$" is intended in fixtures
# CLI tests. Run with the system Bash: /bin/bash tests/test.sh
set -eo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
cli="$root/bin/mdmerge"
# Run the CLI with the same Bash as the tests.
run() { "$BASH" "$cli" "$@"; }
work=$(mktemp -d)
work=$(cd "$work" && pwd -P)
trap 'chmod -R u+rwx "$work"; rm -rf "$work"' EXIT
export TMPDIR="$work/tmp"
mkdir -p "$TMPDIR"
count=0
t() {
  count=$((count + 1))
  current=$1
}
die() {
  echo "FAIL [$current]: $*" >&2
  exit 1
}
has() { grep -Fq -e "$2" "$1" || die "'$2' missing in $1"; }
hasnt() { ! grep -Fq -e "$2" "$1" || die "'$2' unexpected in $1"; }
status() {
  local want=$1 got=0
  shift
  run "$@" >"$work/stdout" 2>"$work/stderr" || got=$?
  [ "$got" = "$want" ] || die "exit $got, expected $want: $(cat "$work/stderr")"
}
clean() {
  [ -z "$(find "$work" -name '.mdmerge.*' -o -name 'mdmerge-list.*')" ] || die "temporary files left behind"
}
mode_of() { stat -c %a "$1" 2>/dev/null || stat -f %Lp "$1"; }
new_source() {
  s="$work/$1"
  mkdir -p "$s"
}

t "syntax, including POSIX mode (regression: unexpected token '<')"
"$BASH" -n "$cli"
"$BASH" --posix -n "$cli"
! grep -Eq '(^|[[:space:]])[<>]\(' "$cli" || die "process substitution found"
[ -x "$cli" ] || die "not executable"

t "help and version"
for o in -h --help; do
  status 0 "$o"
  has "$work/stdout" norecursive
done
version=$(sed -n 's/^VERSION=//p' "$cli")
for o in -v --version; do
  status 0 "$o"
  [ "$(cat "$work/stdout")" = "$version" ] || die "wrong version"
done

t "usage errors exit 2"
status 2
status 2 onlyone
status 2 a b c
status 2 --unknown
new_source usage
printf 'x\n' >"$s/x.md"
status 2 "$s" "$work/out.txt"
status 2 "$s" ""

t "missing source and empty directory"
status 1 "$work/does-not-exist" "$work/out.md"
mkdir -p "$work/empty"
status 1 "$work/empty" "$work/made/deep/out.md"
[ ! -e "$work/made" ] || die "failed run created directories"

t "recursion, case-insensitive extension, relative labels"
new_source basic
mkdir -p "$s/sub/deeper" "$s/.hidden"
printf '# Alpha\n' >"$s/a space.md"
printf '# Beta\n' >"$s/sub/b.MD"
printf '# Gamma\n' >"$s/sub/deeper/c.mD"
printf '# Hidden\n' >"$s/.hidden/h.md"
printf 'no\n' >"$s/skip.txt"
status 0 "$s" "$work/basic.md"
has "$work/basic.md" '[.hidden/h.md](#mdmerge-0001)'
has "$work/basic.md" '[a space.md](#mdmerge-0002)'
has "$work/basic.md" '[sub/b.MD](#mdmerge-0003)'
has "$work/basic.md" '[sub/deeper/c.mD](#mdmerge-0004)'
has "$work/basic.md" '<a id="mdmerge-0004"></a>'
hasnt "$work/basic.md" skip.txt
for o in -n --norecursive norecursive; do
  status 0 "$o" "$s" "$work/flat.md"
  hasnt "$work/flat.md" Beta
  has "$work/flat.md" Alpha
done
status 0 "$s" "$work/flat.md" --norecursive
hasnt "$work/flat.md" Beta

t "relative paths, CDPATH, leading dash"
mkdir -p "$work/rel/docs" "$work/decoy/docs" "$work/rel/-dash"
printf 'real\n' >"$work/rel/docs/r.md"
printf 'decoy\n' >"$work/decoy/docs/d.md"
printf 'dash\n' >"$work/rel/-dash/d.md"
(cd "$work/rel" && CDPATH="$work/decoy" run docs out/rel.md >/dev/null)
has "$work/rel/out/rel.md" real
hasnt "$work/rel/out/rel.md" decoy
(cd "$work/rel" && run -- -dash -o.md >/dev/null)
has "$work/rel/-o.md" dash

t "special characters, Unicode, duplicate names"
new_source 'sp ecial ü'
mkdir -p "$s/a" "$s/b"
printf '1\n' >"$s/a/same.md"
printf '2\n' >"$s/b/same.md"
printf 'u\n' >"$s/Übersicht 日本.md"
printf 's\n' >"$s/x <y> & [z]_*\`.md"
printf 'q\n' >"$s/-q 'x' \"y\" \$(id).md"
status 0 "$s" "$work/special.md"
has "$work/special.md" '[a/same.md]'
has "$work/special.md" '[b/same.md]'
has "$work/special.md" 'Übersicht 日本.md'
has "$work/special.md" 'x &lt;y&gt; &amp; &#91;z&#93;&#95;&#42;&#96;.md'
has "$work/special.md" '$(id).md'
[ "$(grep -c '^<a id=' "$work/special.md")" = 5 ] || die "expected 5 anchors"

t "newline in a file name"
new_source newline
printf 'n\n' >"$s/$(printf 'two\nlines').md"
status 0 "$s" "$work/newline.md"
has "$work/newline.md" 'two&#10;lines.md'

t "content is copied unchanged, also without final newline"
new_source content
printf '```html\n<a id="x"></a>\n```\r\ntab\there \\n %%s' >"$s/a.md"
printf 'next' >"$s/b.md"
status 0 "$s" "$work/content.md"
{
  printf '# Merged Markdown Documentation\n\n## Inhaltsverzeichnis / Table of Contents\n\n'
  printf '1. [a.md](#mdmerge-0001)\n2. [b.md](#mdmerge-0002)\n'
  printf '\n\n---\n\n<a id="mdmerge-0001"></a>\n\n## 1. a.md\n\n'
  cat "$s/a.md"
  printf '\n\n---\n\n<a id="mdmerge-0002"></a>\n\n## 2. b.md\n\nnext\n'
} >"$work/expected"
cmp "$work/expected" "$work/content.md" || die "document differs"

t "table of contents links the chapters of every file"
new_source chapters
mkdir -p "$s/sub"
printf -- '---\ntitle: x\n# yaml comment\n---\n# Intro\ntext\n## Setup & <Run> [x] `c`\n```sh\n# not a heading\n```\n~~~\n## nor this\n~~~\n### Deep ###\n#nospace\n    # indented code\n# Intro\n' >"$s/a.md"
printf '## Only\r\nlast line without newline' >"$s/sub/b.md"
printf 'plain\n' >"$s/c.md"
status 0 "$s" "$work/chapters.md"
has "$work/chapters.md" '1. [a.md](#mdmerge-0001)'
has "$work/chapters.md" '   - [Intro](#mdmerge-0001-h001)'
has "$work/chapters.md" '     - [Setup &amp; &lt;Run&gt; &#91;x&#93; &#96;c&#96;](#mdmerge-0001-h002)'
has "$work/chapters.md" '       - [Deep](#mdmerge-0001-h003)'
has "$work/chapters.md" '   - [Intro](#mdmerge-0001-h004)'
has "$work/chapters.md" '   - [Only](#mdmerge-0003-h001)'
hasnt "$work/chapters.md" 'not a heading]'
hasnt "$work/chapters.md" 'nor this]'
hasnt "$work/chapters.md" 'nospace]'
hasnt "$work/chapters.md" 'yaml comment]'
hasnt "$work/chapters.md" 'mdmerge-0002-h'
# An anchor with a blank line before the heading, so that Markdown still renders a heading.
grep -Fq -A2 '<a id="mdmerge-0001-h002"></a>' "$work/chapters.md" || die "anchor missing"
[ "$(grep -A2 -F '<a id="mdmerge-0001-h002"></a>' "$work/chapters.md" | sed -n 3p)" = '## Setup & <Run> [x] `c`' ] ||
  die "heading must follow its anchor after a blank line"
# Every link of the table of contents has a target, and every target is unique.
grep -o '](#[^)]*)' "$work/chapters.md" | sed 's/^](#//; s/)$//' | while read -r id; do
  [ "$(grep -cF "<a id=\"$id\"></a>" "$work/chapters.md")" = 1 ] || die "target of #$id missing or duplicated"
done
# Original lines survive unchanged, including CRLF and a last line without newline.
for line in 'title: x' '# yaml comment' '# not a heading' '## nor this' '#nospace' '    # indented code' 'last line without newline'; do
  has "$work/chapters.md" "$line"
done
LC_ALL=C grep -q "$(printf '## Only\r')" "$work/chapters.md" || die "CR lost"
status 0 --files-only "$s" "$work/files-only.md"
hasnt "$work/files-only.md" '-h001'
hasnt "$work/files-only.md" '   - ['
status 0 -f "$s" "$work/files-only2.md"
cmp "$work/files-only.md" "$work/files-only2.md"
status 0 "$s" "$work/files-only3.md" --files-only
cmp "$work/files-only.md" "$work/files-only3.md"
cat "$s/a.md" >"$work/orig-a"
has "$work/files-only.md" '## Setup & <Run> [x] `c`'
cmp "$s/a.md" "$work/orig-a"

t "anchors stay unique when sources contain mdmerge anchors"
new_source nested
cp "$work/content.md" "$s/earlier.md"
status 0 "$s" "$work/nested.md"
has "$work/nested.md" '<a id="mdmerge1-0001"></a>'
[ "$(grep -c '^<a id="mdmerge-0001"' "$work/nested.md")" = 1 ] || die "duplicate anchor"

t "deterministic order"
new_source order
for f in c a B 10 2; do printf '%s\n' "$f" >"$s/$f-file.md"; done
status 0 "$s" "$work/order.md"
got=$(sed -n 's/^[0-9]*\. \[\(.*\)-file.md\].*/\1/p' "$work/order.md" | tr '\n' ' ')
[ "$got" = "10 2 B a c " ] || die "order: $got"
cp "$work/order.md" "$work/order.first"
LANG=de_DE.UTF-8 status 0 "$s" "$work/order.md"
cmp "$work/order.first" "$work/order.md"

t "target and its hard links are excluded; hard link stays intact"
new_source self
printf 'keep\n' >"$s/a.md"
printf 'OLD-TARGET\n' >"$s/out.md"
ln "$s/out.md" "$s/hard.md"
status 0 "$s" "$s/out.md"
hasnt "$s/out.md" OLD-TARGET
[ "$(cat "$s/hard.md")" = OLD-TARGET ] || die "hard link modified"
rm "$s/hard.md"
status 0 "$s" "$s/out.md"
hasnt "$s/out.md" '[out.md]'

t "symbolic links"
new_source links
mkdir -p "$work/outside"
printf 'SECRET\n' >"$work/outside/s.md"
printf 'in\n' >"$s/in.md"
ln -s "$work/outside/s.md" "$s/file-link.md"
ln -s "$work/outside" "$s/dir-link"
status 0 "$s" "$work/links.md"
hasnt "$work/links.md" SECRET
ln -s "$work/outside/s.md" "$work/target-link.md"
status 1 "$s" "$work/target-link.md"
[ "$(cat "$work/outside/s.md")" = SECRET ] || die "link target changed"
ln -s "$s" "$work/source-link"
status 0 "$work/source-link" "$work/via-link.md"
has "$work/via-link.md" '[in.md]'
mkdir "$work/dir.md"
status 1 "$s" "$work/dir.md"

t "target permissions"
new_source modes
printf 'm\n' >"$s/m.md"
(umask 022 && run "$s" "$work/mode-new.md" >/dev/null)
[ "$(mode_of "$work/mode-new.md")" = 644 ] || die "new file mode $(mode_of "$work/mode-new.md")"
chmod 640 "$work/mode-new.md"
status 0 "$s" "$work/mode-new.md"
[ "$(mode_of "$work/mode-new.md")" = 640 ] || die "existing mode not preserved"

t "errors keep the existing target and remove temporary files"
new_source errors
printf 'e\n' >"$s/e.md"
printf 'PREVIOUS\n' >"$work/keep.md"
status 1 "$work/empty" "$work/keep.md"
if [ "$(id -u)" != 0 ]; then
  printf 'locked\n' >"$s/f.md"
  chmod 000 "$s/f.md"
  status 1 "$s" "$work/keep.md"
  has "$work/stderr" 'Cannot read'
  rm -f "$s/f.md"
  mkdir "$s/locked"
  chmod 000 "$s/locked"
  status 1 "$s" "$work/keep.md"
  chmod 755 "$s/locked"
  mkdir "$work/readonly"
  chmod 555 "$work/readonly"
  status 1 "$s" "$work/readonly/out.md"
  has "$work/stderr" 'not writable'
  status 1 "$s" "$work/readonly/sub/out.md"
fi
[ "$(cat "$work/keep.md")" = PREVIOUS ] || die "target damaged"
clean

t "interruption and write failure"
mkdir "$work/fake"
for signal in HUP:129 INT:130 TERM:143; do
  printf '#!/bin/sh\nkill -%s "$PPID"\n' "${signal%:*}" >"$work/fake/cat"
  chmod +x "$work/fake/cat"
  PATH="$work/fake:$PATH" status "${signal#*:}" "$s" "$work/keep.md"
  [ "$(cat "$work/keep.md")" = PREVIOUS ] || die "target damaged by ${signal%:*}"
  clean
done
printf '#!/bin/sh\nexit 1\n' >"$work/fake/cat"
PATH="$work/fake:$PATH" status 1 "$s" "$work/keep.md"
[ "$(/bin/cat "$work/keep.md")" = PREVIOUS ] || die "target damaged"
clean

t "large file and many files"
new_source large
dd if=/dev/zero bs=1048576 count=50 2>/dev/null | tr '\0' x >"$s/big.md"
i=0
while [ "$i" -lt 2000 ]; do
  printf 'file %s\n' "$i" >"$s/f$i.md"
  i=$((i + 1))
done
status 0 "$s" "$work/large.md"
[ "$(grep -c '^<a id=' "$work/large.md")" = 2001 ] || die "files missing"
[ "$(wc -c <"$work/large.md")" -gt 52428800 ] || die "content missing"
clean

echo "CLI: $count test groups passed (bash $BASH_VERSION)"
