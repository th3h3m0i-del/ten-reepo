---
name: frida
category: dynamic
install: pip install frida frida-tools
version_tested: "17.28.1"
---
# frida

## Purpose
Dynamic instrumentation client.

## Tested flags
| Flag | Purpose |
|---|---|
| `frida-ps -U` | list apps (needs device + frida-server OR patched APK) |
| `frida -U -f com.pkg -l script.js` | spawn and inject |

## Example
```bash
timeout 30 frida-ps -U
```

## Notes
- Requires frida-server (root) or frida-gadget-loaded app. Without device, fails with "no device".

