#!/bin/bash
# 构建 hcli（CLI）与 HermesEnabler2GUI（界面）
set -euo pipefail
cd "$(dirname "$0")/.."

echo "==> 构建 hcli"
cargo build --release

echo "==> 构建 GUI"
mkdir -p build
# Xcode 27.3 的 swift-plugin-server 在受限沙盒下会报 malformed response，
# 需禁用宏插件沙盒才能让 SwiftUI 的 @State 宏正常展开。
xcrun swiftc -disable-sandbox -O -framework Cocoa -framework SwiftUI gui/main.swift -o build/HermesEnabler2GUI

echo "==> 组装 .app"
APP=build/HermesEnabler2.app
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp build/HermesEnabler2GUI "$APP/Contents/MacOS/HermesEnabler2GUI"
cp target/release/hcli "$APP/Contents/MacOS/hcli"
cp LICENSE THIRD_PARTY_LICENSES.md "$APP/Contents/Resources/"
if [ -f assets/AppIcon.icns ]; then cp assets/AppIcon.icns "$APP/Contents/Resources/"; fi
cat > "$APP/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleName</key><string>HermesEnabler2</string>
    <key>CFBundleDisplayName</key><string>HermesEnabler2</string>
    <key>CFBundleIdentifier</key><string>io.github.hermesenabler2.installer</string>
    <key>CFBundleVersion</key><string>2.0</string>
    <key>CFBundleShortVersionString</key><string>2.0</string>
    <key>CFBundleExecutable</key><string>HermesEnabler2GUI</string>
    <key>CFBundlePackageType</key><string>APPL</string>
    <key>CFBundleIconFile</key><string>AppIcon</string>
    <key>LSMinimumSystemVersion</key><string>13.0</string>
    <key>NSHighResolutionCapable</key><true/>
    <key>NSPrincipalClass</key><string>NSApplication</string>
</dict>
</plist>
PLIST

xattr -cr "$APP" || true
codesign --force --deep --sign - "$APP"
echo "==> 完成: $APP"
