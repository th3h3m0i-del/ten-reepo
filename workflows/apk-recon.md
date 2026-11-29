# Workflow: APK Recon (static)

## Goal
Quick static analysis of an unknown APK.

## Steps
1. **Identify** the APK type:
   ```bash
   env -u BASH_ENV aapt2 dump badging app.apk | head -20
   unzip -l app.apk | grep -E 'classes.*\.dex|lib/.*\.so|assets/'
   ```
2. **Extract metadata**:
   ```bash
   aapt2 dump permissions app.apk > perm.log
   aapt2 dump badging app.apk > badging.log
   ```
3. **Decode** the APK:
   ```bash
   timeout 120 apktool d -f -q -o out_apktool app.apk
   ```
4. **Decompile** DEX (if present):
   ```bash
   timeout 300 jadx --deobf --show-bad-code -d out_jadx app.apk
   ```
5. **Scan secrets**:
   ```bash
   timeout 120 apkleaks -f app.apk -o leaks.json --json
   ```
6. **Analyze native libs**:
   ```bash
   rabin2 -I -z -i -E -s lib/arm64-v8a/libfoo.so > rabin2.log
   timeout 120 r2 -A -q -c "afl; iz" lib/arm64-v8a/libfoo.so > r2.log
   ```
7. **Verify signature**:
   ```bash
   zipalign -c -v 4 app.apk > align.log
   apksigner verify -v --print-certs app.apk > sign.log
   ```
8. **Report** in `report.md`: package, permissions, exported activities, secrets, native libs, obfuscation/anti-cheat.
