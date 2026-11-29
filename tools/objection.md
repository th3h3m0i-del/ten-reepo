---
name: objection
category: dynamic
install: pip install objection
version_tested: "1.12.5"
---
# objection

## Purpose
Frida wrapper, no-root APK patching via `patchapk`.

## Tested flags
| Command | Purpose |
|---|---|
| `objection patchapk -s app.apk` | inject frida-gadget and re-sign |
| `objection patchapk --use-aapt2` | use aapt2 instead of aapt |

## Example
```bash
timeout 180 env -u BASH_ENV objection patchapk -s app.apk
```

## Notes
- Requires zipalign, apksigner, apktool, aapt2.
- Fails with "Auto is not valid SemVer string" if BASH_ENV is set.
- Does NOT work on APKs with anti-cheat.

