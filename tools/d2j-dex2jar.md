---
name: d2j-dex2jar
category: decompile
install: pkg install dex2jar
version_tested: unknown
---
# d2j-dex2jar

## Purpose
Convert DEX to JAR (for use with JD-GUI, CFR, Procyon).

## Tested flags
| Flag | Purpose |
|---|---|
| `d2j-dex2jar app.apk -o out.jar` | convert DEX inside APK to JAR |
| `d2j-dex2jar classes.dex` | convert one DEX |

## Example
```bash
d2j-dex2jar app.apk -o out.jar
```

## Notes
- `--version` is not supported; errors out.

