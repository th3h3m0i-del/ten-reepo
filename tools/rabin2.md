---
name: rabin2
category: binary
install: pkg install radare2
version_tested: "6.2.6"
---
# rabin2

## Purpose
Extract info from ELF/PE/Mach-O: headers, strings, imports, exports, symbols.

## Tested flags
| Flag | Purpose |
|---|---|
| `-I` | binary info |
| `-z` | strings (data section) |
| `-zz` | strings (whole file) |
| `-i` | imports |
| `-E` | exports |
| `-s` | symbols |

## Example
```bash
rabin2 -I -z -i -E -s libil2cpp.so > out.log
```

