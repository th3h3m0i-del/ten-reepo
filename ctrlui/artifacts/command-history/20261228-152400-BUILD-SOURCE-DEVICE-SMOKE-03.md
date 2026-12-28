# CtrlUi Command History — BUILD-SOURCE-DEVICE-SMOKE-03

- Session: 20261228-152400-BUILD-SOURCE-DEVICE-SMOKE-03
- Objective: use official build orchestrator, install Debug APK and launch app.
- Cloud baseline: th3h3m0i-del/ten-reepo main@0db8a85144832e0f9874baa6686cd7be68ab1a2d
- Continues: 20261228-080350-BUILD-SOURCE-DEVICE-SURVEY-01
- Scope: ADB device check, official debug build, install -r, launch and log capture.
- Approval: installation and launch approved by Bosz.
- Data policy: no uninstall, no clear-data, no Android settings changes.
- Backup: none; no existing user data or source file overwritten.
- Temp/log: /data/data/com.termux/files/home/None/tmp/ctrlui/20261228-152400-BUILD-SOURCE-DEVICE-SMOKE-03
- Status: GENERATED

## Executable script — verbatim

```bash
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
SESSION="$(date +%Y%m%d-%H%M%S)-BUILD-SOURCE-DEVICE-SMOKE-03"
GIT_ROOT="$(realpath -e "$HOME/ten-reepo")"
SOURCE_ROOT="$(realpath -e "$GIT_ROOT/ctrlui")"
BUILD_SCRIPT="$SOURCE_ROOT/ctrlui-build.sh"
HISTORY_DIR="$SOURCE_ROOT/artifacts/command-history"
BACKUP_DIR="$HOME/None/backup/ctrlui/$SESSION"
RUN_DIR="$HOME/None/tmp/ctrlui/$SESSION"
SCRIPT_SOURCE="$(realpath -e "${BASH_SOURCE[0]}")"

PACKAGE="dev.bosz.ctrlui"
COMPONENT="dev.bosz.ctrlui/.app.MainActivity"

for tool in realpath git date mkdir chmod mktemp mv cp sha256sum adb awk sed grep tail stat; do
    command -v "$tool" >/dev/null 2>&1 || {
        printf 'SETUP_FAIL | MISSING_TOOL=%s\n' "$tool"
        exit 2
    }
done

[[ -f "$BUILD_SCRIPT" ]] || {
    printf 'SETUP_FAIL | BUILD_SCRIPT_MISSING\n'
    exit 2
}

mkdir -p "$BACKUP_DIR" "$RUN_DIR" "$HISTORY_DIR"
chmod 700 "$BACKUP_DIR" "$RUN_DIR"

LOCAL_HEAD="$(git -C "$GIT_ROOT" rev-parse HEAD)"
BUILD_LOG="$RUN_DIR/build-debug.log"
DEVICE_LOG="$RUN_DIR/adb-devices.log"
INSTALL_LOG="$RUN_DIR/install-launch.log"
LOGCAT_LOG="$RUN_DIR/logcat.log"

HISTORY_MD="$HISTORY_DIR/$SESSION.md"
HISTORY_SH="$HISTORY_DIR/$SESSION.sh"

printf 'SETUP | SESSION=%s\n' "$SESSION"
printf 'SETUP | GIT_ROOT=%s\n' "$GIT_ROOT"
printf 'SETUP | SOURCE_ROOT=%s\n' "$SOURCE_ROOT"
printf 'SETUP | LOCAL_HEAD=%s\n' "$LOCAL_HEAD"
printf 'SETUP | BUILD_SCRIPT=%s\n' "$BUILD_SCRIPT"
printf 'SETUP | RUN_DIR=%s\n' "$RUN_DIR"

# ==================== MUTATE ====================
HISTORY_SH_TMP="$(mktemp "$HISTORY_DIR/.$SESSION.sh.XXXXXX")"
cp -p "$SCRIPT_SOURCE" "$HISTORY_SH_TMP"
chmod 600 "$HISTORY_SH_TMP"
mv -f "$HISTORY_SH_TMP" "$HISTORY_SH"

HISTORY_MD_TMP="$(mktemp "$HISTORY_DIR/.$SESSION.md.XXXXXX")"
{
    printf '# CtrlUi Command History — BUILD-SOURCE-DEVICE-SMOKE-03\n\n'
    printf -- '- Session: %s\n' "$SESSION"
    printf -- '- Objective: use official build orchestrator, install Debug APK and launch app.\n'
    printf -- '- Cloud baseline: th3h3m0i-del/ten-reepo main@%s\n' "$LOCAL_HEAD"
    printf -- '- Continues: 20261228-080350-BUILD-SOURCE-DEVICE-SURVEY-01\n'
    printf -- '- Scope: ADB device check, official debug build, install -r, launch and log capture.\n'
    printf -- '- Approval: installation and launch approved by Bosz.\n'
    printf -- '- Data policy: no uninstall, no clear-data, no Android settings changes.\n'
    printf -- '- Backup: none; no existing user data or source file overwritten.\n'
    printf -- '- Temp/log: %s\n' "$RUN_DIR"
    printf -- '- Status: GENERATED\n\n'
    printf '## Executable script — verbatim\n\n```bash\n'
    cat "$HISTORY_SH"
    printf '\n```\n'
} > "$HISTORY_MD_TMP"
chmod 600 "$HISTORY_MD_TMP"
mv -f "$HISTORY_MD_TMP" "$HISTORY_MD"

BUILD_STATUS="NOT_RUN"
INSTALL_STATUS="NOT_ATTEMPTED"
LAUNCH_STATUS="NOT_ATTEMPTED"
SMOKE_STATUS="BLOCKED"
DEVICE_SERIAL=""

adb devices -l > "$DEVICE_LOG" 2>&1
DEVICE_COUNT="$(adb devices | awk 'NR>1 && $2=="device" {n++} END {print n+0}')"

if [[ "$DEVICE_COUNT" -ne 1 ]]; then
    printf 'DEVICE_CHECK=FAIL | EXPECTED=1 | FOUND=%s\n' "$DEVICE_COUNT"
    SMOKE_STATUS="FAIL"
else
    DEVICE_SERIAL="$(adb devices | awk 'NR>1 && $2=="device" {print $1; exit}')"
    printf 'DEVICE_SERIAL=%s\n' "$DEVICE_SERIAL"

    adb -s "$DEVICE_SERIAL" get-state

    set +e
    bash "$BUILD_SCRIPT" debug > "$BUILD_LOG" 2>&1
    BUILD_RC=$?
    set -e

    if [[ "$BUILD_RC" -ne 0 ]]; then
        BUILD_STATUS="FAIL"
        SMOKE_STATUS="FAIL"
    else
        BUILD_STATUS="PASS"
        APK_PATH="$(sed -n 's/^APK_PATH=//p' "$BUILD_LOG" | tail -n 1)"

        if [[ -z "$APK_PATH" || ! -s "$APK_PATH" ]]; then
            BUILD_STATUS="FAIL_APK_PATH_NOT_FOUND"
            SMOKE_STATUS="FAIL"
        else
            APK_PATH="$(realpath -e "$APK_PATH")"
            printf 'APK_PATH=%s\n' "$APK_PATH"
            printf 'APK_SIZE=%s\n' "$(stat -c '%s' "$APK_PATH")"
            sha256sum "$APK_PATH"

            set +e
            adb -s "$DEVICE_SERIAL" install -r "$APK_PATH" > "$INSTALL_LOG" 2>&1
            INSTALL_RC=$?
            set -e

            if [[ "$INSTALL_RC" -ne 0 ]]; then
                INSTALL_STATUS="FAIL"
                SMOKE_STATUS="FAIL"
            else
                INSTALL_STATUS="PASS"

                set +e
                adb -s "$DEVICE_SERIAL" shell am start -W -n "$COMPONENT" >> "$INSTALL_LOG" 2>&1
                LAUNCH_RC=$?
                set -e

                if [[ "$LAUNCH_RC" -ne 0 ]]; then
                    LAUNCH_STATUS="FAIL"
                    SMOKE_STATUS="FAIL"
                else
                    LAUNCH_STATUS="PASS"
                    adb -s "$DEVICE_SERIAL" shell pidof "$PACKAGE" >> "$INSTALL_LOG" 2>&1 || true
                    adb -s "$DEVICE_SERIAL" logcat -d -t 1000 > "$LOGCAT_LOG" 2>&1 || true
                    grep -E "$PACKAGE|AndroidRuntime|FATAL EXCEPTION|Fatal signal|am_crash" "$LOGCAT_LOG" | tail -n 100 || true
                    SMOKE_STATUS="PASS"
                fi
            fi
        fi
    fi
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

printf '\n===== LOGCAT =====\n'
if [[ -f "$LOGCAT_LOG" ]]; then
    grep -E "$PACKAGE|AndroidRuntime|FATAL EXCEPTION|Fatal signal|am_crash" "$LOGCAT_LOG" | tail -n 100 || true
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
printf 'REPORT | BUILD=%s\n' "$BUILD_STATUS"
printf 'REPORT | INSTALL=%s\n' "$INSTALL_STATUS"
printf 'REPORT | LAUNCH=%s\n' "$LAUNCH_STATUS"
printf 'REPORT | DEVICE_SMOKE=%s\n' "$SMOKE_STATUS"
printf 'REPORT | HISTORY=%s\n' "$HISTORY_MD"
# Cleanup trace/trap
set +x 2>/dev/null || true
exec 10>&- 2>/dev/null || true
trap - DEBUG 2>/dev/null || true

```
