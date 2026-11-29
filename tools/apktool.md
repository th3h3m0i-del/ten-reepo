---
name: apktool
category: unpack
install: pkg install apktool
version_tested: 3.0.3-dirty
---
# apktool

## Purpose
Unpack and repack Android APKs (smali + resources + AndroidManifest.xml).

## Tested flags
| Flag combo | Purpose | Output |
|---|---|---|
| `d -f -q -o OUT app.apk` | full decode | smali/, res/, AndroidManifest.xml |
| `d -f -s -r -q -o OUT app.apk` | manifest only (fast) | AndroidManifest.xml only |
| `b OUT -o app_new.apk` | rebuild | new APK |

## Example
```bash
timeout 120 apktool d -f -q -o out app.apk
```

## Notes
- Wrap with `env -u BASH_ENV` to avoid "Auto wake-lock" line in output.
- For APKs with anti-cheat (XignCode), rebuilding is not feasible (signature checks).

