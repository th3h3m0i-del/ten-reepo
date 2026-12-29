shopt -s expand_aliases
unset BASH_ENV
if [ -n "${WW_LIVE_ENV:-}" ] && [ -r "$WW_LIVE_ENV" ]; then
	source "$WW_LIVE_ENV"
else
	if [ -f "/data/data/com.termux/files/home/WWW/config/dump/aliases" ]; then source "/data/data/com.termux/files/home/WWW/config/dump/aliases"; elif [ -f "$HOME/.bash_aliases" ]; then source "$HOME/.bash_aliases"; fi
	if [ -f "/data/data/com.termux/files/home/WWW/config/dump/functions" ]; then source "/data/data/com.termux/files/home/WWW/config/dump/functions"; elif [ -f "$HOME/.bash_functions" ]; then source "$HOME/.bash_functions"; fi
fi
ẃ() { WW_ROOT="/data/data/com.termux/files/home/WWW" command "/data/data/com.termux/files/home/WWW/bin/ww-bin" "$@"; }
termux-clipboard-get() {
	if [ -n "${WW_FAKE_CLIP:-}" ] && [ -f "$WW_FAKE_CLIP" ]; then
		cat "$WW_FAKE_CLIP"
	else
		command termux-clipboard-get "$@"
	fi
}
termux-clipboard-set() {
	if [ -n "${WW_FAKE_CLIP:-}" ]; then
		cat > "$WW_FAKE_CLIP"
	else
		command termux-clipboard-set "$@"
	fi
}
# Xtrace (default OFF, WW_XTRACE=1 on)
if [ "${WW_XTRACE:-0}" = "1" ]; then
  exec 10>"$WW_XTRACE_LOG" 2>/dev/null
  export BASH_XTRACEFD=10
  export PS4='__WWXT__ L${LINENO}: '
  set -x
fi
# DEBUG trap (default ON, WW_DEBUG_TRAP=0 off)
if [ "${WW_DEBUG_TRAP:-1}" != "0" ]; then
  __ww_trap() { if [ -n "${__WW_IN_TRAP:-}" ]; then return; fi; __WW_IN_TRAP=1; printf '%s\n' "$BASH_COMMAND" >> "$WW_TRAP_LOG"; unset __WW_IN_TRAP; }
  trap '__ww_trap' DEBUG
fi
# __WW_CONTENT_START__
#!/data/data/com.termux/files/usr/bin/bash
set -Eeuo pipefail

# === SETUP ===
GIT_ROOT="$HOME/ten-reepo"
SOURCE_ROOT="$GIT_ROOT/ctrlui"
SESSION="20261229-NODE-WORKSPACE-UX-02-DEVICE-01"
SESSION_TMP="$HOME/None/tmp/ctrlui/$SESSION"
EVIDENCE="$SOURCE_ROOT/artifacts/test-evidence/$SESSION"
APK_PATH="$SOURCE_ROOT/app/build/outputs/apk/debug/app-debug.apk"

mkdir -p "$SESSION_TMP" "$EVIDENCE" "$SOURCE_ROOT/artifacts/command-history"

printf '%s\n' "=== SETUP ==="
printf 'GIT_ROOT=%s\nSOURCE_ROOT=%s\nSESSION_TMP=%s\nEVIDENCE=%s\n' \
  "$GIT_ROOT" "$SOURCE_ROOT" "$SESSION_TMP" "$EVIDENCE"

for tool in adb sha256sum git; do
  command -v "$tool"
done

test -f "$APK_PATH"
printf 'APK_PATH=%s\n' "$APK_PATH"
sha256sum "$APK_PATH"

mapfile -t DEVICES < <(adb devices | awk 'NR>1 && $2=="device" {print $1}')
if [ "${#DEVICES[@]}" -ne 1 ]; then
  printf 'STOP: expected exactly one ADB device in device state; found %s\n' "${#DEVICES[@]}"
  adb devices -l
  exit 1
fi
SERIAL="${DEVICES[0]}"
printf 'DEVICE_SERIAL=%s\n' "$SERIAL"
adb -s "$SERIAL" get-state

# === MUTATE ===
printf '%s\n' "=== MUTATE ==="

adb -s "$SERIAL" install -r "$APK_PATH" \
  2>&1 | tee "$EVIDENCE/install.log"

adb -s "$SERIAL" shell am start -W \
  -n dev.bosz.ctrlui/.app.MainActivity \
  2>&1 | tee "$EVIDENCE/activity-start.log"

sleep 3

adb -s "$SERIAL" shell pidof dev.bosz.ctrlui \
  | tee "$EVIDENCE/process.log"

adb -s "$SERIAL" logcat -d -t 3000 \
  > "$EVIDENCE/logcat.txt"

adb -s "$SERIAL" exec-out screencap -p \
  > "$EVIDENCE/workspace-screen.png"

cp -p "$0" "$SOURCE_ROOT/artifacts/command-history/$SESSION.sh"

cat > "$SOURCE_ROOT/artifacts/command-history/$SESSION.md" <<EOF
# $SESSION

- Mục tiêu: kiểm tra Workspace Node trên thiết bị bằng Debug APK vừa Build.
- APK: $APK_PATH
- Thiết bị: $SERIAL
- Evidence: artifacts/test-evidence/$SESSION/
- Thao tác: adb install -r, mở MainActivity, ghi process/Logcat và screenshot.
- Không uninstall, clear-data hoặc sửa Source.
EOF

# === REPORT ===
printf '%s\n' "=== REPORT ==="
printf 'DEVICE_SERIAL=%s\n' "$SERIAL"
printf 'EVIDENCE_FILES:\n'
find "$EVIDENCE" -maxdepth 1 -type f -printf '%f %s bytes\n' | sort

printf 'CRASH_MARKERS:\n'
grep -Ein 'FATAL EXCEPTION|Fatal signal|ANR in |Process .* has died' \
  "$EVIDENCE/logcat.txt" || true

printf 'SCREENSHOT_HASH:\n'
sha256sum "$EVIDENCE/workspace-screen.png"

printf 'APK_HASH:\n'
sha256sum "$APK_PATH"

printf 'COMMAND_HISTORY=%s\n' "$SOURCE_ROOT/artifacts/command-history/$SESSION.sh"
printf 'GIT_STATUS:\n'
git -C "$GIT_ROOT" status -s

printf 'GIT_DIFF_HEAD_STAT:\n'
git -C "$GIT_ROOT" diff HEAD --stat

printf '%s\n' "DEVICE_CAPTURE=COMPLETED"
__ww_rc=$?
# Cleanup trace/trap
set +x 2>/dev/null || true
exec 10>&- 2>/dev/null || true
trap - DEBUG 2>/dev/null || true
exit "$__ww_rc"
