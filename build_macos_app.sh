#!/bin/bash
set -e
cd "$(dirname "$0")"

APP_NAME="BeatGrid Quantizer.app"
mkdir -p "$APP_NAME/Contents/MacOS" "$APP_NAME/Contents/Resources"
SRC_DIR="."
if [ -d "macos_app" ]; then
    SRC_DIR="macos_app"
fi
cp "$SRC_DIR/Info.plist" "$APP_NAME/Contents/Info.plist"
if [ -f "$SRC_DIR/icon_1024.png" ]; then
    cp "$SRC_DIR/icon_1024.png" "$APP_NAME/Contents/Resources/AppIcon.png"
fi
if [ -f "beat_grid_quantizer.py" ]; then
    cp "beat_grid_quantizer.py" "$APP_NAME/Contents/Resources/beat_grid_quantizer.py"
fi
if [ -f "requirements.txt" ]; then
    cp "requirements.txt" "$APP_NAME/Contents/Resources/requirements.txt"
fi

echo "Compilazione interfaccia nativa SwiftUI (arm64)..."
/usr/bin/swiftc -O -parse-as-library "$SRC_DIR/BeatGridQuantizerApp.swift" -o "$APP_NAME/Contents/MacOS/BeatGridQuantizer"

echo "Firma digitale bundle macOS (codesign --force --deep -s -)..."
/usr/bin/codesign --force --deep -s - "$APP_NAME"
/usr/bin/xattr -cr "$APP_NAME" 2>/dev/null || true

echo "App compilata con successo in: $(pwd)/$APP_NAME"
