---
name: jadx
category: decompile
install: pkg install jadx
version_tested: 1.5.7
---
# jadx

## Purpose
Decompile DEX bytecode into readable Java source.

## Tested flags
| Flag | Purpose |
|---|---|
| `-d OUT` | output directory |
| `--no-res` | skip resources (faster) |
| `--deobf` | deobfuscate names |
| `--show-bad-code` | show code even if errors |
| `-e` | export as Gradle project |

## Example
```bash
timeout 300 jadx --deobf --show-bad-code -d out app.apk
```

## Notes
- On Unity IL2CPP APKs, only `R.java` is produced (code is native, not DEX).

