#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

APP_NAME="Flotte"
DISPLAY_NAME="Flotte"
BUNDLE_ID="io.github.hoffmann371117-arch.flotte"
LSREG="/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister"

if [ -w "/Applications" ]; then
    INSTALL_BUNDLE="/Applications/${APP_NAME}.app"
    LEGACY_INSTALL="/Applications/GivernyFocus.app"
else
    INSTALL_BUNDLE="$HOME/Applications/${APP_NAME}.app"
    LEGACY_INSTALL="$HOME/Applications/GivernyFocus.app"
    mkdir -p "$HOME/Applications"
fi

CONTENTS_DIR="$INSTALL_BUNDLE/Contents"
MACOS_DIR="$CONTENTS_DIR/MacOS"
RESOURCES_DIR="$CONTENTS_DIR/Resources"

echo "[1/4] Compiling release binary..."
swift build -c release --product "$APP_NAME"
BIN_PATH="$(swift build -c release --show-bin-path)/$APP_NAME"

echo "[2/4] Cleaning legacy LaunchServices registrations..."
if [ -e "$LEGACY_INSTALL" ]; then
    "$LSREG" -u "$LEGACY_INSTALL" 2>/dev/null || true
    rm -rf "$LEGACY_INSTALL"
fi
rm -f "$ROOT_DIR/dist/GivernyFocus.app"
"$LSREG" -u "$INSTALL_BUNDLE" 2>/dev/null || true

echo "[3/4] Assembling macOS .app bundle at $INSTALL_BUNDLE..."
rm -rf "$INSTALL_BUNDLE"
mkdir -p "$MACOS_DIR" "$RESOURCES_DIR" "$ROOT_DIR/dist"
cp "$BIN_PATH" "$MACOS_DIR/$APP_NAME"
chmod +x "$MACOS_DIR/$APP_NAME"
cp "$ROOT_DIR"/src/resources/*.png "$RESOURCES_DIR/"
cp "$ROOT_DIR"/src/resources/AppIcon.icns "$RESOURCES_DIR/AppIcon.icns"

cat <<PLIST > "$CONTENTS_DIR/Info.plist"
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleInfoDictionaryVersion</key>
    <string>6.0</string>
    <key>CFBundleDevelopmentRegion</key>
    <string>en</string>
    <key>CFBundleLocalizations</key>
    <array>
        <string>en</string>
        <string>zh-Hans</string>
    </array>
    <key>CFBundleName</key>
    <string>${DISPLAY_NAME}</string>
    <key>CFBundleDisplayName</key>
    <string>${DISPLAY_NAME}</string>
    <key>CFBundleIdentifier</key>
    <string>${BUNDLE_ID}</string>
    <key>CFBundleVersion</key>
    <string>1.3.0</string>
    <key>CFBundleShortVersionString</key>
    <string>1.3.0</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleSignature</key>
    <string>????</string>
    <key>CFBundleSupportedPlatforms</key>
    <array>
        <string>MacOSX</string>
    </array>
    <key>CFBundleExecutable</key>
    <string>${APP_NAME}</string>
    <key>CFBundleIconFile</key>
    <string>AppIcon.icns</string>
    <key>LSApplicationCategoryType</key>
    <string>public.app-category.productivity</string>
    <key>LSMinimumSystemVersion</key>
    <string>13.0</string>
    <key>NSHighResolutionCapable</key>
    <true/>
    <key>NSUserNotificationAlertStyle</key>
    <string>alert</string>
</dict>
</plist>
PLIST

ln -sfn "$INSTALL_BUNDLE" "$ROOT_DIR/dist/${APP_NAME}.app"

echo "[4/4] Signing & registering $INSTALL_BUNDLE with LaunchServices..."
codesign --force --deep --identifier "$BUNDLE_ID" --sign - "$INSTALL_BUNDLE" >/dev/null 2>&1 || true
touch "$INSTALL_BUNDLE"
"$LSREG" -f "$INSTALL_BUNDLE" 2>/dev/null || true

echo "Build & install complete: $INSTALL_BUNDLE (linked at $ROOT_DIR/dist/${APP_NAME}.app)"
