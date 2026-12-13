#!/bin/bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
APP_NAME="DeskFlow"
APP_BUNDLE="$PROJECT_DIR/$APP_NAME.app"
MODULE_CACHE="/tmp/deskflow-module-cache"
ICONSET_DIR="/tmp/deskflow-AppIcon.iconset"
ICON_PNG="/tmp/deskflow-icon-1024.png"
SDK_PATH="$(xcrun --show-sdk-path)"

mkdir -p "$MODULE_CACHE"
rm -rf "$APP_BUNDLE" "$ICONSET_DIR"
mkdir -p "$APP_BUNDLE/Contents/MacOS"
mkdir -p "$APP_BUNDLE/Contents/Resources"
mkdir -p "$ICONSET_DIR"

echo "==> 生成专属液态玻璃图标..."
swiftc -O -sdk "$SDK_PATH" -module-cache-path "$MODULE_CACHE" -framework AppKit \
  "$PROJECT_DIR/generate_icon.swift" -o /tmp/deskflow-gen-icon
/tmp/deskflow-gen-icon "$ICON_PNG"

sips -z 16 16     "$ICON_PNG" --out "$ICONSET_DIR/icon_16x16.png"      >/dev/null
sips -z 32 32     "$ICON_PNG" --out "$ICONSET_DIR/icon_16x16@2x.png"   >/dev/null
sips -z 32 32     "$ICON_PNG" --out "$ICONSET_DIR/icon_32x32.png"      >/dev/null
sips -z 64 64     "$ICON_PNG" --out "$ICONSET_DIR/icon_32x32@2x.png"   >/dev/null
sips -z 128 128   "$ICON_PNG" --out "$ICONSET_DIR/icon_128x128.png"    >/dev/null
sips -z 256 256   "$ICON_PNG" --out "$ICONSET_DIR/icon_128x128@2x.png" >/dev/null
sips -z 256 256   "$ICON_PNG" --out "$ICONSET_DIR/icon_256x256.png"    >/dev/null
sips -z 512 512   "$ICON_PNG" --out "$ICONSET_DIR/icon_256x256@2x.png" >/dev/null
sips -z 512 512   "$ICON_PNG" --out "$ICONSET_DIR/icon_512x512.png"    >/dev/null
cp "$ICON_PNG"    "$ICONSET_DIR/icon_512x512@2x.png"

iconutil -c icns "$ICONSET_DIR" -o "$APP_BUNDLE/Contents/Resources/AppIcon.icns" || cp "$ICON_PNG" "$APP_BUNDLE/Contents/Resources/AppIcon.png"

echo "==> 编译 $APP_NAME 2.3.0 (Release arm64)..."
swiftc \
  -O \
  -swift-version 5 \
  -target arm64-apple-macosx14.0 \
  -sdk "$SDK_PATH" \
  -module-cache-path "$MODULE_CACHE" \
  -framework AppKit \
  -framework SwiftUI \
  -framework Combine \
  -framework AVFoundation \
  -framework IOKit \
  -framework Carbon \
  -framework ServiceManagement \
  "$PROJECT_DIR"/Sources/DeskFlow/*.swift \
  -o "$APP_BUNDLE/Contents/MacOS/$APP_NAME"

chmod +x "$APP_BUNDLE/Contents/MacOS/$APP_NAME"

cat > "$APP_BUNDLE/Contents/Info.plist" << 'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleDevelopmentRegion</key>
    <string>zh_CN</string>
    <key>CFBundleExecutable</key>
    <string>DeskFlow</string>
    <key>CFBundleIconFile</key>
    <string>AppIcon</string>
    <key>CFBundleIdentifier</key>
    <string>com.deskflow.widget</string>
    <key>CFBundleInfoDictionaryVersion</key>
    <string>6.0</string>
    <key>CFBundleName</key>
    <string>DeskFlow</string>
    <key>CFBundleDisplayName</key>
    <string>DeskFlow</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>2.3.0</string>
    <key>CFBundleVersion</key>
    <string>4</string>
    <key>LSMinimumSystemVersion</key>
    <string>14.0</string>
    <key>LSUIElement</key>
    <true/>
    <key>NSHighResolutionCapable</key>
    <true/>
</dict>
</plist>
EOF

echo "==> 本地 Ad-hoc 签名..."
codesign --force --deep --sign - "$APP_BUNDLE"

echo "==> 完成！应用位于: $APP_BUNDLE"
