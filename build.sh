#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"

APP_NAME="Instagram"
BUNDLE="build/${APP_NAME}.app"

echo "Компилирую..."
mkdir -p build
swiftc Sources/InstagramMac/main.swift -O -framework AppKit -framework WebKit -o build/InstagramMacBin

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
