---
name: zipalign
category: packaging
install: pkg install android-tools
version_tested: unknown
---
# zipalign

## Purpose
Verify or apply APK alignment.

## Install note
`zipalign` ships inside the `android-tools` package on Termux. There is **no separate `pkg install zipalign`** package (it will fail with "package not found").

```bash
pkg install android-tools
```

## Tested flags
| Flag | Purpose |
|---|---|
| `-c -v 4 app.apk` | verify 4-byte alignment (verbose) |
| `-f 4 in.apk out.apk` | align to 4-byte |

## Example
```bash
zipalign -c -v 4 app.apk
```

## Notes
- Exit 0 if aligned, 1 if not. `-h` prints usage but exits 2 (not an error).
- Binary path: `$PREFIX/bin/zipalign`
