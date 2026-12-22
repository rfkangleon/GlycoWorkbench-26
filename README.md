# GlycoWorkbench 26 â€” Apple Silicon Build Notes

-$Ö–çF–æW"ò6¶vW#¢¢¢&&–v‚¶ævÆVöà¢Ò¢¤÷&–v–æÂWF†÷'3¢¢¢ÆW76–ò6W&öæ’Â¶’Ö72ÂFf–BFÖW&VÆÂ„ÄuÂÓ2ã¢Ò¢¥F&vWB&6†—FV7GW&S¢¢¢ÆR6–Æ–6öâ†&ÓcFòÖ4õ2¢ÒRuntime:** Eclipse Temurin OpenJDK 21 (`aarch64`)

## Directory Layout (`~/Developer/GlycoWorkbench/`)
- `build.sh` -- Automated single-command build script that compiles `GlycoWorkbench.java`, updates the `.jar` files, builds the `.icns` icon, and packages a self-signed `.dmg` on the Desktop.
- `glycoworkbench/` -- Cloned source repository with patched `GlycoWorkbench.java`.
- `repackage/GlycoWorkbenchMac_Cocoa_x86-64/` -- Pre-compiled EUROCarbDB & third-party `.jar` libraries, `jar_extract/` unpacked classes, and compile-time `stubs/` for legacy `DJNativeSwing` / `WebBrowser` classes.

## Release History
### Version 26.1 (`GlycoWorkbench-26.1-261221.dmg`)
- Repackaged `eurocarb-glycoworkbench-1.0rc.jar` and all 60+ `lib/*.jar` dependencies for native `arm64` execution without Rosetta 2.
- Removed deprecated `-d64` flag and set max heap memory to `-Xmx1024MX.
- Patched `GlycoWorkbench.java` to disable the dead 2013 update server check and update the Home > Information ribbon to display `GlycoWorkbench 26.1` and dynamic `macOS <version> (Apple Silicon)`.
- **First-time launch note for macOS Gatekeeper:** If macOS blocks the self-signed app when shared via AirDrop or GitHub, open **System Settings > Privacy & Security** and click **Open Anyway** (or run `xattr -cr "/Applications/GlycoWorkbench 26.app"`).

## How to Rebuild or Release Future Updates (`26.1.1` / `26.2`)
1. Edit Java source files in `~/Developer/GlycoWorkbench/glycoworkbench/src/`.
2. Update `VERSION` and `DATE_STAMP` at the top of `~/Developer/GlycoWorkbench/build.sh`.
3. Run `~/Developer/GlycoWorkbench/build.sh` in Terminal.
