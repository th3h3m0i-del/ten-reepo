---
name: strings
category: binary
install: pkg install binutils
version_tested: binutils
---
# strings

## Purpose
Extract printable strings from any binary file. Fast triage for secrets, URLs, symbols.

## Tested flags
| Flag | Purpose |
|---|---|
| `-n 6` | min length 6 (default 4) |
| `-e l` | little-endian 32-bit (UTF-16LE hints) |
| `-t x` | print offset in hex |
| `-a` | whole file (not just data sections) |

## Example
```bash
strings -n 6 lib/arm64-v8a/libfoo.so | grep -iE 'https?://|api[_-]?key|secret'
```

## Notes
- On IL2CPP `.so` files, grep for `il2cpp_`, `UnityEngine`, `Assembly-CSharp` to confirm engine.
