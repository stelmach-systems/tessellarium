#!/usr/bin/env bash
# Prepares a release that running copies of Tessellarium will announce to their users.
#
#   scripts/make-release.sh 0.2.0            # bump version, test, build, zip
#   scripts/make-release.sh 0.2.0 --publish  # ...then commit, tag and create the GitHub Release
#
# The app checks https://api.github.com/repos/<TSUpdateRepository>/releases/latest once a day
# and compares its tag (e.g. v0.2.0) with CFBundleShortVersionString. Drafts and pre-releases
# are never announced, so you can stage a release as a draft first.
set -euo pipefail
cd "$(dirname "$0")/.."

VERSION="${1:-}"
PUBLISH=0
[[ "${2:-}" == "--publish" ]] && PUBLISH=1
if [[ ! "$VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  echo "Usage: scripts/make-release.sh X.Y.Z [--publish]" >&2
  exit 1
fi

PLIST="Resources/Info.plist"
BUILD_NUMBER=$(( $(/usr/libexec/PlistBuddy -c "Print :CFBundleVersion" "$PLIST") + 1 ))
/usr/libexec/PlistBuddy -c "Set :CFBundleShortVersionString $VERSION" "$PLIST"
/usr/libexec/PlistBuddy -c "Set :CFBundleVersion $BUILD_NUMBER" "$PLIST"
echo "Version $VERSION (build $BUILD_NUMBER)"

swift test
scripts/build-app.sh release

ZIP="build/Tessellarium-$VERSION.zip"
rm -f "$ZIP"
ditto -c -k --norsrc --noextattr --keepParent build/Tessellarium.app "$ZIP"
echo "Packed: $ZIP"

if [[ $PUBLISH -eq 1 ]]; then
  git add "$PLIST"
  git commit -m "Release $VERSION"
  git tag "v$VERSION"
  git push origin HEAD "v$VERSION"
  gh release create "v$VERSION" "$ZIP" --title "Tessellarium $VERSION" --generate-notes
  echo "Published v$VERSION. Installed copies will see it within a day (or at once with Settings → Check now)."
else
  echo "Next: commit $PLIST, then run again with --publish (or create release v$VERSION on GitHub and attach $ZIP)."
fi
