#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"

APP_NAME="BeatGrid Quantizer.app"
rm -rf "$APP_NAME"
mkdir -p "$APP_NAME/Contents/MacOS" "$APP_NAME/Contents/Resources"

SRC_DIR="."
if [ -d "macos_app" ]; then
    SRC_DIR="macos_app"
fi

cp "$SRC_DIR/Info.plist" "$APP_NAME/Contents/Info.plist"

ICON_SRC=""
if [ -f "$SRC_DIR/icon_1024.png" ]; then
    ICON_SRC="$SRC_DIR/icon_1024.png"
elif [ -f "icon_1024.png" ]; then
    ICON_SRC="icon_1024.png"
fi

if [ -n "$ICON_SRC" ]; then
    echo "Generazione icona macOS nativa (AppIcon.icns)..."
    ICONSET_DIR="./.AppIcon.iconset"
    rm -rf "$ICONSET_DIR"
    mkdir -p "$ICONSET_DIR"
    /usr/bin/sips -s format png -z 16 16     "$ICON_SRC" --out "$ICONSET_DIR/icon_16x16.png" >/dev/null
    /usr/bin/sips -s format png -z 32 32     "$ICON_SRC" --out "$ICONSET_DIR/icon_16x16@2x.png" >/dev/null
    /usr/bin/sips -s format png -z 32 32     "$ICON_SRC" --out "$ICONSET_DIR/icon_32x32.png" >/dev/null
    /usr/bin/sips -s format png -z 64 64     "$ICON_SRC" --out "$ICONSET_DIR/icon_32x32@2x.png" >/dev/null
    /usr/bin/sips -s format png -z 128 128   "$ICON_SRC" --out "$ICONSET_DIR/icon_128x128.png" >/dev/null
    /usr/bin/sips -s format png -z 256 256   "$ICON_SRC" --out "$ICONSET_DIR/icon_128x128@2x.png" >/dev/null
    /usr/bin/sips -s format png -z 256 256   "$ICON_SRC" --out "$ICONSET_DIR/icon_256x256.png" >/dev/null
    /usr/bin/sips -s format png -z 512 512   "$ICON_SRC" --out "$ICONSET_DIR/icon_256x256@2x.png" >/dev/null
    /usr/bin/sips -s format png -z 512 512   "$ICON_SRC" --out "$ICONSET_DIR/icon_512x512.png" >/dev/null
    /usr/bin/sips -s format png -z 1024 1024 "$ICON_SRC" --out "$ICONSET_DIR/icon_512x512@2x.png" >/dev/null
    if ! /usr/bin/iconutil -c icns "$ICONSET_DIR" -o "$APP_NAME/Contents/Resources/AppIcon.icns" 2>/dev/null; then
        /usr/bin/python3 - "$ICONSET_DIR" "$APP_NAME/Contents/Resources/AppIcon.icns" <<'PYEOF'
import struct, sys
from pathlib import Path
src = Path(sys.argv[1])
dst = Path(sys.argv[2])
entries = [
    (b"icp4", "icon_16x16.png"),
    (b"icp5", "icon_32x32.png"),
    (b"icp6", "icon_32x32@2x.png"),
    (b"ic07", "icon_128x128.png"),
    (b"ic08", "icon_256x256.png"),
    (b"ic09", "icon_512x512.png"),
    (b"ic10", "icon_512x512@2x.png"),
    (b"ic11", "icon_16x16@2x.png"),
    (b"ic12", "icon_32x32@2x.png"),
    (b"ic13", "icon_128x128@2x.png"),
    (b"ic14", "icon_256x256@2x.png"),
]
chunks = bytearray()
for ostype, name in entries:
    data = (src / name).read_bytes()
    chunks += ostype + struct.pack(">I", len(data) + 8) + data
dst.write_bytes(b"icns" + struct.pack(">I", len(chunks) + 8) + chunks)
PYEOF
    fi
    rm -rf "$ICONSET_DIR"
fi

if [ -f "beat_grid_quantizer.py" ]; then
    cp "beat_grid_quantizer.py" "$APP_NAME/Contents/Resources/beat_grid_quantizer.py"
fi
if [ -f "requirements.txt" ]; then
    cp "requirements.txt" "$APP_NAME/Contents/Resources/requirements.txt"
fi

ARCH="$(uname -m)"
echo "Compilazione interfaccia nativa SwiftUI ($ARCH)..."
/usr/bin/swiftc -O -parse-as-library "$SRC_DIR/BeatGridQuantizerApp.swift" -o "$APP_NAME/Contents/MacOS/BeatGridQuantizer"

echo "Firma digitale bundle macOS (codesign --force --deep -s -)..."
/usr/bin/codesign --force --deep -s - "$APP_NAME"
/usr/bin/xattr -cr "$APP_NAME" 2>/dev/null || true

echo "App compilata con successo in: $(pwd)/$APP_NAME"
