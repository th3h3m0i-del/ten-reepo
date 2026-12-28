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
umask 077

# ==================== SETUP ====================
SESSION="$(date +%Y%m%d-%H%M%S)-BUILD-SOURCE-PICKER-URI-01"
CLOUD_BASELINE="32066fc7eb2a93ef9021244c08adcd494afc4079"

GIT_ROOT="$(realpath -e "$HOME/ten-reepo")"
SOURCE_ROOT="$(realpath -e "$GIT_ROOT/ctrlui")"
BUILD_SCRIPT="$SOURCE_ROOT/ctrlui-build.sh"
HISTORY_DIR="$SOURCE_ROOT/artifacts/command-history"
BACKUP_DIR="$HOME/None/backup/ctrlui/$SESSION"
RUN_DIR="$HOME/None/tmp/ctrlui/$SESSION"
SCRIPT_SOURCE="$(realpath -e "${BASH_SOURCE[0]}")"

PACKAGE="dev.bosz.ctrlui"
COMPONENT="dev.bosz.ctrlui/.app.MainActivity"

for tool in realpath git date mkdir chmod mktemp mv cp sha256sum adb awk sed grep tail stat sleep find; do
    command -v "$tool" >/dev/null 2>&1 || {
        printf 'SETUP_FAIL | MISSING_TOOL=%s\n' "$tool"
        exit 2
    }
done

[[ -f "$BUILD_SCRIPT" ]] || {
    printf 'SETUP_FAIL | BUILD_SCRIPT_MISSING=%s\n' "$BUILD_SCRIPT"
    exit 2
}

mkdir -p "$BACKUP_DIR" "$RUN_DIR" "$HISTORY_DIR"
chmod 700 "$BACKUP_DIR" "$RUN_DIR"

LOCAL_HEAD="$(git -C "$GIT_ROOT" rev-parse HEAD)"

BUILD_LOG="$RUN_DIR/build-debug.log"
DEVICE_LOG="$RUN_DIR/adb-devices.log"
INSTALL_LOG="$RUN_DIR/install-launch.log"
LOGCAT_LOG="$RUN_DIR/picker-uri-logcat.log"
UI_BEFORE="$RUN_DIR/ui-before-process-death.xml"
UI_AFTER="$RUN_DIR/ui-after-process-death.xml"

REMOTE_BEFORE="/data/local/tmp/$SESSION-before.xml"
REMOTE_AFTER="/data/local/tmp/$SESSION-after.xml"

HISTORY_MD="$HISTORY_DIR/$SESSION.md"
HISTORY_SH="$HISTORY_DIR/$SESSION.sh"

printf 'SETUP | SESSION=%s\n' "$SESSION"
printf 'SETUP | CLOUD_BASELINE=%s\n' "$CLOUD_BASELINE"
printf 'SETUP | LOCAL_HEAD=%s\n' "$LOCAL_HEAD"
printf 'SETUP | GIT_ROOT=%s\n' "$GIT_ROOT"
printf 'SETUP | SOURCE_ROOT=%s\n' "$SOURCE_ROOT"
printf 'SETUP | BACKUP_DIR=%s\n' "$BACKUP_DIR"
printf 'SETUP | RUN_DIR=%s\n' "$RUN_DIR"

# ==================== MUTATE ====================
HISTORY_SH_TMP="$(mktemp "$HISTORY_DIR/.$SESSION.sh.XXXXXX")"
cp -p "$SCRIPT_SOURCE" "$HISTORY_SH_TMP"
chmod 600 "$HISTORY_SH_TMP"
mv -f "$HISTORY_SH_TMP" "$HISTORY_SH"

HISTORY_MD_TMP="$(mktemp "$HISTORY_DIR/.$SESSION.md.XXXXXX")"

{
    printf '# CtrlUi Command History — BUILD-SOURCE-PICKER-URI\n\n'
    printf -- '- Session: %s\n' "$SESSION"
    printf -- '- Time: %s\n' "$(date '+%Y-%m-%d %H:%M:%S %z')"
    printf '%s\n' '- Objective: device verification of Photo Picker cancellation, Template catalog boundary and process-local URI state.'
    printf -- '- Cloud baseline: th3h3m0i-del/ten-reepo main@%s\n' "$CLOUD_BASELINE"
    printf -- '- Local HEAD: %s\n' "$LOCAL_HEAD"
    printf '%s\n' '- Continues: 20261228-152400-BUILD-SOURCE-DEVICE-SMOKE-03 and 20261228-153753-PROGRESS-SMOKE-RECONCILE-01'
    printf '%s\n' '- Scope: Debug build, install, launch, manual interaction, process restart and evidence capture.'
    printf '%s\n' '- Source mutation: none.'
    printf '%s\n' '- Data policy: no uninstall, clear-data, settings changes or generated media in shared storage.'
    printf '%s\n' '- Backup: none; no existing source or user data overwritten.'
    printf -- '- Temp/log: %s\n' "$RUN_DIR"
    printf '%s\n\n' '- Status: GENERATED'
    printf '%s\n' 'Executable script is preserved verbatim in the paired .sh file.'
} > "$HISTORY_MD_TMP"

chmod 600 "$HISTORY_MD_TMP"
mv -f "$HISTORY_MD_TMP" "$HISTORY_MD"

BUILD_STATUS="NOT_RUN"
INSTALL_STATUS="NOT_ATTEMPTED"
LAUNCH_STATUS="NOT_ATTEMPTED"
PICKER_STATUS="MANUAL_PENDING"
TEMPLATE_STATUS="MANUAL_PENDING"
URI_LIFETIME_STATUS="MANUAL_PENDING"
DEVICE_STATUS="UNKNOWN"
LOGCAT_PID=""

adb devices -l > "$DEVICE_LOG" 2>&1
DEVICE_COUNT="$(adb devices | awk 'NR>1 && $2=="device" {n++} END {print n+0}')"

if [[ "$DEVICE_COUNT" -ne 1 ]]; then
    DEVICE_STATUS="FAIL_EXPECTED_ONE_DEVICE_FOUND_$DEVICE_COUNT"
else
    DEVICE_SERIAL="$(adb devices | awk 'NR>1 && $2=="device" {print $1; exit}')"
    printf 'DEVICE_SERIAL=%s\n' "$DEVICE_SERIAL"

    adb -s "$DEVICE_SERIAL" get-state

    set +e
    bash "$BUILD_SCRIPT" debug > "$BUILD_LOG" 2>&1
    BUILD_RC=$?
    set -e

    if [[ "$BUILD_RC" -eq 0 ]]; then
        BUILD_STATUS="PASS"
        APK_PATH="$(sed -n 's/^APK_PATH=//p' "$BUILD_LOG" | tail -n 1)"

        if [[ -n "$APK_PATH" && -s "$APK_PATH" ]]; then
            APK_PATH="$(realpath -e "$APK_PATH")"

            printf 'APK_PATH=%s\n' "$APK_PATH"
            printf 'APK_SIZE=%s\n' "$(stat -c '%s' "$APK_PATH")"
            sha256sum "$APK_PATH"

            set +e
            adb -s "$DEVICE_SERIAL" install -r "$APK_PATH" > "$INSTALL_LOG" 2>&1
            INSTALL_RC=$?
            set -e

            if [[ "$INSTALL_RC" -eq 0 ]]; then
                INSTALL_STATUS="PASS"

                set +e
                adb -s "$DEVICE_SERIAL" shell am start -W -n "$COMPONENT" >> "$INSTALL_LOG" 2>&1
                LAUNCH_RC=$?
                set -e

                if [[ "$LAUNCH_RC" -eq 0 ]]; then
                    LAUNCH_STATUS="PASS"
                    DEVICE_STATUS="READY"

                    adb -s "$DEVICE_SERIAL" logcat -c
                    adb -s "$DEVICE_SERIAL" logcat -v threadtime > "$LOGCAT_LOG" 2>&1 &
                    LOGCAT_PID=$!

                    printf '\n===== DEVICE TEST WINDOW 1 — 120 SECONDS =====\n'
                    printf '%s\n' \
                        '1. Vào chức năng Xây dựng và mở Chọn ảnh.' \
                        '2. Chọn một ảnh hợp lệ; xác nhận ảnh được nhận.' \
                        '3. Mở Chọn ảnh lần nữa rồi bấm Hủy; xác nhận ảnh cũ vẫn được giữ.' \
                        '4. Mở kho mẫu; xác nhận thông báo kho mẫu chưa được kết nối.' \
                        '5. Không cần thử chọn Template vì catalog hiện chưa cấu hình.'

                    sleep 120

                    adb -s "$DEVICE_SERIAL" shell uiautomator dump "$REMOTE_BEFORE" >/dev/null 2>&1 || true
                    adb -s "$DEVICE_SERIAL" pull "$REMOTE_BEFORE" "$UI_BEFORE" >/dev/null 2>&1 || true

                    printf '\n===== PROCESS RESTART =====\n'
                    adb -s "$DEVICE_SERIAL" shell am force-stop "$PACKAGE"
                    adb -s "$DEVICE_SERIAL" shell am start -W -n "$COMPONENT" >> "$INSTALL_LOG" 2>&1

                    printf '\n===== DEVICE TEST WINDOW 2 — 60 SECONDS =====\n'
                    printf '%s\n' \
                        '1. Sau khi ứng dụng mở lại, vào chức năng Xây dựng.' \
                        '2. Kiểm tra nguồn ảnh cũ không còn được chọn sau khi process đã kết thúc.' \
                        '3. Không chọn ảnh mới trong cửa sổ kiểm tra này.'

                    sleep 60

                    adb -s "$DEVICE_SERIAL" shell uiautomator dump "$REMOTE_AFTER" >/dev/null 2>&1 || true
                    adb -s "$DEVICE_SERIAL" pull "$REMOTE_AFTER" "$UI_AFTER" >/dev/null 2>&1 || true

                    if [[ -n "$LOGCAT_PID" ]]; then
                        kill "$LOGCAT_PID" 2>/dev/null || true
                        wait "$LOGCAT_PID" 2>/dev/null || true
                        LOGCAT_PID=""
                    fi

                    if [[ -s "$UI_BEFORE" && -s "$UI_AFTER" ]]; then
                        URI_LIFETIME_STATUS="UI_EVIDENCE_CAPTURED_MANUAL_REVIEW_REQUIRED"
                    else
                        URI_LIFETIME_STATUS="UI_DUMP_UNAVAILABLE"
                    fi
                else
                    LAUNCH_STATUS="FAIL"
                    DEVICE_STATUS="FAIL"
                fi
            else
                INSTALL_STATUS="FAIL"
                DEVICE_STATUS="FAIL"
            fi
        else
            BUILD_STATUS="FAIL_APK_PATH_NOT_FOUND"
            DEVICE_STATUS="FAIL"
        fi
    else
        BUILD_STATUS="FAIL"
        DEVICE_STATUS="FAIL"
    fi
fi

if [[ -n "$LOGCAT_PID" ]]; then
    kill "$LOGCAT_PID" 2>/dev/null || true
    wait "$LOGCAT_PID" 2>/dev/null || true
fi

# ==================== REPORT ====================
printf '\n===== BUILD OUTPUT =====\n'
if [[ -f "$BUILD_LOG" ]]; then
    tail -n 100 "$BUILD_LOG"
fi

printf '\n===== ADB DEVICES =====\n'
cat "$DEVICE_LOG"

printf '\n===== INSTALL AND LAUNCH =====\n'
if [[ -f "$INSTALL_LOG" ]]; then
    cat "$INSTALL_LOG"
fi

printf '\n===== UI EVIDENCE =====\n'
for file in "$UI_BEFORE" "$UI_AFTER"; do
    if [[ -s "$file" ]]; then
        printf '\nUI_FILE=%s\n' "$file"
        grep -oE 'text="[^"]*"|content-desc="[^"]*"' "$file" | head -n 100 || true
        sha256sum "$file"
    else
        printf 'UI_FILE_MISSING=%s\n' "$file"
    fi
done

printf '\n===== LOGCAT RELEVANT LINES =====\n'
if [[ -f "$LOGCAT_LOG" ]]; then
    grep -E "$PACKAGE|AndroidRuntime|FATAL EXCEPTION|Fatal signal|SecurityException|FileNotFoundException|Permission Denial" "$LOGCAT_LOG" | tail -n 150 || true
    sha256sum "$LOGCAT_LOG"
fi

printf '\n===== FILES AND HASHES =====\n'
printf 'HISTORY_MD=%s\n' "$HISTORY_MD"
printf 'HISTORY_SH=%s\n' "$HISTORY_SH"
printf 'RUN_DIR=%s\n' "$RUN_DIR"

find "$RUN_DIR" -maxdepth 1 -type f -exec sha256sum {} \;
sha256sum "$HISTORY_MD" "$HISTORY_SH"

printf '\n===== GIT STATUS =====\n'
git -C "$GIT_ROOT" status -s --untracked-files=all

printf '\n===== GIT DIFF STAT =====\n'
git -C "$GIT_ROOT" diff HEAD --stat

printf '\nREPORT | SESSION=%s\n' "$SESSION"
printf 'REPORT | DEVICE=%s\n' "$DEVICE_STATUS"
printf 'REPORT | BUILD=%s\n' "$BUILD_STATUS"
printf 'REPORT | INSTALL=%s\n' "$INSTALL_STATUS"
printf 'REPORT | LAUNCH=%s\n' "$LAUNCH_STATUS"
printf 'REPORT | PICKER_CANCEL=%s\n' "$PICKER_STATUS"
printf 'REPORT | TEMPLATE_BOUNDARY=%s\n' "$TEMPLATE_STATUS"
printf 'REPORT | URI_LIFETIME=%s\n' "$URI_LIFETIME_STATUS"
printf 'REPORT | SOURCE_MUTATION=NONE\n'
printf 'REPORT | HISTORY=LOCAL_ONLY_PENDING_PUSH\n'
# Cleanup trace/trap
set +x 2>/dev/null || true
exec 10>&- 2>/dev/null || true
trap - DEBUG 2>/dev/null || true
