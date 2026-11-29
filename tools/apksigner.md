---
name: apksigner
category: packaging
install: pkg install apksigner
version_tested: "0.9"
---
# apksigner

## Purpose
Sign or verify APK signatures.

## Tested flags
| Flag | Purpose |
|---|---|
| `verify -v app.apk` | verify signature (verbose) |
| `verify --print-certs app.apk` | print certificate chain |
| `sign --ks keystore.jks in.apk` | sign |

## Example
```bash
apksigner verify -v --print-certs app.apk
```

