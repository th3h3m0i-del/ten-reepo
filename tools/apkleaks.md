---
name: apkleaks
category: secrets
install: pip install apkleaks
version_tested: unknown
---
# apkleaks

## Purpose
Scan APK for secrets, API keys, URLs, endpoints using regex.

## Tested flags
| Flag | Purpose |
|---|---|
| `-f app.apk` | input file |
| `-o out.json` | output |
| `--json` | JSON format |
| `-p "regex"` | custom pattern |

## Example
```bash
timeout 120 apkleaks -f app.apk -o out.json --json
```

## Notes
- Strip leading "Auto wake-lock" line before JSON parsing if BASH_ENV was set.

