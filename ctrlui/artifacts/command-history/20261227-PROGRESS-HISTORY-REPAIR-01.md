# 20261227-PROGRESS-HISTORY-REPAIR-01

- Status: GENERATED — chờ đối chiếu output runtime.
- Supersedes: 20261227-193001-PROGRESS-CLEAN-01.
- Reason: history cũ chỉ chứa stub, không lưu nguyên văn script thực thi.
- Repository: th3h3m0i-del/ten-reepo.
- Branch: main.
- Cloud baseline: 07b76a2e118d9a7fdb1e31bfa1fb4fcf72a49f7e.
- Scope: viết lại Progress.md; tạo bản đính chính history mới; chạy :app:testDebugUnitTest.
- Backup: /data/data/com.termux/files/home/None/backup/ctrlui/20261227-PROGRESS-HISTORY-REPAIR-01/Progress.md.before.
- Log: /data/data/com.termux/files/home/None/tmp/ctrlui/20261227-PROGRESS-HISTORY-REPAIR-01/unit-test.log.
- Source code: không sửa.
- Old history: giữ nguyên, không ghi đè hoặc xóa.

## Exact executable script

File .sh đi kèm chứa nguyên văn script thực thi của phiên này.

```bash
#!/data/data/com.termux/files/usr/bin/bash
set -Eeuo pipefail

# ==================== SETUP ====================
SESSION='20261227-PROGRESS-HISTORY-REPAIR-01'
GIT_ROOT="$(realpath -e "$HOME/ten-reepo")"
SOURCE_ROOT="$(realpath -e "$GIT_ROOT/ctrlui")"
PROGRESS="$SOURCE_ROOT/Progress.md"
HISTORY_DIR="$SOURCE_ROOT/artifacts/command-history"
BACKUP_DIR="$HOME/None/backup/ctrlui/$SESSION"
TMP_ROOT="$HOME/None/tmp/ctrlui/$SESSION"

for tool in realpath git gradle java python3 mkdir cp mv mktemp cat sha256sum find; do
  command -v "$tool" >/dev/null 2>&1 || {
    printf 'SETUP | MISSING_TOOL=%s\n' "$tool"
    exit 1
  }
done

[[ "$GIT_ROOT" == "$HOME/ten-reepo" ]]
[[ "$SOURCE_ROOT" == "$GIT_ROOT/ctrlui" ]]
[[ -f "$PROGRESS" ]]
[[ -f "$SOURCE_ROOT/app/src/test/java/dev/bosz/ctrlui/app/navigation/NavigationStateTest.kt" ]]

GRADLE_BIN="$(command -v gradle)"
BASELINE="$(git -C "$GIT_ROOT" rev-parse HEAD)"
BRANCH="$(git -C "$GIT_ROOT" branch --show-current)"

printf 'SETUP | SESSION=%s\n' "$SESSION"
printf 'SETUP | GIT_ROOT=%s\n' "$GIT_ROOT"
printf 'SETUP | SOURCE_ROOT=%s\n' "$SOURCE_ROOT"
printf 'SETUP | BRANCH=%s\n' "$BRANCH"
printf 'SETUP | BASELINE=%s\n' "$BASELINE"
printf 'SETUP | GRADLE=%s\n' "$GRADLE_BIN"
java -version 2>&1 | head -n 3
gradle --version | head -n 8

# ==================== MUTATE ====================
for path in \
  "$HOME/None/backup" \
  "$HOME/None/backup/ctrlui" \
  "$BACKUP_DIR" \
  "$HOME/None/tmp/ctrlui" \
  "$TMP_ROOT" \
  "$SOURCE_ROOT/artifacts" \
  "$HISTORY_DIR"; do
  [[ ! -L "$path" ]] || {
    printf 'MUTATE | REFUSE_SYMLINK=%s\n' "$path"
    exit 1
  }
  mkdir -p "$path"
done

cp -p "$PROGRESS" "$BACKUP_DIR/Progress.md.before"

HISTORY_SH="$HISTORY_DIR/$SESSION.sh"
HISTORY_MD="$HISTORY_DIR/$SESSION.md"

[[ ! -e "$HISTORY_SH" && ! -e "$HISTORY_MD" ]] || {
  printf 'MUTATE | HISTORY_COLLISION\n'
  exit 1
}

cp -p "$0" "$HISTORY_SH"
chmod 755 "$HISTORY_SH"

TEST_LOG="$TMP_ROOT/unit-test.log"

printf 'MUTATE | RUN_UNIT_TEST=:app:testDebugUnitTest\n'
set +e
"$GRADLE_BIN" \
  -p "$SOURCE_ROOT" \
  :app:testDebugUnitTest \
  --no-daemon \
  --console=plain \
  > "$TEST_LOG" 2>&1
TEST_RC=$?
set -e

printf 'MUTATE | UNIT_TEST_EXIT=%s\n' "$TEST_RC"

PROGRESS_TMP="$(mktemp "$SOURCE_ROOT/.Progress.md.atomic.XXXXXX")"

if [[ "$TEST_RC" -eq 0 ]]; then
  TEST_STATUS='PASS'
  NEXT_STEP='1. Kiểm tra và smoke test App Shell trên thiết bị.'
  NEXT_STEP_2='2. Xử lý lỗi runtime nếu phát hiện.'
  NEXT_STEP_3='3. Sau khi hoàn tất lát cắt Shell, thiết kế screen contract cho Build.'
else
  TEST_STATUS="EXIT=$TEST_RC"
  NEXT_STEP='1. Phân tích unit-test.log để xác định lỗi build, compile hay assertion.'
  NEXT_STEP_2='2. Sửa đúng nguyên nhân và chạy lại unit test.'
  NEXT_STEP_3='3. Sau khi unit test đạt, kiểm tra App Shell trên thiết bị.'
fi

cat > "$PROGRESS_TMP" <<EOF
# CtrlUi — Progress

## Hiện trạng

- Kiến trúc: Stable Core – Replaceable Providers/Adapters – Independent Orchestration.
- Build baseline: AGP 9.6.0-rc01, Gradle 9.9.4, Kotlin 2.5.0, JDK 21, KSP 2.3.16, Compose BOM 2026.12.00, Room3 3.0.3, API 37 + minor 1, minSdk 26, targetSdk 37, Build Tools 37.0.0.
- Source hiện triển khai trong Gradle module :app; package giữ ranh giới theo kiến trúc.
- App Shell / Navigation đã có Source; Debug build đã PASS.
- Unit test :app:testDebugUnitTest: $TEST_STATUS.
- Chưa xác nhận smoke test trên thiết bị. Chưa nghiệm thu Feature theo đủ năm tiêu chí tại Sổ neo.
- .gitignore đã tạo và đồng bộ; cache/build output được bỏ qua, không xóa dữ liệu.

## Đã hoàn tất

- Duyệt kiến trúc logic và cây trách nhiệm vật lý.
- Duyệt build baseline qua project thử nghiệm cô lập.
- Duyệt App Shell, Navigation State, Back Stack và nguyên tắc phục hồi Live.
- Tạo App Shell, Navigation, Design System và màn hình chọn loại Live.
- Tạo .gitignore.

## Đang làm

- Kiểm chứng lát cắt App Shell / Navigation.
- Unit test: $TEST_STATUS.

## Tiếp theo

$NEXT_STEP
$NEXT_STEP_2
$NEXT_STEP_3

## File và backup

- Source: ctrlui/app/, các Gradle config tại ctrlui/, ctrlui/.gitignore.
- Hồ sơ: ctrlui/Progress.md, ctrlui/Sổ neo đặc tả.md.
- Backup Progress trước lần cập nhật này: ~/None/backup/ctrlui/$SESSION/Progress.md.before.
- Log unit test: ~/None/tmp/ctrlui/$SESSION/unit-test.log.
EOF

mv -f "$PROGRESS_TMP" "$PROGRESS"

HISTORY_TMP="$(mktemp "$HISTORY_DIR/.$SESSION.md.atomic.XXXXXX")"
cat > "$HISTORY_TMP" <<EOF
# $SESSION

- Status: GENERATED — chờ đối chiếu output runtime.
- Supersedes: 20261227-193001-PROGRESS-CLEAN-01.
- Reason: history cũ chỉ chứa stub, không lưu nguyên văn script thực thi.
- Repository: th3h3m0i-del/ten-reepo.
- Branch: $BRANCH.
- Cloud baseline: $BASELINE.
- Scope: viết lại Progress.md; tạo bản đính chính history mới; chạy :app:testDebugUnitTest.
- Backup: $BACKUP_DIR/Progress.md.before.
- Log: $TEST_LOG.
- Source code: không sửa.
- Old history: giữ nguyên, không ghi đè hoặc xóa.

## Exact executable script

File .sh đi kèm chứa nguyên văn script thực thi của phiên này.

\`\`\`bash
EOF
cat "$HISTORY_SH" >> "$HISTORY_TMP"
printf '\n```\n' >> "$HISTORY_TMP"
mv -f "$HISTORY_TMP" "$HISTORY_MD"

printf 'MUTATE | PROGRESS_REWRITTEN_ATOMICALLY\n'
printf 'MUTATE | HISTORY_PAIR_CREATED\n'
printf 'MUTATE | OLD_HISTORY_PRESERVED\n'

# ==================== REPORT ====================
printf '\nREPORT | UNIT_TEST_EXIT=%s\n' "$TEST_RC"
printf 'REPORT | UNIT_TEST_LOG=%s\n' "$TEST_LOG"
printf '\nREPORT | PROGRESS_CONTENT\n'
cat "$PROGRESS"

printf '\nREPORT | HISTORY_PAIR\n'
ls -l "$HISTORY_MD" "$HISTORY_SH"

printf '\nREPORT | BACKUP\n'
ls -l "$BACKUP_DIR"

printf '\nREPORT | SHA256\n'
sha256sum "$PROGRESS" "$HISTORY_MD" "$HISTORY_SH"

printf '\nREPORT | TOUCHED_FILES\n'
printf '%s\n' \
  ctrlui/Progress.md \
  "ctrlui/artifacts/command-history/$SESSION.md" \
  "ctrlui/artifacts/command-history/$SESSION.sh"

printf '\nREPORT | GIT_STATUS\n'
git -C "$GIT_ROOT" status -s

printf '\nREPORT | GIT_DIFF_STAT\n'
git -C "$GIT_ROOT" diff HEAD --stat

printf '\nREPORT | SESSION=%s\n' "$SESSION"
printf 'REPORT | BACKUP=%s\n' "$BACKUP_DIR"
printf 'REPORT | TMP=%s\n' "$TMP_ROOT"

exit 0

```
