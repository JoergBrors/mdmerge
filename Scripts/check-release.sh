#!/bin/bash
# Gate before a GitHub release is created. Usage (in a checkout of the tag): check-release.sh <tag>
# shellcheck source=Scripts/lib.sh
source "$(dirname "$0")/lib.sh"
tag=${1:-}
check_tag "$tag"
cd "$ROOT"
version=$(/bin/bash bin/mdmerge --version)
[ "$tag" = "v$version" ] || die "tag $tag does not match version $version in bin/mdmerge"
grep -Eq "^## \[${version//./\\.}\]" CHANGELOG.md || die "CHANGELOG.md has no section [$version]"
git merge-base --is-ancestor HEAD origin/main || die "tag $tag is not part of main"
echo "Release $tag is consistent."
