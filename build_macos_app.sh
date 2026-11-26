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

echo "Compilazione interfaccia nativa SwiftUI (arm64)..."
/usr/bin/swiftc -O -parse-as-library "$SRC_DIR/BeatGridQuantizerApp.swift" -o "$APP_NAME/Contents/MacOS/BeatGridQuantizer"

echo "App compilata con successo in: $(pwd)/$APP_NAME"
