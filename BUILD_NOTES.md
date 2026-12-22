# GlycoWorkbench 26 -- Apple Silicon Build Notes

- **Maintainer / Packager:** Rabigh Kangleon
- **Original Authors:** Alessio Ceroni, Kai Maass, David Damerell (LGPL-3.0)
- **Target Architecture:** Apple Silicon (`arm64` / macOS)
- **Runtime:** Eclipse Temurin OpenJDK 21 (`aarch64`)

## Download & Installation (macOS Apple Silicon)
1. Download `GlycoWorkbench-26.1-261221.dmg` from the **Releases** section on the right.
2. Open the `.dmg` and drag **GlycoWorkbench 26** into your **Applications** folder.
3. **First-time launch:** If macOS Gatekeeper blocks the self-signed app, open **System Settings > Privacy & Security**, scroll down, and click **Open Anyway** (or run `xattr -cr "/Applications/GlycoWorkbench 26.app"` in Terminal).

## Directory Layout (`~/Developer/GlycoWorkbench/`)
- `build.sh` -- Automated single-command build script with pre-flight checks, dynamic `VERSION`/`DATE_STAMP` overrides (`VERSION` defaults to `26.1`, `DATE_STAMP` defaults to today's `YYMMDD`), full Retina `.icns` iconset generation (`16x16` through `512x512@2x`), `jpackage` DMG packaging, post-build `arm64` launcher and ad-hoc code signature verification, and SHA-256 checksum output. Override version via `./build.sh 26.2` or `VERSION=26.2 ./build.sh` (and optionally `DATE_STAMP=YYMMDD`).
- `glycoworkbench/` -- Cloned source repository (`alternativeTime/glycoworkbench`) with patched `GlycoWorkbench.java`.
- `repackage/GlycoWorkbenchMac_Cocoa_x86-64/` -- Pre-compiled EUROCarbDB & third-party `.jar` libraries and compile-time `stubs/` for legacy `DJNativeSwing` / `WebBrowser` classes.

## Release History
### Version 26.1 (`GlycoWorkbench-26.1-261221.dmg`)
- Repackaged `eurocarb-glycoworkbench-1.0rc.jar` and all 60+ `lib/*.jar` dependencies for native `arm64` execution without Rosetta 2.
- Removed deprecated `-d64` flag and set max heap memory to `-Xmx1024M`.
- Patched `GlycoWorkbench.java` to disable the dead 2013 update server check and update the Home > Information ribbon to display `GlycoWorkbench 26.1` and dynamic `macOS <version> (Apple Silicon)`.
- Configured native macOS menu bar name (`-Xdock:name="GlycoWorkbench 26"`), custom `.icns` icon, Finder Get Info copyright metadata, and free ad-hoc signature via `jpackage`.

## Citation
If you use this software in your research, please cite the original GlycoWorkbench publications:

1. **Ceroni, A., Maass, K., Geyer, H., Geyer, R., Dell, A., & Haslam, S. M. (2008).** *GlycoWorkbench: A Tool for the Computer-Assisted Annotation of Mass Spectra of Glycans.* Journal of Proteome Research, 7(4), 1650-1659. https://doi.org/10.1021/pr7008252
2. **Damerell, D., Ceroni, A., Maass, K., Ranzinger, R., Dell, A., & Haslam, S. M. (2012).** *The GlycanBuilder and GlycoWorkbench glycoinformatics tools: updates and new developments.* Biological Chemistry, 393(11), 1357-1362. https://doi.org/10.1515/hsz-2012-0135
