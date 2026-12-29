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

# ==================== SETUP ====================
GIT_ROOT="$(realpath "$HOME/ten-reepo")"
SOURCE_ROOT="$(realpath "$GIT_ROOT/ctrlui")"
SESSION_ID="20261229-094500-DEVICE-WORKSPACE-02"
BASELINE="f7107bc29356628fe6edddda756ea9a9f08a4041"
APK="$SOURCE_ROOT/app/build/outputs/apk/debug/app-debug.apk"
EXPECTED_APK_SHA="4cf98b886087e852b3088f77adf50cdbfac19305dac8bb5b662f88b7377a31f2"

ANDROID_DUMPSYS="/system/bin/dumpsys"
ANDROID_AM="/system/bin/am"
ANDROID_LOGCAT="/system/bin/logcat"

TMP_ROOT="$HOME/None/tmp/ctrlui/$SESSION_ID"
HISTORY_ROOT="$SOURCE_ROOT/artifacts/command-history"
EVIDENCE_ROOT="$SOURCE_ROOT/artifacts/test-evidence/$SESSION_ID"

printf '\n========== SETUP ==========\n'
printf 'SESSION=%s\n' "$SESSION_ID"
printf 'GIT_ROOT=%s\nSOURCE_ROOT=%s\n' "$GIT_ROOT" "$SOURCE_ROOT"

BRANCH="$(git -C "$GIT_ROOT" branch --show-current)"
HEAD_SHA="$(git -C "$GIT_ROOT" rev-parse HEAD)"
APK_SHA="$(sha256sum "$APK" | awk '{print $1}')"

printf 'BRANCH=%s\nHEAD=%s\nAPK_SHA=%s\n' "$BRANCH" "$HEAD_SHA" "$APK_SHA"

[[ "$BRANCH" == "main" && "$HEAD_SHA" == "$BASELINE" ]] || {
    printf '[STOP] LOCAL_BASELINE_MISMATCH\n'
    exit 2
}

[[ "$APK_SHA" == "$EXPECTED_APK_SHA" ]] || {
    printf '[STOP] APK_HASH_MISMATCH\n'
    exit 2
}

for tool in realpath git sha256sum awk sed head grep \
            termux-open timeout sleep mkdir mktemp chmod mv cp; do
    command -v "$tool" >/dev/null 2>&1 || {
        printf '[STOP] MISSING_TERMUX_TOOL=%s\n' "$tool"
        exit 2
    }
done

for binary in "$ANDROID_DUMPSYS" "$ANDROID_AM" "$ANDROID_LOGCAT"; do
    [[ -x "$binary" ]] || {
        printf '[STOP] ANDROID_BINARY_UNAVAILABLE=%s\n' "$binary"
        exit 2
    }
done

mkdir -p "$TMP_ROOT" "$HISTORY_ROOT" "$EVIDENCE_ROOT"

HISTORY_SH="$HISTORY_ROOT/$SESSION_ID.sh"
HISTORY_MD="$HISTORY_ROOT/$SESSION_ID.md"

[[ ! -e "$HISTORY_SH" && ! -e "$HISTORY_MD" ]] || {
    printf '[STOP] HISTORY_ALREADY_EXISTS\n'
    exit 2
}

[[ -z "$(find "$EVIDENCE_ROOT" -mindepth 1 -maxdepth 1 -print -quit)" ]] || {
    printf '[STOP] EVIDENCE_ALREADY_EXISTS\n'
    exit 2
}

printf '[OK] SETUP=PASS\n'

# ==================== MUTATE ====================
printf '\n========== MUTATE ==========\n'

cp "$0" "$TMP_ROOT/history.tmp"
mv "$TMP_ROOT/history.tmp" "$HISTORY_SH"
chmod 0644 "$HISTORY_SH"

{
    printf '# %s\n\n' "$SESSION_ID"
    printf '%s\n' \
      '- Status: GENERATED' \
      '- Scope: Device verification — Build Static Workspace tranche 2.' \
      "- Cloud baseline: $BASELINE" \
      "- APK SHA-256: $EXPECTED_APK_SHA" \
      "- Evidence: artifacts/test-evidence/$SESSION_ID/" \
      '- Source mutation: none.' \
      '- Backup: none.' \
      '- Runtime: pending device interaction.' \
      '' '## Exact executable command' '' '```bash'
    cat "$HISTORY_SH"
    printf '\n```\n'
} > "$TMP_ROOT/history.md.tmp"
mv "$TMP_ROOT/history.md.tmp" "$HISTORY_MD"

cat > "$EVIDENCE_ROOT/device-checklist.md.tmp" <<'CHECKLIST'
# Device Workspace Checklist

| Test | Result |
|---|---|
| APK updated and app launched | Pending |
| Image picker opens | Pending |
| Image validation completes | Pending |
| Vision OCR returns Screen | Pending |
| Source image is displayed | Pending |
| Bounds align with source text | Pending |
| Tapping Bounds selects matching Node | Pending |
| Node list matches overlay | Pending |
| Large image remains responsive | Pending |
| No crash or fatal exception | Pending |

Manual visual assessment must be supplied by the device operator.
CHECKLIST
mv "$EVIDENCE_ROOT/device-checklist.md.tmp" "$EVIDENCE_ROOT/device-checklist.md"

printf '[OK] HISTORY=%s\n' "$HISTORY_MD"
printf '[OK] EVIDENCE=%s\n' "$EVIDENCE_ROOT"

# ==================== REPORT ====================
printf '\n========== REPORT ==========\n'

PACKAGE_UPDATE_BEFORE="$("$ANDROID_DUMPSYS" package dev.bosz.ctrlui 2>/dev/null |
    sed -n 's/^[[:space:]]*lastUpdateTime=//p' | head -n 1 || true)"

printf 'PACKAGE_UPDATE_BEFORE=%s\n' "${PACKAGE_UPDATE_BEFORE:-NOT_INSTALLED}"

printf '[ACTION] Opening Android installer. Confirm Cài đặt/Cập nhật.\n'
termux-open --content-type application/vnd.android.package-archive "$APK"

printf '[INFO] Waiting up to 180 seconds for package update confirmation...\n'

UPDATED=0
for ((attempt=1; attempt<=90; attempt++)); do
    CURRENT_UPDATE="$("$ANDROID_DUMPSYS" package dev.bosz.ctrlui 2>/dev/null |
        sed -n 's/^[[:space:]]*lastUpdateTime=//p' | head -n 1 || true)"

    if [[ -n "$CURRENT_UPDATE" && "$CURRENT_UPDATE" != "$PACKAGE_UPDATE_BEFORE" ]]; then
        UPDATED=1
        printf 'PACKAGE_UPDATE_AFTER=%s\n' "$CURRENT_UPDATE"
        break
    fi
    sleep 2
done

if [[ "$UPDATED" -ne 1 ]]; then
    printf '[STOP] APK_UPDATE_NOT_CONFIRMED\n'
    cat > "$EVIDENCE_ROOT/device-report.md.tmp" <<REPORT
# Device Workspace Test — $SESSION_ID

- APK update: NOT CONFIRMED
- Application launch: NOT PERFORMED
- Manual visual assessment: PENDING
- Overall acceptance: NOT ASSESSED
REPORT
    mv "$EVIDENCE_ROOT/device-report.md.tmp" "$EVIDENCE_ROOT/device-report.md"
    exit 3
fi

printf '[OK] APK_UPDATE=CONFIRMED\n'

"$ANDROID_AM" start -n "dev.bosz.ctrlui/.app.MainActivity"
sleep 3

printf '[ACTION] Thực hiện kiểm thử Workspace trong 150 giây.\n'
printf '[ACTION] Chọn ảnh → Tiếp tục → kiểm tra Bounds và Node → thử ảnh lớn.\n'

LOG_FILE="$EVIDENCE_ROOT/device-logcat.txt"
MEMORY_FILE="$EVIDENCE_ROOT/device-meminfo.txt"
REPORT_FILE="$EVIDENCE_ROOT/device-report.md"

LOG_RC=0
timeout 150s "$ANDROID_LOGCAT" -v threadtime -T 1 > "$LOG_FILE" 2>&1 || LOG_RC=$?

"$ANDROID_DUMPSYS" meminfo dev.bosz.ctrlui > "$MEMORY_FILE" 2>&1 || true

FATAL_COUNT="$(grep -Eic 'FATAL EXCEPTION|OutOfMemoryError|Process .* has died' "$LOG_FILE" || true)"
ERROR_COUNT="$(grep -Eic 'AndroidRuntime|SecurityException|IllegalArgumentException' "$LOG_FILE" || true)"

cat > "$TMP_ROOT/report.tmp" <<REPORT
# Device Workspace Test — $SESSION_ID

- Cloud baseline: $BASELINE
- APK SHA-256: $APK_SHA
- APK update: CONFIRMED
- Application launch: requested
- Log capture exit: $LOG_RC (124 means capture window elapsed)
- Fatal signatures: $FATAL_COUNT
- Runtime error signatures: $ERROR_COUNT
- Manual visual assessment: PENDING
- Overall acceptance: NOT ASSESSED
REPORT
mv "$TMP_ROOT/report.tmp" "$REPORT_FILE"

printf 'DEVICE_CAPTURE=COMPLETE\n'
printf 'LOG_RC=%s\nFATAL_SIGNATURES=%s\nERROR_SIGNATURES=%s\n' \
    "$LOG_RC" "$FATAL_COUNT" "$ERROR_COUNT"

printf '\n===== RUNTIME SIGNATURES =====\n'
grep -Ein 'FATAL EXCEPTION|OutOfMemoryError|Process .* has died|AndroidRuntime|SecurityException|IllegalArgumentException' \
    "$LOG_FILE" | tail -n 80 || true

printf '\n===== EVIDENCE HASHES =====\n'
sha256sum "$LOG_FILE" "$MEMORY_FILE" "$REPORT_FILE" \
    "$EVIDENCE_ROOT/device-checklist.md"

printf '\n===== GIT STATUS =====\n'
git -C "$GIT_ROOT" status -s

printf '\n===== GIT DIFF STAT =====\n'
git -C "$GIT_ROOT" diff HEAD --stat

printf '\n[RESULT] DEVICE_CAPTURE=COMPLETE; VISUAL_ACCEPTANCE=PENDING\n'
__ww_rc=$?
# Cleanup trace/trap
set +x 2>/dev/null || true
exec 10>&- 2>/dev/null || true
trap - DEBUG 2>/dev/null || true
exit "$__ww_rc"
