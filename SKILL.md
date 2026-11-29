---
name: termux-apk-re-toolkit
version: 0.1.0
platform: termux-aarch64
root_required: false
python: "3.14"
java: "21"
---

# AI Agent Instructions — Termux APK RE Toolkit

You are an AI assisting with Android APK reverse engineering on Termux (aarch64, no root).

## Before anything
1. Read `llms.txt` to know what tools are available.
2. Read the relevant `tools/<name>.md` before invoking a tool; use the exact flags listed there.
3. Always wrap tool invocations with `env -u BASH_ENV` when parsing output programmatically.
4. Prefer `timeout <seconds> <cmd>` for any tool that may hang (jadx, apktool, r2 analysis, objection).

## Determine APK type first
```bash
env -u BASH_ENV aapt2 dump badging app.apk | head -20
unzip -l app.apk | grep -E 'classes.*\.dex|lib/.*\.so|assets/'
```

Classify:
- **Java/Kotlin APK**: has `classes.dex` > 1 MB, few `.so` files. Use `jadx` + `apktool`.
- **Unity IL2CPP**: has `libunity.so` + a large lib (often `libil2cpp.so` or renamed). `jadx` is useless. Use `workflows/unity-il2cpp.md`.
- **XAPK / split APK**: outer zip contains multiple `.apk` files. Unzip the base + config splits first.
- **Anti-cheat present** (`libxigncode.so`, `libnesec.so`, `libDexHelper.so`): do NOT attempt dynamic analysis. Static analysis only.

## Output discipline
- Log every tool invocation to `test_logs/<tool>_<flag>.log`.
- Report findings as: (a) tool used, (b) exact command, (c) stdout summary, (d) verdict.
- Never invent tool versions; read them from `tools/<name>.md` or run `env -u BASH_ENV <tool> --version`.

## Known failures on Termux
- `binwalk -B` is removed in binwalk 3.x; use `-E` or `-A`.
- `objection patchapk` fails with `ValueError: Auto is not valid SemVer string` unless `BASH_ENV` is unset.
- `apkid` cannot be installed on Python 3.14 (yara-python-dex build fails).
- `androguard` CLI may fail on Python 3.14; use the Python API.
- `frida-ps -U` needs a device or a patched APK running with frida-gadget.
- `cryptography` pip wheel breaks ABI; install via `pkg install python-cryptography`.
