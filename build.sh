#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
app='build/Pantum for Mac.app'
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
cp Info.plist "$app/Contents/Info.plist"
cp {AppIcon.icns,PrinterArtwork.png,pantum-style.css} "$app/Contents/Resources/"
swiftc main.swift -o "$app/Contents/MacOS/PantumForMac" -framework AppKit -framework WebKit -framework PDFKit -framework Vision -framework ImageCaptureCore -framework Quartz
codesign --force --deep --sign - "$app"
echo "Готово: $app"
