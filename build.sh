#!/bin/bash
set -e

VERSION="26.1"
DATE_STAMP="261221"
APP_NAME="GlycoWorkbench 26"
BASE_DIR="$HOME/Developer/GlycoWorkbench"
SRC_DIR="$BASE_DIR/glycoworkbench"
RAW_DIR="$BASE_DIR/repackage/GlycoWorkbenchMac_Cocoa_x86-64"
WORK_DIR="$BASE_DIR/repackage"

cd "$RAW_DIR"

# 1. Compile stubs and patched GlycoWorkbench.java into jar_extract
javac -d jar_extract stubs/chrriis/dj/nativeswing/swtimpl/*.java stubs/chrriis/dj/nativeswing/swtimpl/components/*.java stubs/org/eurocarbdb/application/glycoworkbench/WebBrowser.java
javac -d jar_extract -cp "jar_extract:lib/*" "$SRC_DIR/src/org/eurocarbdb/application/glycoworkbench/GlycoWorkbench.java"

# 2. Repackage updated JAR files cleanly
rm -f eurocarb-glycoworkbench-1.0rc.jar GlycoWorkbench.jar
jar cfm eurocarb-glycoworkbench-1.0rc.jar jar_extract/META-INF/MANIFEST.MF -C jar_extract .
cp eurocarb-glycoworkbench-1.0rc.jar GlycoWorkbench.jar

# 3. Prepare staging folder and macOS .icns icon
rm -f "$HOME/Desktop/GlycoWorkbench-${VERSION}-${DATE_STAMP}.dmg"
rm -rf "$WORK_DIR/stage" "$WORK_DIR/GlycoWorkbench.iconset" "$WORK_DIR/GlycoWorkbench.icns"
mkdir -p "$WORK_DIR/stage" "$WORK_DIR/GlycoWorkbench.iconset"
cp *.jar "$WORK_DIR/stage/"
cp -R lib gwb www examples LICENSE.txt README.txt "$WORK_DIR/stage/"
sips -z 128 128 GlycoWorkbench.png --out "$WORK_DIR/GlycoWorkbench.iconset/icon_128x128.png" >/dev/null
sips -z 256 256 GlycoWorkbench.png --out "$WORK_DIR/GlycoWorkbench.icnset/icon_128x128@2x.png" >/dev/null
iconutil -c icns "$WORK_DIR/GlycoWorkbench.iconset" -o "$WORK_DIR/GlycoWorkbench.icns"

# 4. Package and ad-hoc sign native Apple Silicon .dmg
jpackage --type dmg --name "$APP_NAME" --app-version "$VERSION" --copyright "© Alessio Ceroni et al. | Apple Silicon build by Rabigh Kangleon" --input "$WORK_DIR/stage" --main-jar eurocarb-glycoworkbench-1.0rc.jar --main-class org.eurocarbdb.application.glycoworkbench.GlycoWorkbenchSafeWrapper --icon "$WORK_DIR/GlycoWorkbench.icns" --java-options '-Xmx1024M -Xdock:name="GlycoWorkbench 26"' --dest "$HOME/Desktop"

mv "$HOME/Desktop/${APP_NAME}-${VERSION}.dmg" "$HOME/Desktop/GlycoWorkbench-${VERSION}-${DATE_STAMP}.dmg"
echo "Build complete: $HOME/Desktop/GlycoWorkbench-${VERSION}-${DATE_STAMP}.dmg"
