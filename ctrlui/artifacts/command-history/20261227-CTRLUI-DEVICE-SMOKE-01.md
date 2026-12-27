# CtrlUi Command History

- Session: 20261227-CTRLUI-DEVICE-SMOKE-01
- Scope: Cài Debug APK qua ADB, mở MainActivity và kiểm tra crash/tiến trình.
- Cloud baseline: th3h3m0i-del/ten-reepo — main — 80ccd8eec0bc6a700ebd3955c46f603b8e351d0e
- Status: GENERATED
- Continues: 20261227-CTRLUI-POSTBUILD-02
- Device: Xiaomi 2506BPN68G, Android 17 / API 37
- ADB serial: 127.0.0.1:5555
- Backup: ~/None/backup/ctrlui/20261227-CTRLUI-DEVICE-SMOKE-01/
- Temp/log: ~/None/tmp/ctrlui/20261227-CTRLUI-DEVICE-SMOKE-01/
- Source mutation: Không sửa Source; cài APK lên thiết bị.
- Runtime result: Chờ output của Bosz.

## Nguyên văn script thực thi

#!/data/data/com.termux/files/usr/bin/bash
set -Eeuo pipefail

# ==================== SETUP ====================
SESSION="20261227-CTRLUI-DEVICE-SMOKE-01"
GIT_ROOT="$(realpath -e "$HOME/ten-reepo")"
SOURCE_ROOT="$(realpath -e "$GIT_ROOT/ctrlui")"
RUN_DIR="$HOME/None/tmp/ctrlui/$SESSION"
BACKUP_DIR="$HOME/None/backup/ctrlui/$SESSION"
HISTORY_DIR="$SOURCE_ROOT/artifacts/command-history"
HISTORY_MD="$HISTORY_DIR/$SESSION.md"
HISTORY_SH="$HISTORY_DIR/$SESSION.sh"
APK="$SOURCE_ROOT/app/build/outputs/apk/debug/app-debug.apk"
APP_ID="dev.bosz.ctrlui"
ACTIVITY="dev.bosz.ctrlui.app.MainActivity"
SERIAL="127.0.0.1:5555"

mkdir -p "$RUN_DIR" "$BACKUP_DIR" "$HISTORY_DIR"

printf 'SETUP | SESSION=%s\n' "$SESSION"
printf 'SETUP | GIT_ROOT=%s\n' "$GIT_ROOT"
printf 'SETUP | SOURCE_ROOT=%s\n' "$SOURCE_ROOT"
printf 'SETUP | DEVICE=%s\n' "$SERIAL"
printf 'SETUP | APK=%s\n' "$APK"

# ==================== MUTATE ====================
if [[ -e "$HISTORY_MD" || -e "$HISTORY_SH" ]]; then
  printf 'MUTATE | STOP_HISTORY_COLLISION\n'
  exit 3
fi

cp -p "$0" "$HISTORY_SH"
chmod 600 "$HISTORY_SH"

cat > "$HISTORY_MD" <<'HISTORY_META'
# CtrlUi Command History

- Session: 20261227-CTRLUI-DEVICE-SMOKE-01
- Scope: Cài Debug APK qua ADB, mở MainActivity và kiểm tra crash/tiến trình.
- Cloud baseline: th3h3m0i-del/ten-reepo — main — 80ccd8eec0bc6a700ebd3955c46f603b8e351d0e
- Status: GENERATED
- Continues: 20261227-CTRLUI-POSTBUILD-02
- Device: Xiaomi 2506BPN68G, Android 17 / API 37
- ADB serial: 127.0.0.1:5555
- Backup: ~/None/backup/ctrlui/20261227-CTRLUI-DEVICE-SMOKE-01/
- Temp/log: ~/None/tmp/ctrlui/20261227-CTRLUI-DEVICE-SMOKE-01/
- Source mutation: Không sửa Source; cài APK lên thiết bị.
- Runtime result: Chờ output của Bosz.

## Nguyên văn script thực thi

HISTORY_META
cat "$HISTORY_SH" >> "$HISTORY_MD"

printf 'MUTATE | HISTORY_CREATED\n'

# ==================== REPORT ====================
printf '\nREPORT | APK_IDENTITY\n'
if [[ ! -s "$APK" ]]; then
  printf 'APK_STATUS=NOT_FOUND\n'
  exit 4
fi
stat -c 'APK_SIZE=%s' "$APK"
sha256sum "$APK"

printf '\nREPORT | ADB_CONNECTION\n'
adb -s "$SERIAL" get-state

printf '\nREPORT | PRE_INSTALL_PACKAGE_STATE\n'
adb -s "$SERIAL" shell pm path "$APP_ID" \
  > "$RUN_DIR/package-before.txt" 2>&1 || true
cat "$RUN_DIR/package-before.txt"

printf '\nREPORT | INSTALL\n'
set +e
adb -s "$SERIAL" install -r "$APK" \
  > "$RUN_DIR/install.log" 2>&1
INSTALL_EXIT=$?
set -e
cat "$RUN_DIR/install.log"
printf 'INSTALL_EXIT=%s\n' "$INSTALL_EXIT"

LAUNCH_EXIT=NA
PROCESS_ID=""
CRASH_MATCHES=0

if [[ "$INSTALL_EXIT" -eq 0 ]]; then
  printf '\nREPORT | LOGCAT_CAPTURE_START\n'
  adb -s "$SERIAL" logcat -v threadtime -T 1 \
    > "$RUN_DIR/logcat-window.log" 2>&1 &
  LOGCAT_PID=$!

  sleep 1

  printf '\nREPORT | LAUNCH_ACTIVITY\n'
  set +e
  adb -s "$SERIAL" shell am start -W -n "$APP_ID/$ACTIVITY" \
    > "$RUN_DIR/launch.log" 2>&1
  LAUNCH_EXIT=$?
  set -e
  cat "$RUN_DIR/launch.log"
  printf 'LAUNCH_EXIT=%s\n' "$LAUNCH_EXIT"

  sleep 12

  kill "$LOGCAT_PID" 2>/dev/null || true
  wait "$LOGCAT_PID" 2>/dev/null || true

  printf '\nREPORT | PROCESS_STATE\n'
  PROCESS_ID="$(adb -s "$SERIAL" shell pidof "$APP_ID" 2>/dev/null | tr -d '\r' || true)"
  if [[ -n "$PROCESS_ID" ]]; then
    printf 'APP_PROCESS=ALIVE\n'
    printf 'PID=%s\n' "$PROCESS_ID"
  else
    printf 'APP_PROCESS=NOT_FOUND\n'
  fi

  printf '\nREPORT | FOREGROUND_ACTIVITY\n'
  adb -s "$SERIAL" shell dumpsys activity activities \
    | grep -E 'mResumedActivity|topResumedActivity' \
    | tail -n 5 || true

  printf '\nREPORT | CRASH_LOG_SCAN\n'
  if grep -nEi \
    'FATAL EXCEPTION|AndroidRuntime|Fatal signal|am_crash|Process: dev\.bosz\.ctrlui|has died' \
    "$RUN_DIR/logcat-window.log" > "$RUN_DIR/crash-matches.txt"; then
    CRASH_MATCHES="$(wc -l < "$RUN_DIR/crash-matches.txt" | tr -d ' ')"
    cat "$RUN_DIR/crash-matches.txt"
  else
    printf 'CRASH_MARKERS=NONE_FOUND\n'
  fi
  printf 'CRASH_MATCH_COUNT=%s\n' "$CRASH_MATCHES"

  printf '\nREPORT | SMOKE_RESULT\n'
  if [[ "$LAUNCH_EXIT" -eq 0 && -n "$PROCESS_ID" && "$CRASH_MATCHES" -eq 0 ]]; then
    printf 'SMOKE_RESULT=PASS_STARTUP_STABLE_12S\n'
  else
    printf 'SMOKE_RESULT=FAIL_OR_INCONCLUSIVE\n'
  fi
else
  printf '\nREPORT | LAUNCH_SKIPPED_INSTALL_FAILED\n'
  printf 'SMOKE_RESULT=NOT_RUN\n'
fi

printf '\nREPORT | LOG_FILES\n'
find "$RUN_DIR" -maxdepth 1 -type f -printf '%f %s bytes\n' | sort

printf '\nREPORT | HISTORY_AND_HASH\n'
sha256sum "$HISTORY_MD" "$HISTORY_SH"

printf '\nREPORT | GIT_STATUS\n'
git -C "$GIT_ROOT" status -s
printf '\nREPORT | GIT_DIFF_HEAD_STAT\n'
git -C "$GIT_ROOT" diff HEAD --stat

printf '\nREPORT | SESSION=%s\n' "$SESSION"
