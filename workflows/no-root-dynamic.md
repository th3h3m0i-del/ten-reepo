# Workflow: Frida No-Root (patchapk)

## Requirements
- APK WITHOUT anti-cheat (XignCode, SecNeo, DexGuard, etc.)
- objection + frida-tools + apktool + aapt2 + zipalign + apksigner

## Steps
1. Patch the APK:
   ```bash
   timeout 300 env -u BASH_ENV objection patchapk -s app.apk
   ```
2. Install:
   ```bash
   adb install app.patched.apk
   ```
3. Start the app on device.
4. List processes:
   ```bash
   frida-ps -U
   ```
5. Connect:
   ```bash
   objection -g com.pkg.name explore
   ```
6. Inside objection:
   ```
   android hooking list classes
   android hooking watch class_method com.pkg.name.Foo.bar --dump-args
   ```

## Notes
- If patchapk fails with "Auto is not valid SemVer string" -> BASH_ENV leak; prefix with `env -u BASH_ENV`.
- `frida-ps -U` without patched APK running -> "no device". Expected.
- Anti-cheat APKs will refuse to start or ban account.
