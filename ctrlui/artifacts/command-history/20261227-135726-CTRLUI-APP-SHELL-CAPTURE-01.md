# CtrlUi Command History

- Session: 20261227-135726-CTRLUI-APP-SHELL-CAPTURE-01
- Scope: Đưa App Shell lên foreground, thu thập UI hierarchy và screenshot để chuẩn bị kiểm thử Navigation.
- Cloud baseline: th3h3m0i-del/ten-reepo — main — 80520487299ef58a71b214b798f6b9d50fc1a54a
- Status: PASS
- Continues: 20261227-135537-CTRLUI-DEVICE-SMOKE-RESULT-01
- Source mutation: Không sửa Source hoặc Progress.
- Temp/log: /data/data/com.termux/files/home/None/tmp/ctrlui/20261227-135726-CTRLUI-APP-SHELL-CAPTURE-01
- Backup: Không có dữ liệu hiện hữu cần backup; chỉ tạo history mới.

## Nguyên văn script thực thi

#!/data/data/com.termux/files/usr/bin/bash
set -Eeuo pipefail

# ==================== SETUP ====================
SESSION="${SESSION:?SESSION is required}"
GIT_ROOT="$(realpath -e "$HOME/ten-reepo")"
SOURCE_ROOT="$(realpath -e "$GIT_ROOT/ctrlui")"
RUN_DIR="$HOME/None/tmp/ctrlui/$SESSION"
HISTORY_DIR="$SOURCE_ROOT/artifacts/command-history"
HISTORY_MD="$HISTORY_DIR/$SESSION.md"
HISTORY_SH="$HISTORY_DIR/$SESSION.sh"
SERIAL="127.0.0.1:5555"
PACKAGE="dev.bosz.ctrlui"
ACTIVITY="$PACKAGE/.app.MainActivity"
DEVICE_XML="/data/local/tmp/ctrlui-window-$SESSION.xml"
DEVICE_PNG="/data/local/tmp/ctrlui-screen-$SESSION.png"

printf 'SETUP | SESSION=%s\n' "$SESSION"
printf 'SETUP | GIT_ROOT=%s\n' "$GIT_ROOT"
printf 'SETUP | SOURCE_ROOT=%s\n' "$SOURCE_ROOT"
printf 'SETUP | DEVICE=%s\n' "$SERIAL"

# ==================== MUTATE ====================
if [[ -e "$HISTORY_MD" || -e "$HISTORY_SH" ]]; then
  printf 'MUTATE | STOP_HISTORY_COLLISION\n'
  exit 3
fi

HISTORY_MD_TMP="$HISTORY_DIR/.$SESSION.md.tmp"
HISTORY_SH_TMP="$HISTORY_DIR/.$SESSION.sh.tmp"

{
  printf '# CtrlUi Command History\n\n'
  printf '%s\n' "- Session: $SESSION"
  printf '%s\n' '- Scope: Đưa App Shell lên foreground, thu thập UI hierarchy và screenshot để chuẩn bị kiểm thử Navigation.'
  printf '%s\n' '- Cloud baseline: th3h3m0i-del/ten-reepo — main — 80520487299ef58a71b214b798f6b9d50fc1a54a'
  printf '%s\n' '- Status: GENERATED'
  printf '%s\n' '- Continues: 20261227-135537-CTRLUI-DEVICE-SMOKE-RESULT-01'
  printf '%s\n' '- Source mutation: Không sửa Source hoặc Progress.'
  printf '%s\n' "- Temp/log: $RUN_DIR"
  printf '%s\n' '- Backup: Không có dữ liệu hiện hữu cần backup; chỉ tạo history mới.'
  printf '\n## Nguyên văn script thực thi\n\n'
} > "$HISTORY_MD_TMP"

cp -p "$0" "$HISTORY_SH_TMP"
chmod 600 "$HISTORY_SH_TMP"
cat "$HISTORY_SH_TMP" >> "$HISTORY_MD_TMP"

mv "$HISTORY_SH_TMP" "$HISTORY_SH"
mv "$HISTORY_MD_TMP" "$HISTORY_MD"

printf 'MUTATE | HISTORY_CREATED_GENERATED\n'

# ==================== REPORT ====================
printf '\nREPORT | DEVICE_CONNECTION\n'
adb -s "$SERIAL" get-state

printf '\nREPORT | LAUNCH_APP\n'
adb -s "$SERIAL" shell am start -W -n "$ACTIVITY"

sleep 2

printf '\nREPORT | FOREGROUND_ACTIVITY\n'
adb -s "$SERIAL" shell dumpsys activity activities \
  | grep -E 'topResumedActivity|mResumedActivity' || true

printf '\nREPORT | UI_HIERARCHY_CAPTURE\n'
adb -s "$SERIAL" shell uiautomator dump "$DEVICE_XML" \
  > "$RUN_DIR/uiautomator-dump.log" 2>&1
cat "$RUN_DIR/uiautomator-dump.log"

adb -s "$SERIAL" pull "$DEVICE_XML" "$RUN_DIR/window.xml"

printf '\nREPORT | UI_NODE_ATTRIBUTES\n'
sed 's/></>\n</g' "$RUN_DIR/window.xml" \
  | grep '<node' \
  | head -n 120

printf '\nREPORT | SCREENSHOT_CAPTURE\n'
adb -s "$SERIAL" shell screencap -p "$DEVICE_PNG"
adb -s "$SERIAL" pull "$DEVICE_PNG" "$RUN_DIR/screen.png"

printf 'SCREENSHOT_LOCAL=%s\n' "$RUN_DIR/screen.png"

STATUS_TMP="$HISTORY_DIR/.$SESSION.status.tmp"
sed 's/^- Status: GENERATED$/- Status: PASS/' "$HISTORY_MD" > "$STATUS_TMP"
mv "$STATUS_TMP" "$HISTORY_MD"

printf '\nMUTATE | HISTORY_STATUS=PASS\n'

printf '\nREPORT | FILES_TOUCHED\n'
printf '%s\n' \
  "ctrlui/artifacts/command-history/$SESSION.md" \
  "ctrlui/artifacts/command-history/$SESSION.sh"

printf '\nREPORT | HASHES\n'
sha256sum "$HISTORY_MD" "$HISTORY_SH"

printf '\nREPORT | GIT_STATUS\n'
git -C "$GIT_ROOT" status -s

printf '\nREPORT | GIT_DIFF_HEAD_STAT\n'
git -C "$GIT_ROOT" diff HEAD --stat

printf '\nREPORT | SESSION=%s\n' "$SESSION"
