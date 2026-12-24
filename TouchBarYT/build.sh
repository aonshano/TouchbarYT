#!/bin/bash
set -e

APP_DIR="/Applications/TouchBarYT.app"
mkdir -p "$APP_DIR/Contents/MacOS" "$APP_DIR/Contents/Resources" /tmp/tb.iconset

cat << 'PLIST' > "$APP_DIR/Contents/Info.plist"
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://apple.com">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key>
    <string>TouchBarYT</string>
    <key>CFBundleIdentifier</key>
    <string>com.aons.TouchBarYT</string>
    <key>CFBundleName</key>
    <string>TouchBarYT</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0.0</string>
    <key>CFBundleVersion</key>
    <string>1</string>
    <key>CFBundleIconFile</key>
    <string>AppIcon</string>
</dict>
</plist>
PLIST

swift make_icon.swift
sips -z 512 512 /tmp/icon_1024.png --out /tmp/tb.iconset/icon_512x512.png >/dev/null
sips -z 1024 1024 /tmp/icon_1024.png --out /tmp/tb.iconset/icon_512x512@2x.png >/dev/null
iconutil -c icns /tmp/tb.iconset -o "$APP_DIR/Contents/Resources/AppIcon.icns"

swiftc TouchBarYT.swift -o "$APP_DIR/Contents/MacOS/TouchBarYT"
touch "$APP_DIR"
echo "TouchBarYT v1.0.0 installed to /Applications/TouchBarYT.app!"
