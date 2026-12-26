#!/bin/zsh
# Usage: release.sh <version>, for example release.sh 0.2.0
# Writes the version into the app, commits it, tags the commit and pushes both. The tag starts the Release workflow.
set -euo pipefail
cd "${0:A:h:h}"

version="${1:-}"
if [[ ! "$version" =~ '^[0-9]+\.[0-9]+\.[0-9]+$' ]]; then
    print -u2 "Usage: release.sh <version>, for example release.sh 0.2.0"
    exit 1
fi
tag="v$version"

if [[ -n "$(git status --porcelain --untracked-files=no)" ]]; then
    print -u2 "Commit your changes first, so that the release holds exactly what is committed."
    exit 1
fi
if git rev-parse --quiet --verify "refs/tags/$tag" >/dev/null || git ls-remote --exit-code --tags origin "$tag" >/dev/null; then
    print -u2 "$tag is already released."
    exit 1
fi

plutil -replace CFBundleShortVersionString -string "$version" App/Info.plist
plutil -replace CFBundleVersion -string "$version" App/Info.plist
# Nothing changes when the app already carries this version, as before its first release.
git diff --quiet App/Info.plist || git commit --quiet --message "Release $version" App/Info.plist
git tag "$tag"
git push --atomic origin HEAD "$tag"
print "Released $tag"
