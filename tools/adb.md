---
name: adb
category: device
install: pkg install android-tools
version_tested: "1.0.41"
---
# adb

## Purpose
Android Debug Bridge.

## Tested flags
| Flag | Purpose |
|---|---|
| `adb devices` | list connected devices |
| `adb install app.apk` | install APK |
| `adb shell pm list packages` | list installed packages |

## Example
```bash
adb devices
```

