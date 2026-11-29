---
name: zipalign
category: packaging
install: pkg install zipalign
version_tested: unknown
---
# zipalign

## Purpose
Verify or apply APK alignment.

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

