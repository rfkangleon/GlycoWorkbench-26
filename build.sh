#!/bin/bash
set -euo pipefail

VERSION="${1:-${VERSION:-26.1}}"
DATE_STAMP="${DATE_STAMP:-$(date +%y%m%d)}"
APP_NAME="GlycoWorkbench 26"
BASE_DIR="$HOME/Developer/GlycoWorkbench"
SRC_DIR="$BASE_DIR/glycoworkbench"
RAW_DIR="$BASE_DIR/repackage/GlycoWorkbenchMac_Cocoa_x86-64"
WORK_DIR="$BASE_DIR/repackage"
DMG_STAGING_NAME="${APP_NAME}-${VERSION}.dmg"
DMG_OUT="$HOME/Desktop/GlycoWorkbench-${VERSION}-${DATE_STAMP}.dmg"
MOUNT_DIR=""

cleanup() {
    if [[ -n "$MOUNT_DIR" && -d "$MOUNT_DIR" ]]; then
        if mount | grep -Fq " on $MOUNT_DIR "; then
            hdiutil detach "$MOUNT_DIR" -quiet || hdiutil detach "$MOUNT_DIR" -force -quiet || true
        fi
        rmdir "$MOUNT_DIR" 2>/dev/null || true
    fi
}
trap cleanup EXIT

# 0. Pre-flight checks (before deleting any existing artifacts)
if [[ ! "$VERSION" =~ ^[1-9][0-9]*(\.[0-9]+){0,2}$ ]]; then
    echo "Error: VERSION ('$VERSION') must match jpackage numeric format (e.g. 26.1 or 26.2.0)." >&2
    exit 1
fi
if [[ -z "$DATE_STAMP" ]]; then
    echo "Error: DATE_STAMP must not be empty." >&2
    exit 1
fi

for cmd in javac jar jpackage sips iconutil hdiutil codesign lipo file shasum mktemp; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
        echo "Error: Required command not found: $cmd" >&2
        exit 1
    fi
done

for req in \
    "$RAW_DIR" \
    "$RAW_DIR/jar_extract/META-INF/MANIFEST.MF" \
    "$RAW_DIR/GlycoWorkbench.png" \
    "$RAW_DIR/stubs/org/eurocarbdb/application/glycoworkbench/WebBrowser.java" \
    "$RAW_DIR/lib" \
    "$RAW_DIR/gwb" \
    "$RAW_DIR/www" \
    "$RAW_DIR/examples" \
    "$RAW_DIR/LICENSE.txt" \
    "$RAW_DIR/README.txt" \
    "$SRC_DIR/src/org/eurocarbdb/application/glycoworkbench/GlycoWorkbench.java"; do
    if [[ ! -e "$req" ]]; then
        echo "Error: Required path not found: $req" >&2
        exit 1
    fi
done

echo "Pre-flight checks passed (VERSION=$VERSION, DATE_STAMP=$DATE_STAMP)."

cd "$RAW_DIR"

# 1. Compile stubs and patched GlycoWorkbench.java into jar_extract
javac -d jar_extract stubs/chrriis/dj/nativeswing/swtimpl/*.java stubs/chrriis/dj/nativeswing/swtimpl/components/*.java stubs/org/eurocarbdb/application/glycoworkbench/WebBrowser.java
javac -d jar_extract -cp "jar_extract:lib/*" "$SRC_DIR/src/org/eurocarbdb/application/glycoworkbench/GlycoWorkbench.java"

# 2. Repackage updated JAR files cleanly
rm -f eurocarb-glycoworkbench-1.0rc.jar GlycoWorkbench.jar
jar cfm eurocarb-glycoworkbench-1.0rc.jar jar_extract/META-INF/MANIFEST.MF -C jar_extract .
cp eurocarb-glycoworkbench-1.0rc.jar GlycoWorkbench.jar

# 3. Prepare staging folder and full Retina macOS .icns icon
rm -f "$HOME/Desktop/$DMG_STAGING_NAME" "$DMG_OUT"
rm -rf "$WORK_DIR/stage" "$WORK_DIR/GlycoWorkbench.iconset" "$WORK_DIR/GlycoWorkbench.icns"
mkdir -p "$WORK_DIR/stage" "$WORK_DIR/GlycoWorkbench.iconset"
cp *.jar "$WORK_DIR/stage/"
cp -R lib gwb www examples LICENSE.txt README.txt "$WORK_DIR/stage/"

for spec in \
    "16:icon_16x16.png" \
    "32:icon_16x16@2x.png" \
    "32:icon_32x32.png" \
    "64:icon_32x32@2x.png" \
    "128:icon_128x128.png" \
    "256:icon_128x128@2x.png" \
    "256:icon_256x256.png" \
    "512:icon_256x256@2x.png" \
    "512:icon_512x512.png" \
    "1024:icon_512x512@2x.png"; do
    px="${spec%%:*}"
    name="${spec#*:}"
    sips -z "$px" "$px" GlycoWorkbench.png --out "$WORK_DIR/GlycoWorkbench.iconset/$name" >/dev/null
done
iconutil -c icns "$WORK_DIR/GlycoWorkbench.iconset" -o "$WORK_DIR/GlycoWorkbench.icns"

# 4. Package and ad-hoc sign native Apple Silicon .dmg
jpackage --type dmg --name "$APP_NAME" --app-version "$VERSION" --copyright "© Alessio Ceroni et al. | Apple Silicon build by Rabigh Kangleon" --input "$WORK_DIR/stage" --main-jar eurocarb-glycoworkbench-1.0rc.jar --main-class org.eurocarbdb.application.glycoworkbench.GlycoWorkbenchSafeWrapper --icon "$WORK_DIR/GlycoWorkbench.icns" --java-options '-Xmx1024M -Xdock:name="GlycoWorkbench 26"' --dest "$HOME/Desktop"

mv "$HOME/Desktop/$DMG_STAGING_NAME" "$DMG_OUT"

# 5. Post-build verification (architecture + ad-hoc signature) and SHA-256 checksum
MOUNT_DIR="$(mktemp -d)"
hdiutil attach "$DMG_OUT" -mountpoint "$MOUNT_DIR" -nobrowse -readonly -quiet
APP_BUNDLE="$MOUNT_DIR/${APP_NAME}.app"
LAUNCHER="$APP_BUNDLE/Contents/MacOS/${APP_NAME}"

if [[ ! -d "$APP_BUNDLE" ]]; then
    echo "Error: Packaged app bundle not found at $APP_BUNDLE" >&2
    exit 1
fi
if [[ ! -x "$LAUNCHER" ]]; then
    echo "Error: Launcher binary not found or not executable at $LAUNCHER" >&2
    exit 1
fi

ARCHS="$(lipo -archs "$LAUNCHER")"
if [[ " $ARCHS " != *" arm64 "* ]]; then
    echo "Error: Expected arm64 architecture for launcher, got: $ARCHS" >&2
    exit 1
fi

echo "Launcher check: $(file -b "$LAUNCHER")"
codesign --verify --deep --strict "$APP_BUNDLE"
echo "Code signature check: passed (ad-hoc)"

hdiutil detach "$MOUNT_DIR" -quiet
rmdir "$MOUNT_DIR"
MOUNT_DIR=""

CHECKSUM="$(shasum -a 256 "$DMG_OUT")"
echo "Build complete: $DMG_OUT"
echo "SHA-256: $CHECKSUM"
