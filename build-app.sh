#!/bin/zsh
# Builds "MC-X Control.app" in this folder. Needs only the Xcode Command Line Tools.
#   ./build-app.sh              for this Mac's own processor
#   ./build-app.sh --universal  for Apple silicon and Intel, plus a zip to share in dist/
set -e
cd "$(dirname "$0")"
case "${1:-}" in
  "") ARCHS=("$(uname -m)") ;;
  --universal) ARCHS=(arm64 x86_64) ;;
  *) echo "Usage: $0 [--universal]" >&2; exit 2 ;;
esac

# Each processor is built separately and joined with lipo, because SwiftPM's own multi-arch build can need full Xcode.
BINS=()
for ARCH in $ARCHS; do
  FLAGS=(-c release --product MCXControl --triple "$ARCH-apple-macosx26.0" --scratch-path ".build/app-$ARCH")
  swift build $FLAGS
  BINS+=("$(swift build $FLAGS --show-bin-path)/MCXControl")
done

APP="MC-X Control.app"
rm -rf "$APP"; mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
lipo -create $BINS -output "$APP/Contents/MacOS/MCXControl"
for ARCH in $ARCHS; do
  [[ " $(lipo -archs "$APP/Contents/MacOS/MCXControl") " == *" $ARCH "* ]] || { echo "The app is missing its $ARCH build" >&2; exit 1; }
done
cp Support/Info.plist "$APP/Contents/Info.plist"
ICONS="$(mktemp -d)/AppIcon.iconset"
swift Support/make-icon.swift "$ICONS"
iconutil -c icns "$ICONS" -o "$APP/Contents/Resources/AppIcon.icns"
codesign --force --deep -s - "$APP"
codesign --verify --deep --strict "$APP"
echo "Built: $PWD/$APP ($(lipo -archs "$APP/Contents/MacOS/MCXControl"))"

if [[ "${1:-}" == --universal ]]; then
  mkdir -p dist
  ZIP="dist/MC-X-Control-$(plutil -extract CFBundleShortVersionString raw Support/Info.plist)-universal.zip"
  rm -f "$ZIP"
  ditto -c -k --keepParent "$APP" "$ZIP"
  echo "Zipped: $PWD/$ZIP"
fi
