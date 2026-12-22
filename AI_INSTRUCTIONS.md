# AI Assistant Rules for GlycoWorkbench 26

1. **Single-Line Commands Only:** Never output multi-line heredocs (`<< EOF`) or backslash-continued commands, as macOS Terminal paste buffers drop characters mid-stream.
2. **No Literal URLs or Raw Markdown Headings in Shell Strings:** Assemble URLs via Python `"".join([...])` and use `chr(35)` / `chr(10)` when generating Markdown files so chat parsers do not truncate strings.
3. **Safe File Edits:** Never combine `open(f, "w")` and `open(f).read()` on the same expression; read into a variable first.
4. **Build Architecture:** Use `~/Developer/GlycoWorkbench/build.sh` to compile `GlycoWorkbench.java` against `repackage/GlycoWorkbenchMac_Cocoa_x86-64/jar_extract` + `stubs/` and package via `jpackage` with `-Xdock:name="GlycoWorkbench 26"`.
5. **Build Script Defaults & Verification:** `build.sh` runs pre-flight checks before deleting artifacts, defaults `VERSION` to `26.1` (override via `./build.sh <ver>` or `VERSION=<ver>`) and `DATE_STAMP` to today's `YYMMDD` (override via `DATE_STAMP=<yymmdd>`), builds the full Retina `GlycoWorkbench.iconset` (`16x16` through `512x512@2x`), verifies the packaged `.dmg` launcher is `arm64` with a valid ad-hoc signature, and prints its SHA-256 checksum.
6. **Automatic Documentation Sync:** Whenever completing a feature, bug fix, or release build, automatically update `BUILD_NOTES.md`, `README.md`, and `AI_INSTRUCTIONS.md` (which `GEMINI.md` and `AGENTS.md` symlink to) to reflect the changes before wrapping up.
