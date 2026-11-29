---
name: quark
category: behavior
install: pip install quark-engine
version_tested: "26.11.1"
---
# quark

## Purpose
Score an APK by malicious behavior using a rule set.

## Tested flags
| Flag | Purpose |
|---|---|
| `-a app.apk` | analyze APK |
| `-s` | summary only |

## Example
```bash
timeout 300 quark -a app.apk -s
```

## Notes
- Not meaningful on IL2CPP (native-only) APKs; produces empty results.


## Setup (bắt buộc)
Quark cần clone database rules trước khi chạy lần đầu:
```bash
git clone --depth 1 https://github.com/quark-engine/quark-rules.git ~/.quark-engine/quark-rules
```
