---
name: file
category: binary
install: pkg install file
version_tested: file-5.48
---
# file

## Purpose
Identify file type by magic bytes (header signature), not extension.

## Tested flags
| Flag | Purpose |
|---|---|
| `file <path>` | basic type |
| `file -i <path>` | MIME type |
| `file -k <path>` | keep going (show all matches) |

## Example
```bash
file teroleri.hor
# teroleri.hor: data  <- custom encrypted, not UnityFS
```

## Notes
- If output is `data`, inspect first 16 bytes with `xxd`; check magic against known formats.
