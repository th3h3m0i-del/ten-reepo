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
SESSION="$(date +%Y%m%d-%H%M%S)-DEVICE-WORKSPACE-03"
GIT_ROOT="$(realpath -e "$HOME/ten-reepo")"
SOURCE_ROOT="$(realpath -e "$GIT_ROOT/ctrlui")"
BUILD_SCRIPT="$SOURCE_ROOT/ctrlui-build.sh"
HISTORY_DIR="$SOURCE_ROOT/artifacts/command-history"
EVIDENCE_ROOT="$SOURCE_ROOT/artifacts/test-evidence"
EVIDENCE_DIR="$EVIDENCE_ROOT/$SESSION"
RUN_DIR="$HOME/None/tmp/ctrlui/$SESSION"
SCRIPT_SOURCE="$(realpath -e "${BASH_SOURCE[0]}")"

PACKAGE="dev.bosz.ctrlui"
COMPONENT="dev.bosz.ctrlui/.app.MainActivity"

for tool in realpath git date mkdir chmod mktemp mv cp sha256sum awk sed grep tail stat adb file tr sleep cat; do
    command -v "$tool" >/dev/null 2>&1 || {
        printf '[STOP] MISSING_TOOL=%s\n' "$tool"
        exit 2
    }
done

[[ -f "$BUILD_SCRIPT" ]] || {
    printf '[STOP] BUILD_SCRIPT_MISSING=%s\n' "$BUILD_SCRIPT"
    exit 2
}

[[ -f "$SOURCE_ROOT/Progress.md" ]] || {
    printf '[STOP] PROGRESS_MISSING\n'
    exit 2
}

[[ -f "$SCRIPT_SOURCE" ]] || {
    printf '[STOP] SCRIPT_SOURCE_MISSING\n'
    exit 2
}

mkdir -p "$HISTORY_DIR" "$EVIDENCE_DIR" "$RUN_DIR"
chmod 700 "$RUN_DIR"

LOCAL_HEAD="$(git -C "$GIT_ROOT" rev-parse HEAD)"

DEVICE_LOG="$RUN_DIR/adb-devices.log"
BUILD_LOG="$RUN_DIR/build-debug.log"
INSTALL_LOG="$RUN_DIR/install-launch.log"
LOGCAT_RAW="$RUN_DIR/logcat-raw.log"
LOGCAT_SESSION="$RUN_DIR/logcat-session.log"
PID_LOG="$RUN_DIR/process.log"
SCREENSHOT="$RUN_DIR/launch-screen.png"

HISTORY_SH="$HISTORY_DIR/$SESSION.sh"
HISTORY_MD="$HISTORY_DIR/$SESSION.md"

BUILD_STATUS="NOT_RUN"
INSTALL_STATUS="NOT_ATTEMPTED"
LAUNCH_STATUS="NOT_ATTEMPTED"
PROCESS_STATUS="NOT_CHECKED"
CRASH_STATUS="NOT_CHECKED"
SCREENSHOT_STATUS="NOT_CAPTURED"
DEVICE_SMOKE="BLOCKED"
WORKSPACE_VISUAL="MANUAL_PENDING"
DEVICE_SERIAL=""
APK_PATH=""

printf '\n========== SETUP ==========\n'
printf 'SESSION=%s\n' "$SESSION"
printf 'GIT_ROOT=%s\n' "$GIT_ROOT"
printf 'SOURCE_ROOT=%s\n' "$SOURCE_ROOT"
printf 'LOCAL_HEAD=%s\n' "$LOCAL_HEAD"
printf 'BUILD_SCRIPT=%s\n' "$BUILD_SCRIPT"
printf 'HISTORY_DIR=%s\n' "$HISTORY_DIR"
printf 'EVIDENCE_DIR=%s\n' "$EVIDENCE_DIR"
printf 'RUN_DIR=%s\n' "$RUN_DIR"

# ==================== MUTATE ====================
adb devices -l > "$DEVICE_LOG" 2>&1

DEVICE_COUNT="$(adb devices | awk 'NR > 1 && $2 == "device" { n++ } END { print n+0 }')"

printf '\nADB_DEVICE_COUNT=%s\n' "$DEVICE_COUNT"

if [[ "$DEVICE_COUNT" -ne 1 ]]; then
    DEVICE_SMOKE="BLOCKED_DEVICE_COUNT"
    printf '[STOP] EXPECTED_EXACTLY_ONE_DEVICE_STATE_DEVICE\n'
else
    DEVICE_SERIAL="$(adb devices | awk 'NR > 1 && $2 == "device" { print $1; exit }')"
    printf 'DEVICE_SERIAL=%s\n' "$DEVICE_SERIAL"

    adb -s "$DEVICE_SERIAL" get-state

    # Build only through the official orchestrator.
    set +e
    (
        cd "$SOURCE_ROOT"
        bash "$BUILD_SCRIPT" debug
    ) > "$BUILD_LOG" 2>&1
    BUILD_RC=$?
    set -e

    if [[ "$BUILD_RC" -ne 0 ]]; then
        BUILD_STATUS="FAIL"
        DEVICE_SMOKE="FAIL_BUILD"
    else
        BUILD_STATUS="PASS"

        APK_PATH="$(sed -n 's/^APK_PATH=//p' "$BUILD_LOG" | tail -n 1 | tr -d '\r')"

        if [[ -z "$APK_PATH" ]]; then
            BUILD_STATUS="FAIL_APK_PATH_MISSING"
            DEVICE_SMOKE="FAIL_APK_PATH"
        else
            if [[ "$APK_PATH" != /* ]]; then
                APK_PATH="$(realpath -e "$SOURCE_ROOT/$APK_PATH" 2>/dev/null || true)"
            else
                APK_PATH="$(realpath -e "$APK_PATH" 2>/dev/null || true)"
            fi

            if [[ -z "$APK_PATH" || ! -s "$APK_PATH" ]]; then
                BUILD_STATUS="FAIL_APK_NOT_FOUND"
                DEVICE_SMOKE="FAIL_APK_MISSING"
            else
                printf 'APK_PATH=%s\n' "$APK_PATH"
                printf 'APK_SIZE=%s\n' "$(stat -c '%s' "$APK_PATH")"
                sha256sum "$APK_PATH"

                # Update install without uninstalling or clearing application data.
                set +e
                adb -s "$DEVICE_SERIAL" install -r "$APK_PATH" > "$INSTALL_LOG" 2>&1
                INSTALL_RC=$?
                set -e

                if [[ "$INSTALL_RC" -ne 0 ]]; then
                    INSTALL_STATUS="FAIL"
                    DEVICE_SMOKE="FAIL_INSTALL"
                else
                    INSTALL_STATUS="PASS"

                    START_EPOCH="$(date +%s)"

                    set +e
                    adb -s "$DEVICE_SERIAL" shell am start -W -n "$COMPONENT" >> "$INSTALL_LOG" 2>&1
                    LAUNCH_RC=$?
                    set -e

                    if [[ "$LAUNCH_RC" -ne 0 ]]; then
                        LAUNCH_STATUS="FAIL"
                        DEVICE_SMOKE="FAIL_LAUNCH"
                    else
                        LAUNCH_STATUS="PASS"

                        sleep 2

                        set +e
                        adb -s "$DEVICE_SERIAL" shell pidof "$PACKAGE" > "$PID_LOG" 2>&1
                        PID_RC=$?
                        set -e

                        if [[ "$PID_RC" -eq 0 && -s "$PID_LOG" ]]; then
                            PROCESS_STATUS="PASS"
                        else
                            PROCESS_STATUS="FAIL"
                        fi

                        # Preserve existing device logs; do not clear logcat.
                        set +e
                        adb -s "$DEVICE_SERIAL" logcat -d -v epoch -t 2000 > "$LOGCAT_RAW" 2>&1
                        LOGCAT_RC=$?
                        set -e

                        if [[ "$LOGCAT_RC" -eq 0 ]]; then
                            awk -v since="$START_EPOCH" '
                                $1 ~ /^[0-9]+(\.[0-9]+)?$/ && $1+0 >= since { print }
                            ' "$LOGCAT_RAW" > "$LOGCAT_SESSION"

                            if grep -Eiq 'FATAL EXCEPTION|Fatal signal|am_crash|Process: dev\.bosz\.ctrlui' "$LOGCAT_SESSION"; then
                                CRASH_STATUS="FOUND"
                            else
                                CRASH_STATUS="NO_MARKER_FOUND"
                            fi
                        else
                            CRASH_STATUS="LOGCAT_FAILED"
                        fi

                        # Capture the current app screen without writing to shared storage.
                        set +e
                        adb -s "$DEVICE_SERIAL" exec-out screencap -p > "$SCREENSHOT"
                        SCREENSHOT_RC=$?
                        set -e

                        if [[ "$SCREENSHOT_RC" -eq 0 && -s "$SCREENSHOT" ]] &&
                           file "$SCREENSHOT" | grep -qi 'PNG image data'; then
                            SCREENSHOT_STATUS="PASS"
                        else
                            SCREENSHOT_STATUS="FAIL"
                        fi

                        if [[ "$PROCESS_STATUS" == "PASS" &&
                              "$CRASH_STATUS" == "NO_MARKER_FOUND" ]]; then
                            DEVICE_SMOKE="PASS"
                        else
                            DEVICE_SMOKE="FAIL_RUNTIME"
                        fi
                    fi
                fi
            fi
        fi
    fi
fi

# Copy generated evidence into the repository using same-directory atomic renames.
for item in adb-devices.log build-debug.log install-launch.log process.log logcat-raw.log logcat-session.log; do
    source_file="$RUN_DIR/$item"
    if [[ -f "$source_file" ]]; then
        target_tmp="$EVIDENCE_DIR/.$item.tmp"
        cp "$source_file" "$target_tmp"
        chmod 600 "$target_tmp"
        mv -f "$target_tmp" "$EVIDENCE_DIR/$item"
    fi
done

if [[ -s "$SCREENSHOT" ]]; then
    target_tmp="$EVIDENCE_DIR/.launch-screen.png.tmp"
    cp "$SCREENSHOT" "$target_tmp"
    chmod 600 "$target_tmp"
    mv -f "$target_tmp" "$EVIDENCE_DIR/launch-screen.png"
fi

# Save exact executable command history.
HISTORY_SH_TMP="$(mktemp "$HISTORY_DIR/.$SESSION.sh.XXXXXX")"
cp "$SCRIPT_SOURCE" "$HISTORY_SH_TMP"
chmod 600 "$HISTORY_SH_TMP"
mv -f "$HISTORY_SH_TMP" "$HISTORY_SH"

HISTORY_MD_TMP="$(mktemp "$HISTORY_DIR/.$SESSION.md.XXXXXX")"
{
    printf '# CtrlUi Device Workspace Smoke — %s\n\n' "$SESSION"
    printf -- '- Cloud baseline: th3h3m0i-del/ten-reepo main; local HEAD: `%s`.\n' "$LOCAL_HEAD"
    printf -- '- Scope: official Debug Build, ADB install -r, Activity launch, process, Logcat and entry screenshot.\n'
    printf -- '- Build: `%s`.\n' "$BUILD_STATUS"
    printf -- '- Install: `%s`.\n' "$INSTALL_STATUS"
    printf -- '- Launch: `%s`.\n' "$LAUNCH_STATUS"
    printf -- '- Process: `%s`.\n' "$PROCESS_STATUS"
    printf -- '- Crash markers: `%s`.\n' "$CRASH_STATUS"
    printf -- '- Screenshot: `%s`.\n' "$SCREENSHOT_STATUS"
    printf -- '- Device startup smoke: `%s`.\n' "$DEVICE_SMOKE"
    printf -- '- Workspace visual verification: `%s` — requires manual image selection and inspection.\n' "$WORKSPACE_VISUAL"
    printf -- '- Device serial: `%s`.\n' "${DEVICE_SERIAL:-NONE}"
    printf -- '- APK: `%s`.\n' "${APK_PATH:-NONE}"
    printf -- '- Evidence: `%s`.\n' "$EVIDENCE_DIR"
    printf -- '- No uninstall, clear-data, logcat clear, or Cloud write performed.\n'
    printf -- '- Status: EXECUTED; see runtime output for actual result.\n\n'
    printf '## Executable script — verbatim\n\n```bash\n'
    cat "$HISTORY_SH"
    printf '\n```\n'
} > "$HISTORY_MD_TMP"
chmod 600 "$HISTORY_MD_TMP"
mv -f "$HISTORY_MD_TMP" "$HISTORY_MD"

# ==================== REPORT ====================
printf '\n========== REPORT ==========\n'
printf 'SESSION=%s\n' "$SESSION"
printf 'DEVICE_SERIAL=%s\n' "${DEVICE_SERIAL:-NONE}"
printf 'BUILD=%s\n' "$BUILD_STATUS"
printf 'INSTALL=%s\n' "$INSTALL_STATUS"
printf 'LAUNCH=%s\n' "$LAUNCH_STATUS"
printf 'PROCESS=%s\n' "$PROCESS_STATUS"
printf 'CRASH_MARKERS=%s\n' "$CRASH_STATUS"
printf 'SCREENSHOT=%s\n' "$SCREENSHOT_STATUS"
printf 'DEVICE_STARTUP_SMOKE=%s\n' "$DEVICE_SMOKE"
printf 'WORKSPACE_VISUAL=%s\n' "$WORKSPACE_VISUAL"
printf 'APK_PATH=%s\n' "${APK_PATH:-NONE}"
printf 'EVIDENCE_DIR=%s\n' "$EVIDENCE_DIR"
printf 'HISTORY_SH=%s\n' "$HISTORY_SH"
printf 'HISTORY_MD=%s\n' "$HISTORY_MD"

printf '\n===== ADB DEVICES =====\n'
cat "$DEVICE_LOG"

printf '\n===== BUILD SUMMARY =====\n'
if [[ -f "$BUILD_LOG" ]]; then
    tail -n 70 "$BUILD_LOG"
fi

printf '\n===== INSTALL AND LAUNCH =====\n'
if [[ -f "$INSTALL_LOG" ]]; then
    cat "$INSTALL_LOG"
fi

printf '\n===== PROCESS =====\n'
if [[ -f "$PID_LOG" ]]; then
    cat "$PID_LOG"
fi

printf '\n===== CRASH MARKERS =====\n'
if [[ -f "$LOGCAT_SESSION" ]]; then
    grep -Ein 'FATAL EXCEPTION|Fatal signal|am_crash|Process: dev\.bosz\.ctrlui' "$LOGCAT_SESSION" || true
fi

printf '\n===== EVIDENCE HASHES =====\n'
find "$EVIDENCE_DIR" -maxdepth 1 -type f -exec sha256sum {} \;
sha256sum "$HISTORY_SH" "$HISTORY_MD"

printf '\n===== GIT STATUS =====\n'
git -C "$GIT_ROOT" status -s --untracked-files=all

printf '\n===== GIT DIFF HEAD STAT =====\n'
git -C "$GIT_ROOT" diff HEAD --stat

printf '\nREPORT | DEVICE_STARTUP_SMOKE=%s\n' "$DEVICE_SMOKE"
printf 'REPORT | WORKSPACE_VISUAL=%s\n' "$WORKSPACE_VISUAL"
printf 'REPORT | CLOUD_PUSH=NOT_PERFORMED\n'

exit 0
__ww_rc=$?
# Cleanup trace/trap
set +x 2>/dev/null || true
exec 10>&- 2>/dev/null || true
trap - DEBUG 2>/dev/null || true
exit "$__ww_rc"
