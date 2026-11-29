---
name: binwalk
category: binary
install: pkg install binwalk
version_tested: "3.1.0"
---
# binwalk

## Purpose
Scan a file for embedded files, signatures, entropy.

## Tested flags
| Flag | Purpose |
|---|---|
| `-E` | entropy scan |
| `-A` | architecture scan |
| `-e` | extract known signatures |

## Example
```bash
timeout 60 binwalk -E -A teroleri.hor
```

## Notes
- `-B` is removed in binwalk 3.x; use `-E` or `-A`.
- `-E` on files > 100 MB is slow; cap with `timeout`.

