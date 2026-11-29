---
name: xxd
category: binary
install: pkg install xxd
version_tested: "9.2.1400"
---
# xxd

## Purpose
Hex dump a file. First tool to run on unknown binary blobs.

## Tested flags
| Flag | Purpose |
|---|---|
| `-l 64` | first 64 bytes only |
| `-s 0x100` | start at offset |
| `-c 16` | 16 bytes per line |
| `-r` | reverse (hex -> binary) |
| `-p` | plain hex (no ASCII column) |

## Example
```bash
xxd -l 64 teroleri.hor
# 00000000: 0000 0000 76d7 1a6a 7f69 7374 5075 7374  ....v..j.istPust
```

## Notes
- Magic `00000000` + random bytes -> likely custom header / XOR key.
- Compare first 16 bytes against UnityFS (`556e6974794653`), ZIP (`504b0304`), ELF (`7f454c46`).
