#!/bin/bash
set -eo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
cli="$root/bin/mdmerge"
bash -n "$cli"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
mkdir -p "$work/source/sub" "$work/empty"
printf '# Alpha\n' > "$work/source/a space.md"
printf '# Beta\n' > "$work/source/sub/b.MD"
bash "$cli" --help | grep -q norecursive
[ "$(bash "$cli" --version)" = 1.0.0 ]
bash "$cli" "$work/source" "$work/source/out.md"
grep -Fq '[a space.md](#mdmerge-0001)' "$work/source/out.md"
grep -Fq '[sub/b.MD](#mdmerge-0002)' "$work/source/out.md"
grep -Fq '<a id="mdmerge-0002"></a>' "$work/source/out.md"
grep -q Beta "$work/source/out.md"
bash "$cli" "$work/source" "$work/source/out.md"
! grep -q 'out.md](#' "$work/source/out.md" || exit 1
bash "$cli" "$work/source" "$work/source/out.md" --norecursive
! grep -q Beta "$work/source/out.md" || exit 1
cp "$work/source/out.md" "$work/before"
if bash "$cli" "$work/empty" "$work/source/out.md"; then exit 1; fi
cmp "$work/before" "$work/source/out.md"
if bash "$cli" --unknown; then exit 1; fi
echo "All tests passed"
