#!/usr/bin/env bash
# Builds Backstage in release mode and assembles a signed build/Backstage.app.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
APP="$ROOT/build/Backstage.app"

cd "$ROOT"
swift build -c release

rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$(swift build -c release --show-bin-path)/Backstage" "$APP/Contents/MacOS/Backstage"
cp "$ROOT/Resources/Info.plist" "$APP/Contents/Info.plist"
cp "$ROOT/Resources/AppIcon.icns" "$APP/Contents/Resources/AppIcon.icns"

# Prefer a stable signing identity so the Screen Recording permission survives rebuilds.
IDENTITY="${BACKSTAGE_SIGN_IDENTITY:-$(security find-identity -v -p codesigning | awk -F'"' '/Apple Development|Developer ID Application/ {print $2; exit}')}"
if [[ -n "$IDENTITY" ]]; then
    echo "Signing with: $IDENTITY"
    codesign --force --options runtime --sign "$IDENTITY" "$APP"
else
    echo "warning: no code-signing identity found, using ad-hoc signing." >&2
    echo "warning: macOS will ask for Screen Recording permission again after each rebuild." >&2
    codesign --force --sign - "$APP"
fi

echo "Built $APP"
