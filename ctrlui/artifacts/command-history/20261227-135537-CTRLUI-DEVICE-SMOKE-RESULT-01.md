# CtrlUi Command History

- Session: 20261227-135537-CTRLUI-DEVICE-SMOKE-RESULT-01
- Scope: Ghi nhận kết quả startup smoke test đã có bằng chứng; cập nhật Progress và thu thập UI hierarchy để chuẩn bị kiểm thử điều hướng.
- Cloud baseline: th3h3m0i-del/ten-reepo — main — 199e56807d62976124a95bd40467ac4bd947b059
- Status: PASS
- Continues: 20261227-CTRLUI-DEVICE-SMOKE-01
- Runtime evidence: INSTALL Success; MainActivity cold start 550 ms; PID 25055 còn sống sau 12 giây; đúng foreground Activity; 0 crash markers; PASS_STARTUP_STABLE_12S.
- Source mutation: Chỉ cập nhật Progress và tạo history; không sửa Source ứng dụng.
- Backup: /data/data/com.termux/files/home/None/backup/ctrlui/20261227-135537-CTRLUI-DEVICE-SMOKE-RESULT-01/Progress.md.before
- Temp/log: /data/data/com.termux/files/home/None/tmp/ctrlui/20261227-135537-CTRLUI-DEVICE-SMOKE-RESULT-01
- UI hierarchy: Thu thập trong trạm Report; kết quả được ghi riêng.

## Nguyên văn script thực thi

#!/data/data/com.termux/files/usr/bin/bash
set -Eeuo pipefail

# ==================== SETUP ====================
SESSION="${SESSION:?SESSION is required}"
GIT_ROOT="$(realpath -e "$HOME/ten-reepo")"
SOURCE_ROOT="$(realpath -e "$GIT_ROOT/ctrlui")"
RUN_DIR="$HOME/None/tmp/ctrlui/$SESSION"
BACKUP_DIR="$HOME/None/backup/ctrlui/$SESSION"
HISTORY_DIR="$SOURCE_ROOT/artifacts/command-history"
PROGRESS="$SOURCE_ROOT/Progress.md"
HISTORY_MD="$HISTORY_DIR/$SESSION.md"
HISTORY_SH="$HISTORY_DIR/$SESSION.sh"
SERIAL="127.0.0.1:5555"
DEVICE_XML="/data/local/tmp/ctrlui-window-$SESSION.xml"

mkdir -p "$RUN_DIR" "$BACKUP_DIR" "$HISTORY_DIR"

printf 'SETUP | SESSION=%s\n' "$SESSION"
printf 'SETUP | GIT_ROOT=%s\n' "$GIT_ROOT"
printf 'SETUP | SOURCE_ROOT=%s\n' "$SOURCE_ROOT"
printf 'SETUP | DEVICE=%s\n' "$SERIAL"
printf 'SETUP | CLOUD_BASELINE=199e56807d62976124a95bd40467ac4bd947b059\n'

# ==================== MUTATE ====================
if [[ -e "$HISTORY_MD" || -e "$HISTORY_SH" ]]; then
  printf 'MUTATE | STOP_HISTORY_COLLISION\n'
  exit 3
fi

cp -p "$PROGRESS" "$BACKUP_DIR/Progress.md.before"

PROGRESS_TMP="$SOURCE_ROOT/.Progress.md.$SESSION.tmp"
HISTORY_MD_TMP="$HISTORY_DIR/.$SESSION.md.tmp"
HISTORY_SH_TMP="$HISTORY_DIR/.$SESSION.sh.tmp"

cat > "$PROGRESS_TMP" <<'PROGRESS'
# CtrlUi — Progress

## Hiện trạng

- Kiến trúc: Stable Core – Replaceable Providers/Adapters – Independent Orchestration.
- Build baseline: AGP 9.6.0-rc01, Gradle 9.9.4, Kotlin 2.5.0, JDK 21, KSP 2.3.16, Compose BOM 2026.12.00, Room3 3.0.3, API 37 + minor 1, minSdk 26, targetSdk 37, Build Tools 37.0.0.
- Source hiện triển khai trong Gradle module :app; package giữ ranh giới theo kiến trúc.
- App Shell / Navigation đã có Source.
- Debug, Unit Test, Release APK, Release AAB và Fresh R8: pipeline `all --fresh` đã PASS.
- Release APK hiện là unsigned; Release AAB đã xác minh chữ ký.
- Cài Debug APK và smoke test khởi động trên thiết bị: PASS.
- Chưa kiểm thử thao tác App Shell / Navigation.
- Chưa nghiệm thu Feature theo đủ năm tiêu chí tại Sổ neo.

## Đã hoàn tất

- Duyệt kiến trúc logic và cây trách nhiệm vật lý.
- Duyệt build baseline qua project thử nghiệm cô lập.
- Duyệt App Shell, Navigation State, Back Stack và nguyên tắc phục hồi Live.
- Tạo App Shell, Navigation, Design System và màn hình chọn loại Live.
- Tạo .gitignore.
- Build Debug: PASS.
- Unit Test :app:testDebugUnitTest: PASS.
- Release APK: build và kiểm tra cấu trúc PASS; chưa ký.
- Release AAB: build, cấu trúc và chữ ký PASS.
- Fresh R8: PASS.
- Cài Debug APK qua ADB: PASS.
- MainActivity cold start: PASS, 550 ms.
- Tiến trình ứng dụng còn sống sau 12 giây; Activity đúng foreground.
- Logcat không phát hiện crash marker trong cửa sổ kiểm tra.
- Startup smoke session: 20261227-CTRLUI-DEVICE-SMOKE-01.

## Đang làm

- Kiểm thử tương tác App Shell / Navigation trên thiết bị.
- Kiểm tra các tuyến điều hướng, Back Stack và trạng thái khi quay lại.

## Tiếp theo

1. Đọc UI hierarchy thực tế để xác định nội dung và vùng thao tác App Shell.
2. Kiểm thử các lối vào Xây dựng, Luồng, Mẫu, Mô phỏng, Cài đặt và Mở Live.
3. Kiểm thử chọn loại Live, Back và mở lại Feature; ghi nhận crash/runtime nếu có.
4. Đối chiếu kết quả với Source và tiêu chí chất lượng tại Sổ neo.
5. Chỉ nghiệm thu Feature khi đủ cả năm tiêu chí.

## File và backup

- Source: ctrlui/app/, các Gradle config tại ctrlui/, ctrlui/.gitignore.
- Hồ sơ: ctrlui/Progress.md, ctrlui/Sổ neo đặc tả.md.
- Build script: ctrlui/ctrlui-build.sh.
- History: ctrlui/artifacts/command-history/.
- Backup Progress trước cập nhật: ~/None/backup/ctrlui/20261227-CTRLUI-POSTBUILD-02/Progress.md.before.
- Build log: ~/None/tmp/ctrlui/20261227T125550Z-30361/logs/.
- History smoke test: ctrlui/artifacts/command-history/20261227-CTRLUI-DEVICE-SMOKE-01.md.
PROGRESS

printf '%s\n' \
  '# CtrlUi Command History' \
  '' \
  "- Session: $SESSION" \
  '- Scope: Ghi nhận kết quả startup smoke test đã có bằng chứng; cập nhật Progress và thu thập UI hierarchy để chuẩn bị kiểm thử điều hướng.' \
  '- Cloud baseline: th3h3m0i-del/ten-reepo — main — 199e56807d62976124a95bd40467ac4bd947b059' \
  '- Status: GENERATED' \
  '- Continues: 20261227-CTRLUI-DEVICE-SMOKE-01' \
  '- Runtime evidence: INSTALL Success; MainActivity cold start 550 ms; PID 25055 còn sống sau 12 giây; đúng foreground Activity; 0 crash markers; PASS_STARTUP_STABLE_12S.' \
  '- Source mutation: Chỉ cập nhật Progress và tạo history; không sửa Source ứng dụng.' \
  "- Backup: $BACKUP_DIR/Progress.md.before" \
  "- Temp/log: $RUN_DIR" \
  '- UI hierarchy: Thu thập trong trạm Report; kết quả được ghi riêng.' \
  '' \
  '## Nguyên văn script thực thi' \
  '' > "$HISTORY_MD_TMP"

cp -p "$0" "$HISTORY_SH_TMP"
chmod 600 "$HISTORY_SH_TMP"
cat "$HISTORY_SH_TMP" >> "$HISTORY_MD_TMP"

mv "$PROGRESS_TMP" "$PROGRESS"
mv "$HISTORY_SH_TMP" "$HISTORY_SH"
mv "$HISTORY_MD_TMP" "$HISTORY_MD"

STATUS_TMP="$HISTORY_DIR/.$SESSION.status.tmp"
sed 's/^- Status: GENERATED$/- Status: PASS/' "$HISTORY_MD" > "$STATUS_TMP"
mv "$STATUS_TMP" "$HISTORY_MD"

printf 'MUTATE | PROGRESS_UPDATED\n'
printf 'MUTATE | HISTORY_CREATED_AND_PASS\n'

# ==================== REPORT ====================
printf '\nREPORT | DEVICE_CONNECTION\n'
adb -s "$SERIAL" get-state

printf '\nREPORT | DISPLAY_METRICS\n'
adb -s "$SERIAL" shell wm size
adb -s "$SERIAL" shell wm density

printf '\nREPORT | UI_HIERARCHY_CAPTURE\n'
set +e
adb -s "$SERIAL" shell uiautomator dump "$DEVICE_XML" \
  > "$RUN_DIR/uiautomator-dump.log" 2>&1
DUMP_EXIT=$?
cat "$RUN_DIR/uiautomator-dump.log"

if [[ "$DUMP_EXIT" -eq 0 ]]; then
  adb -s "$SERIAL" pull "$DEVICE_XML" "$RUN_DIR/window.xml" \
    > "$RUN_DIR/uiautomator-pull.log" 2>&1
  PULL_EXIT=$?
else
  PULL_EXIT=NA
fi
set -e

printf 'UI_DUMP_EXIT=%s\n' "$DUMP_EXIT"
printf 'UI_PULL_EXIT=%s\n' "$PULL_EXIT"

if [[ -s "$RUN_DIR/window.xml" ]]; then
  printf '\nREPORT | UI_TEXT_AND_BOUNDS\n'
  grep -oE '<node[^>]*>' "$RUN_DIR/window.xml" \
    | sed -nE 's/.*text="([^"]*)".*bounds="([^"]*)".*/text="\1" bounds="\2"/p'
else
  printf 'UI_HIERARCHY=UNAVAILABLE\n'
fi

printf '\nREPORT | FILES_TOUCHED\n'
printf '%s\n' \
  "ctrlui/Progress.md" \
  "ctrlui/artifacts/command-history/$SESSION.md" \
  "ctrlui/artifacts/command-history/$SESSION.sh"

printf '\nREPORT | BACKUP\n'
printf '%s\n' "$BACKUP_DIR/Progress.md.before"

printf '\nREPORT | HASHES\n'
sha256sum \
  "$PROGRESS" \
  "$HISTORY_MD" \
  "$HISTORY_SH" \
  "$BACKUP_DIR/Progress.md.before"

printf '\nREPORT | GIT_STATUS\n'
git -C "$GIT_ROOT" status -s

printf '\nREPORT | GIT_DIFF_HEAD_STAT\n'
git -C "$GIT_ROOT" diff HEAD --stat

printf '\nREPORT | SESSION=%s\n' "$SESSION"
