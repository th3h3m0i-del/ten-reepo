#!/data/data/com.termux/files/usr/bin/bash
# Idempotent installer for Termux APK RE Toolkit
set -eu

echo "[*] Updating package index..."
pkg update -y >/dev/null 2>&1 || true

echo "[*] Installing system packages..."
pkg install -y python python-cryptography git openjdk-21 unzip zip xxd aapt2 apksigner zipalign apktool jadx radare2 binwalk dex2jar gh jq 2>&1 | tail -5

echo "[*] Installing pip packages..."
pip install --quiet --upgrade pip
pip install --quiet androguard apkleaks quark-engine objection frida frida-tools || echo "[!] Some pip packages failed; see above"

echo "[*] Verifying..."
for c in apktool jadx r2 rabin2 binwalk zip xxd aapt2 zipalign apksigner adb d2j-dex2jar; do
    command -v "$c" >/dev/null 2>&1 && echo "  ✓ $c" || echo "  ✗ $c"
done
python3 -c "import androguard, cryptography" 2>/dev/null && echo "  ✓ python: androguard + cryptography" || echo "  ✗ python: androguard"
echo "[+] Done. See llms.txt for usage."
