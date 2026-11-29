---
name: androguard
category: static
install: pip install androguard
version_tested: "4.1.4"
---
# androguard

## Purpose
Python library + CLI for static analysis of DEX/APK.

## Tested usage (Python API)
```python
from androguard.core.apk import APK
a = APK("app.apk")
print(a.get_package())
print(a.get_permissions())
```

## Notes
- CLI may fail on Python 3.14; use the Python API.
- Requires `cryptography` installed via `pkg install python-cryptography`.

