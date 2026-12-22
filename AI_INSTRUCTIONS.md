# AI Assistant Rules for GlycoWorkbench 26

1. **Single-Line Commands Only:** Never output multi-line heredocs (`<< EOF`) or backslash-continued commands, as macOS Terminal paste buffers drop characters mid-stream.
2. **No Literal URLs or Raw Markdown Headings in Shell Strings:** Assemble URLs via Python `"".join([...])` and use `chr(35)` / `chr(10)` when generating Markdown files so chat parsers do not truncate strings.
3. **Safe File Edits:** Never combine `open(f, "w")` and `open(f).read()` on the same expression; read into a variable first.
4. **Build Architecture:** Use `~/Developer/GlycoWorkbench/build.sh` to compile `GlycoWorkbench.java` against `repackage/GlycoWorkbenchMac_Cocoa_x86-64/jar_extract` + `stubs/` and package via `jpackage` with `-Xdock:name="GlycoWorkbench 26"`.
