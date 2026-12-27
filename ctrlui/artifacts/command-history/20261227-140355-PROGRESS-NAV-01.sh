#!/data/data/com.termux/files/usr/bin/bash
set -Eeuo pipefail

# ==================== SETUP ====================
SESSION="$(date -u +%Y%m%d-%H%M%S)-PROGRESS-NAV-01"
GIT_ROOT="$(realpath -e "$HOME/ten-reepo")"
SOURCE_ROOT="$(realpath -e "$GIT_ROOT/ctrlui")"
PROGRESS="$SOURCE_ROOT/Progress.md"
HISTORY_DIR="$SOURCE_ROOT/artifacts/command-history"
RUN_DIR="$HOME/None/tmp/ctrlui/$SESSION"
BACKUP_DIR="$HOME/None/backup/ctrlui/$SESSION"
HISTORY_MD="$HISTORY_DIR/$SESSION.md"
HISTORY_SH="$HISTORY_DIR/$SESSION.sh"

mkdir -p "$RUN_DIR" "$BACKUP_DIR"
printf 'SETUP | SESSION=%s\n' "$SESSION"
printf 'SETUP | GIT_ROOT=%s\n' "$GIT_ROOT"
printf 'SETUP | SOURCE_ROOT=%s\n' "$SOURCE_ROOT"
printf 'SETUP | CLOUD_BASELINE=main@16674de7c2dc172a4a892e426e052ff7494f467e\n'

# ==================== MUTATE ====================
if [[ -e "$HISTORY_MD" || -e "$HISTORY_SH" ]]; then
  printf 'MUTATE | STOP_HISTORY_COLLISION\n'
  exit 3
fi

cp -p "$PROGRESS" "$BACKUP_DIR/Progress.md.before"

PROGRESS_TMP="$SOURCE_ROOT/.Progress.md.$SESSION.tmp"
cat > "$PROGRESS_TMP" <<'PROGRESS_EOF'
# CtrlUi — Progress

## Hiện trạng

- Kiến trúc: Stable Core – Replaceable Providers/Adapters – Independent Orchestration.
- Build baseline: AGP 9.6.0-rc01, Gradle 9.9.4, Kotlin 2.5.0, JDK 21, KSP 2.3.16, Compose BOM 2026.12.00, Room3 3.0.3, API 37 + minor 1, minSdk 26, targetSdk 37, Build Tools 37.0.0.
- Source hiện triển khai trong Gradle module :app; package giữ ranh giới theo kiến trúc.
- App Shell / Navigation đã có Source.
- Debug, Unit Test, Release APK, Release AAB và Fresh R8: pipeline `all --fresh` đã PASS.
- Release APK hiện là unsigned; Release AAB đã xác minh chữ ký.
- Cài Debug APK, startup smoke và kiểm thử tương tác App Shell / Navigation: PASS theo kết quả thực tế đã ghi nhận.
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
- Thu thập App Shell UI hierarchy và screenshot: PASS.
- Kiểm thử thủ công thao tác mở Feature và Back trên thiết bị: Bosz xác nhận đạt.

## Đang làm

- Chưa có Feature nghiệp vụ nào được nghiệm thu đủ năm tiêu chí.

## Tiếp theo

1. Thiết kế lát cắt Feature Build theo thứ tự UI đã duyệt.
2. Xác định UI State, hành vi, dữ liệu và ranh giới Source của Build.
3. Duyệt thiết kế và hợp đồng trước khi triển khai.
4. Kiểm thử Feature theo đủ năm tiêu chí tại Sổ neo; chỉ PASS khi cả năm đều đạt.

## File và backup

- Source: ctrlui/app/, các Gradle config tại ctrlui/, ctrlui/.gitignore.
- Hồ sơ: ctrlui/Progress.md, ctrlui/Sổ neo đặc tả.md.
- Build script: ctrlui/ctrlui-build.sh.
- History: ctrlui/artifacts/command-history/.
- Backup Progress trước cập nhật: ~/None/backup/ctrlui/20261227-CTRLUI-POSTBUILD-02/Progress.md.before.
- Build log: ~/None/tmp/ctrlui/20261227T125550Z-30361/logs/.
- History smoke test: ctrlui/artifacts/command-history/20261227-CTRLUI-DEVICE-SMOKE-01.md.
- History App Shell capture: ctrlui/artifacts/command-history/20261227-135726-CTRLUI-APP-SHELL-CAPTURE-01.md.
PROGRESS_EOF

mv "$PROGRESS_TMP" "$PROGRESS"

HISTORY_MD_TMP="$HISTORY_DIR/.$SESSION.md.tmp"
HISTORY_SH_TMP="$HISTORY_DIR/.$SESSION.sh.tmp"

{
  printf '# CtrlUi Command History\n\n'
  printf '%s\n' "- Session: $SESSION"
  printf '%s\n' '- Objective: Cập nhật Progress theo xác nhận kiểm thử thủ công App Shell / Navigation của Bosz.'
  printf '%s\n' '- Approved scope: Chỉ thay ctrlui/Progress.md và tạo cặp history CTRL-11.'
  printf '%s\n' '- Cloud baseline: th3h3m0i-del/ten-reepo — main — 16674de7c2dc172a4a892e426e052ff7494f467e'
  printf '%s\n' '- Status: GENERATED'
  printf '%s\n' '- Runtime evidence: Bosz xác nhận thao tác mở Feature và Back đạt; không phải automated test.'
  printf '%s\n' '- Source changes: Không.'
  printf '%s\n' "- Backup: $BACKUP_DIR/Progress.md.before"
  printf '%s\n' "- Temporary: $RUN_DIR"
  printf '\n## Nguyên văn script thực thi\n\n'
} > "$HISTORY_MD_TMP"

cp -p "$0" "$HISTORY_SH_TMP"
chmod 600 "$HISTORY_SH_TMP"
cat "$HISTORY_SH_TMP" >> "$HISTORY_MD_TMP"

mv "$HISTORY_SH_TMP" "$HISTORY_SH"
mv "$HISTORY_MD_TMP" "$HISTORY_MD"

STATUS_TMP="$HISTORY_DIR/.$SESSION.status.tmp"
sed 's/^- Status: GENERATED$/- Status: PASS/' "$HISTORY_MD" > "$STATUS_TMP"
mv "$STATUS_TMP" "$HISTORY_MD"

printf 'MUTATE | PROGRESS_UPDATED\n'
printf 'MUTATE | HISTORY_CREATED_PASS\n'

# ==================== REPORT ====================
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
  "$BACKUP_DIR/Progress.md.before" \
  "$HISTORY_MD" \
  "$HISTORY_SH"

printf '\nREPORT | GIT_STATUS\n'
git -C "$GIT_ROOT" status -s

printf '\nREPORT | GIT_DIFF_HEAD_STAT\n'
git -C "$GIT_ROOT" diff HEAD --stat

printf '\nREPORT | SESSION=%s\n' "$SESSION"
