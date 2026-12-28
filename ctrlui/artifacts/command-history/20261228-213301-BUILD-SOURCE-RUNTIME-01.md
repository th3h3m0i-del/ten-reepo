# 20261228-213301-BUILD-SOURCE-RUNTIME-01

- Objective: Build, Unit Test, install and launch Build Source for runtime testing.
- Cloud baseline: bc4bea54be655c0c39ae283e98fc8e94ae2982e1
- Branch: main
- Device: 127.0.0.1:5555
- Source mutation: none
- Android data: no uninstall, no clear-data, no settings changes
- Backup: none; no existing source or user data overwritten
- Temp/log: /data/data/com.termux/files/home/None/tmp/ctrlui/20261228-213301-BUILD-SOURCE-RUNTIME-01
- Status: GENERATED

## Executable script

~~~bash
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
SESSION="$(date +%Y%m%d-%H%M%S)-BUILD-SOURCE-RUNTIME-01"
EXPECTED_HEAD="bc4bea54be655c0c39ae283e98fc8e94ae2982e1"

GIT_ROOT="$(realpath -e "$HOME/ten-reepo")"
SOURCE_ROOT="$(realpath -e "$GIT_ROOT/ctrlui")"
BUILD_SCRIPT="$SOURCE_ROOT/ctrlui-build.sh"
HISTORY_DIR="$SOURCE_ROOT/artifacts/command-history"
RUN_DIR="$HOME/None/tmp/ctrlui/$SESSION"
SELF="$(realpath -e "${BASH_SOURCE[0]}")"

PACKAGE="dev.bosz.ctrlui"
COMPONENT="dev.bosz.ctrlui/.app.MainActivity"

for TOOL in realpath git date mkdir chmod mktemp cp mv sha256sum adb bash; do
    command -v "$TOOL" >/dev/null 2>&1 || {
        printf 'SETUP_FAIL | MISSING_TOOL=%s\n' "$TOOL"
        exit 2
    }
done

[[ -f "$BUILD_SCRIPT" ]] || {
    printf 'SETUP_FAIL | BUILD_SCRIPT_MISSING\n'
    exit 2
}

[[ "$(git -C "$GIT_ROOT" branch --show-current)" == "main" ]] || {
    printf 'SETUP_FAIL | BRANCH_NOT_MAIN\n'
    exit 2
}

LOCAL_HEAD="$(git -C "$GIT_ROOT" rev-parse HEAD)"

[[ "$LOCAL_HEAD" == "$EXPECTED_HEAD" ]] || {
    printf 'SETUP_FAIL | CLOUD_BASELINE_MISMATCH\n'
    printf 'EXPECTED=%s\nACTUAL=%s\n' "$EXPECTED_HEAD" "$LOCAL_HEAD"
    exit 2
}

[[ -z "$(git -C "$GIT_ROOT" status --porcelain)" ]] || {
    printf 'SETUP_FAIL | WORKTREE_NOT_CLEAN\n'
    git -C "$GIT_ROOT" status -s
    exit 2
}

mkdir -p "$RUN_DIR" "$HISTORY_DIR"
chmod 700 "$RUN_DIR"

DEVICE_COUNT="$(adb devices | awk 'NR>1 && $2=="device" {n++} END {print n+0}')"

[[ "$DEVICE_COUNT" -eq 1 ]] || {
    printf 'SETUP_FAIL | EXPECTED_ONE_ADB_DEVICE | FOUND=%s\n' "$DEVICE_COUNT"
    adb devices -l
    exit 2
}

DEVICE="$(adb devices | awk 'NR>1 && $2=="device" {print $1; exit}')"
adb -s "$DEVICE" get-state

BUILD_LOG="$RUN_DIR/build-debug.log"
TEST_LOG="$RUN_DIR/unit-test.log"
INSTALL_LOG="$RUN_DIR/install-launch.log"
LOGCAT_LOG="$RUN_DIR/logcat.log"

HISTORY_MD="$HISTORY_DIR/$SESSION.md"
HISTORY_SH="$HISTORY_DIR/$SESSION.sh"

printf 'SETUP | SESSION=%s\n' "$SESSION"
printf 'SETUP | CLOUD_BASELINE=%s\n' "$EXPECTED_HEAD"
printf 'SETUP | GIT_ROOT=%s\n' "$GIT_ROOT"
printf 'SETUP | SOURCE_ROOT=%s\n' "$SOURCE_ROOT"
printf 'SETUP | DEVICE=%s\n' "$DEVICE"
printf 'SETUP | RUN_DIR=%s\n' "$RUN_DIR"

# ==================== MUTATE ====================
HISTORY_SH_TMP="$(mktemp "$HISTORY_DIR/.$SESSION.sh.XXXXXX")"
cp -p "$SELF" "$HISTORY_SH_TMP"
chmod 600 "$HISTORY_SH_TMP"
mv -f "$HISTORY_SH_TMP" "$HISTORY_SH"

HISTORY_MD_TMP="$(mktemp "$HISTORY_DIR/.$SESSION.md.XXXXXX")"

{
    printf '# %s\n\n' "$SESSION"
    printf -- '- Objective: Build, Unit Test, install and launch Build Source for runtime testing.\n'
    printf -- '- Cloud baseline: %s\n' "$EXPECTED_HEAD"
    printf -- '- Branch: main\n'
    printf -- '- Device: %s\n' "$DEVICE"
    printf -- '- Source mutation: none\n'
    printf -- '- Android data: no uninstall, no clear-data, no settings changes\n'
    printf -- '- Backup: none; no existing source or user data overwritten\n'
    printf -- '- Temp/log: %s\n' "$RUN_DIR"
    printf -- '- Status: GENERATED\n\n'
    printf '## Executable script\n\n~~~bash\n'
    cat "$HISTORY_SH"
    printf '\n~~~\n'
} > "$HISTORY_MD_TMP"

chmod 600 "$HISTORY_MD_TMP"
mv -f "$HISTORY_MD_TMP" "$HISTORY_MD"

BUILD_RC=125
TEST_RC=125
INSTALL_RC=125
LAUNCH_RC=125

set +e
bash "$BUILD_SCRIPT" debug >"$BUILD_LOG" 2>&1
BUILD_RC=$?

if [[ "$BUILD_RC" -eq 0 ]]; then
    bash "$BUILD_SCRIPT" test >"$TEST_LOG" 2>&1
    TEST_RC=$?
fi

APK="$SOURCE_ROOT/app/build/outputs/apk/debug/app-debug.apk"

if [[ "$BUILD_RC" -eq 0 && "$TEST_RC" -eq 0 && -s "$APK" ]]; then
    adb -s "$DEVICE" install -r "$APK" >"$INSTALL_LOG" 2>&1
    INSTALL_RC=$?
fi

if [[ "$INSTALL_RC" -eq 0 ]]; then
    adb -s "$DEVICE" shell am force-stop "$PACKAGE"
    adb -s "$DEVICE" shell am start -W -n "$COMPONENT" >>"$INSTALL_LOG" 2>&1
    LAUNCH_RC=$?
fi

if [[ "$LAUNCH_RC" -eq 0 ]]; then
    adb -s "$DEVICE" shell pidof "$PACKAGE" >>"$INSTALL_LOG" 2>&1
    adb -s "$DEVICE" logcat -d -t 1200 >"$LOGCAT_LOG" 2>&1
fi
set -e

# ==================== REPORT ====================
printf '\n========== REPORT ==========\n'
printf 'SESSION=%s\n' "$SESSION"
printf 'CLOUD_BASELINE=%s\n' "$EXPECTED_HEAD"
printf 'DEVICE=%s\n' "$DEVICE"
printf 'BUILD_DEBUG_EXIT=%s\n' "$BUILD_RC"
printf 'UNIT_TEST_EXIT=%s\n' "$TEST_RC"
printf 'ADB_INSTALL_EXIT=%s\n' "$INSTALL_RC"
printf 'APP_LAUNCH_EXIT=%s\n' "$LAUNCH_RC"

printf '\n===== BUILD SUMMARY =====\n'
if [[ -f "$BUILD_LOG" ]]; then
    grep -E 'STAGE_|CTRLUI_BUILD_PIPELINE=|APK_PATH=|APK_SIZE=' "$BUILD_LOG" | tail -n 40 || true
fi

printf '\n===== UNIT TEST SUMMARY =====\n'
if [[ -f "$TEST_LOG" ]]; then
    grep -E 'BUILD SUCCESSFUL|BUILD FAILED|tests completed|FAILED|PASSED' "$TEST_LOG" | tail -n 40 || true
fi

printf '\n===== INSTALL AND LAUNCH =====\n'
if [[ -f "$INSTALL_LOG" ]]; then
    cat "$INSTALL_LOG"
fi

printf '\n===== APP LOGCAT =====\n'
if [[ -f "$LOGCAT_LOG" ]]; then
    grep -E "$PACKAGE|AndroidRuntime|FATAL EXCEPTION|Fatal signal|am_crash" "$LOGCAT_LOG" | tail -n 80 || true
fi

printf '\n===== HISTORY =====\n'
printf 'HISTORY_MD=%s\n' "$HISTORY_MD"
printf 'HISTORY_SH=%s\n' "$HISTORY_SH"

printf '\n===== HASHES =====\n'
sha256sum "$HISTORY_MD" "$HISTORY_SH"
if [[ -s "$APK" ]]; then
    sha256sum "$APK"
fi

printf '\n===== GIT STATUS =====\n'
git -C "$GIT_ROOT" status -s

printf '\n===== GIT DIFF STAT =====\n'
git -C "$GIT_ROOT" diff HEAD --stat

if [[ "$BUILD_RC" -eq 0 && "$TEST_RC" -eq 0 &&
      "$INSTALL_RC" -eq 0 && "$LAUNCH_RC" -eq 0 ]]; then
    printf '\nREPORT_RESULT=PASS_BUILD_TEST_INSTALL_LAUNCH\n'
else
    printf '\nREPORT_RESULT=FAIL_OR_SKIPPED_STAGE\n'
fi
# Cleanup trace/trap
set +x 2>/dev/null || true
exec 10>&- 2>/dev/null || true
trap - DEBUG 2>/dev/null || true

~~~
