#!/usr/bin/env bash
# Builds Tessellarium.app into ./build. Usage: scripts/build-app.sh [debug|release] [--install] [--run]
set -euo pipefail
cd "$(dirname "$0")/.."

CONFIG="release"
INSTALL=0
RUN=0
for arg in "$@"; do
  case "$arg" in
    debug|release) CONFIG="$arg" ;;
    --install) INSTALL=1 ;;
    --run) RUN=1 ;;
  esac
done

swift build -c "$CONFIG"
BIN_DIR="$(swift build -c "$CONFIG" --show-bin-path)"
APP="build/Tessellarium.app"

rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$BIN_DIR/Tessellarium" "$APP/Contents/MacOS/Tessellarium"
cp Resources/Info.plist "$APP/Contents/Info.plist"
cp Resources/AppIcon.icns "$APP/Contents/Resources/AppIcon.icns"

# A stable identity keeps the Accessibility permission between rebuilds; ad-hoc
# signing changes the code hash every build, so macOS forgets the permission.
# Pick an identity automatically: a self-signed "... Local Signing" certificate
# first, then an "Apple Development" one, otherwise ad-hoc.
if [[ -z "${SIGN_IDENTITY:-}" ]]; then
  IDS="$(security find-identity -v -p codesigning 2>/dev/null || true)"
  SIGN_IDENTITY="$(sed -n 's/.*"\([^"]* Local Signing\)".*/\1/p' <<<"$IDS" | head -1)"
  if [[ -z "$SIGN_IDENTITY" ]]; then
    SIGN_IDENTITY="$(sed -n 's/.*"\(Apple Development: [^"]*\)".*/\1/p' <<<"$IDS" | head -1)"
  fi
  if [[ -z "$SIGN_IDENTITY" ]]; then
    echo "WARNING: no code-signing identity found, signing ad-hoc. macOS will forget the Accessibility permission after every rebuild." >&2
    SIGN_IDENTITY="-"
  fi
fi
codesign --force --sign "$SIGN_IDENTITY" --identifier io.github.stelmach-systems.Tessellarium "$APP"
echo "Signed with: $SIGN_IDENTITY"
echo "Built: $APP"

if [[ $INSTALL -eq 1 ]]; then
  pkill -x Tessellarium 2>/dev/null || true
  rm -rf /Applications/Tessellarium.app
  cp -R "$APP" /Applications/Tessellarium.app
  APP="/Applications/Tessellarium.app"
  echo "Installed: $APP"
fi

if [[ $RUN -eq 1 ]]; then
  pkill -x Tessellarium 2>/dev/null || true
  open "$APP"
fi
