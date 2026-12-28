#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"

APP_NAME="Instagram"
BUNDLE="build/${APP_NAME}.app"

echo "Компилирую..."
mkdir -p build
for ARCH in arm64 x86_64; do
    swiftc Sources/InstagramMac/main.swift -O -target ${ARCH}-apple-macos12.0 \
        -framework AppKit -framework WebKit -o build/InstagramMacBin-${ARCH}
done
lipo -create build/InstagramMacBin-arm64 build/InstagramMacBin-x86_64 -output build/InstagramMacBin

echo "Собираю .app..."
rm -rf "$BUNDLE"
mkdir -p "$BUNDLE/Contents/MacOS" "$BUNDLE/Contents/Resources"
cp build/InstagramMacBin "$BUNDLE/Contents/MacOS/InstagramMac"
cp Info.plist "$BUNDLE/Contents/Info.plist"
if [ -f "AppIcon.icns" ]; then
    cp AppIcon.icns "$BUNDLE/Contents/Resources/AppIcon.icns"
fi

echo "Подписываю..."
codesign --force --deep --sign - "$BUNDLE"

echo "Готово: $BUNDLE"

# --- DMG ---
echo "Собираю DMG..."
DMG="dist/${APP_NAME}.dmg"
STAGE="$(mktemp -d)"
mkdir -p dist
cp -R "$BUNDLE" "$STAGE/"
ln -s /Applications "$STAGE/Applications"
rm -f "$DMG"
hdiutil create -volname "$APP_NAME" -srcfolder "$STAGE" -ov -format UDZO "$DMG" >/dev/null
rm -rf "$STAGE"
echo "Готово: $DMG"
