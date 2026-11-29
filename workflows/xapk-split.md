# Workflow: XAPK / Split APK

## Detection
Outer file is a ZIP containing multiple `.apk` + `manifest.json` + `icon.png`:
```bash
file app.xapk           # -> Zip archive data
unzip -l app.xapk | grep -E '\.apk$|manifest\.json'
```

## Structure (typical APKPure XAPK)
```
com.example.app.apk          <- base APK (Java/Kotlin code, manifest)
base_assets.apk              <- large assets (Unity bundles, OBB)
config.arm64_v8a.apk         <- native libs (.so) for arm64
config.xxhdpi.apk            <- density resources
manifest.json                <- XAPK metadata
```

## Steps
1. **List** inner APKs + sizes:
   ```bash
   unzip -l app.xapk | grep '\.apk'
   ```
2. **Extract only what you need** (avoid 947 MB base_assets if only analyzing code):
   ```bash
   unzip -o app.xapk "com.example.app.apk" "config.arm64_v8a.apk" -d out/
   ```
3. **Analyze base APK** (manifest, DEX):
   ```bash
   aapt2 dump badging out/com.example.app.apk
   timeout 120 apktool d -f -q -o out/apktool out/com.example.app.apk
   timeout 300 jadx --deobf -d out/jadx out/com.example.app.apk
   ```
4. **Analyze native libs** (config split):
   ```bash
   unzip -o out/config.arm64_v8a.apk "lib/arm64-v8a/*" -d out/libs/
   rabin2 -I -z -i -E -s out/libs/lib/arm64-v8a/libmain.so > out/rabin2.log
   ```
5. **Rebuild (if needed)** — split APKs cannot be rebuilt individually and reinstalled as one APK. Use `apktool b` on the base only for analysis; to run patched code you must re-sign ALL splits or merge into a universal APK.

## Notes
- `base_assets.apk` often contains Unity Addressables (`.bundle`) — use `strings` / `binwalk -E`, not `jadx`.
- Some XAPKs have encrypted `assets/*.hor` / `*.dat` — custom header; see `tools/xxd.md`.
- APKPure XAPKs may contain tracking metadata in `manifest.json`; strip before redistribution.
