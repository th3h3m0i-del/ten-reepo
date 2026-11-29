---
name: zip
category: packaging
install: pkg install zip
version_tested: "3.0-7"
---
# zip

## Purpose
Create/extract zip archives. Required by `apktool b`.

## Tested flags
| Flag | Purpose |
|---|---|
| `zip -r out.zip dir/` | recursive zip |
| `zip -d out.zip file` | delete file from zip |
| `-X` | strip extra attributes |

