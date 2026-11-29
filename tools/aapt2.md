---
name: aapt2
category: metadata
install: pkg install aapt2
version_tested: "2.20-android-16.0.0_r4"
---
# aapt2

## Purpose
Android Asset Packaging Tool 2 - dump APK metadata.

## Tested flags
| Flag | Purpose |
|---|---|
| `dump badging app.apk` | package, version, permissions |
| `dump permissions app.apk` | declared permissions |
| `dump resources app.apk` | full resource table |

## Example
```bash
aapt2 dump badging app.apk > badging.log
```

