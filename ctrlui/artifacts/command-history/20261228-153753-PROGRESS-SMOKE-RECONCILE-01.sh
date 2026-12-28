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
SESSION="$(date +%Y%m%d-%H%M%S)-PROGRESS-SMOKE-RECONCILE-01"
CLOUD_BASELINE="065581d97a46a4bd8315e26e331a20c69eb58e24"

GIT_ROOT="$(realpath -e "$HOME/ten-reepo")"
SOURCE_ROOT="$(realpath -e "$GIT_ROOT/ctrlui")"
PROGRESS="$SOURCE_ROOT/Progress.md"
HISTORY_DIR="$SOURCE_ROOT/artifacts/command-history"
BACKUP_DIR="$HOME/None/backup/ctrlui/$SESSION"
RUN_DIR="$HOME/None/tmp/ctrlui/$SESSION"
SCRIPT_SOURCE="$(realpath -e "${BASH_SOURCE[0]}")"
LOCAL_HEAD="$(git -C "$GIT_ROOT" rev-parse HEAD)"

for tool in realpath git date mkdir chmod mktemp mv cp sha256sum; do
    command -v "$tool" >/dev/null 2>&1 || {
        printf 'SETUP_FAIL | MISSING_TOOL=%s\n' "$tool"
        exit 2
    }
done

mkdir -p "$BACKUP_DIR" "$RUN_DIR" "$HISTORY_DIR"
chmod 700 "$BACKUP_DIR" "$RUN_DIR"

printf 'SETUP | SESSION=%s\n' "$SESSION"
printf 'SETUP | CLOUD_BASELINE=%s\n' "$CLOUD_BASELINE"
printf 'SETUP | LOCAL_HEAD=%s\n' "$LOCAL_HEAD"
printf 'SETUP | GIT_ROOT=%s\n' "$GIT_ROOT"
printf 'SETUP | SOURCE_ROOT=%s\n' "$SOURCE_ROOT"
printf 'SETUP | BACKUP_DIR=%s\n' "$BACKUP_DIR"
printf 'SETUP | RUN_DIR=%s\n' "$RUN_DIR"

# ==================== MUTATE ====================
cp -p "$PROGRESS" "$BACKUP_DIR/Progress.md.before"

HISTORY_SH_TMP="$(mktemp "$HISTORY_DIR/.$SESSION.sh.XXXXXX")"
cp -p "$SCRIPT_SOURCE" "$HISTORY_SH_TMP"
chmod 600 "$HISTORY_SH_TMP"
mv -f "$HISTORY_SH_TMP" "$HISTORY_DIR/$SESSION.sh"

PROGRESS_TMP="$(mktemp "$SOURCE_ROOT/.Progress.md.$SESSION.XXXXXX")"

cat > "$PROGRESS_TMP" <<'EOF'
# CtrlUi — Progress

## Hiện trạng

- Kiến trúc: Stable Core – Replaceable Providers/Adapters – Independent Orchestration.
- Phạm vi: local-first, offline, Android native.
- Gradle hiện chỉ có module `:app`; package boundary không đồng nghĩa Gradle module.
- Build baseline: AGP 9.6.0-rc01, Gradle 9.9.4, Kotlin 2.5.0, JDK 21, KSP 2.3.16, Compose BOM 2026.12.00, Room3 3.0.3, API 37 + minor 1, minSdk 26, targetSdk 37, Build Tools 37.0.0.
- Debug Build, Unit Test, Release APK, Release AAB và Fresh R8: pipeline `all --fresh` đã PASS theo hồ sơ trước.
- Release APK unsigned; Release AAB đã xác minh chữ ký theo hồ sơ trước.
- App Shell, Navigation và Build Source đã có source triển khai.
- Build Source: Debug Build, Unit Test, cài Debug APK, mở MainActivity và smoke test chọn ảnh → màn hình chuẩn bị → quay lại: PASS theo runtime evidence.
- Chưa có Feature nào được nghiệm thu đủ năm tiêu chí tại Sổ neo.

## Đã hoàn tất

- Duyệt kiến trúc logic và cây trách nhiệm vật lý.
- Duyệt build baseline qua project thử nghiệm cô lập.
- Duyệt App Shell, Navigation State, Back Stack và nguyên tắc phục hồi Live.
- Tạo App Shell, Navigation, Design System và màn hình chọn loại Live.
- Tạo `.gitignore`.
- Build Debug, Unit Test, Release APK, Release AAB và Fresh R8 đã có kết quả PASS trong hồ sơ trước.
- Startup smoke và kiểm thử thủ công App Shell / Navigation đã có kết quả PASS trong hồ sơ trước.
- Duyệt Build Source:
  - Build thường tách biệt Build Live.
  - Hai nguồn: ảnh chụp màn hình và Template local.
  - Hủy Photo Picker không tạo nguồn mới.
  - Ảnh lỗi không làm mất nguồn hợp lệ trước đó.
  - Kho mẫu rỗng chỉ được báo rỗng khi Repository thực sự trả danh sách rỗng.
  - Chỉ Continue khi có đầu vào hợp lệ; Continue không tự chạy phân tích.
- Triển khai Build Source:
  - UI State, Event và reducer độc lập để kiểm thử.
  - Android Photo Picker được cô lập trong Platform adapter.
  - Image validator kiểm tra MIME và khả năng mở/đọc nội dung.
  - Template Catalog application contract; mặc định `NotConfigured`.
  - Build Source session state giữ trong bộ nhớ khi process còn sống; không lưu URI vào database.
  - Continue mở bước chuẩn bị; chưa gọi provider phân tích.
  - Unit Test cho reducer: PASS trong session `20261228-025623-BUILD-SOURCE-VERIFY-01`.
- Build Source verification:
  - Debug Build: PASS.
  - Unit Test: PASS.
  - Cài Debug APK: PASS.
  - Mở MainActivity: PASS.
  - Smoke test thủ công: chọn ảnh, vào màn hình chuẩn bị và quay lại: PASS theo xác nhận của Bosz.

## Đang làm

- Build Source: smoke test cơ bản đã PASS.
- Chưa kiểm thử đầy đủ hủy Photo Picker, ảnh không đọc được và chuyển qua lại giữa nguồn ảnh và Template.
- Template Catalog chưa nối Repository local; canonical Template model và persistence chưa được tự suy diễn.
- Bước chuẩn bị hiện chỉ là UI/điều hướng; chưa có xử lý phân tích thực tế.
- Chưa nghiệm thu Feature theo đủ năm tiêu chí.

## Tiếp theo

1. Bổ sung smoke test Photo Picker: hủy chọn, ảnh không đọc được, chuyển qua lại giữa nguồn ảnh và Template.
2. Xác nhận URI chỉ dùng trong phiên process hiện tại; sau khi process kết thúc phải chọn lại nếu chưa có cơ chế lưu trữ được duyệt.
3. Thiết kế canonical Template model, Repository và persistence trước khi nối Template Catalog.
4. Thiết kế hợp đồng chuẩn bị/phân tích, trạng thái đầu vào/đầu ra và ranh giới lỗi, loading, hủy, retry trước khi tích hợp Dump, Vision hoặc Hybrid.
5. Nghiệm thu Build theo đủ năm tiêu chí trong Sổ neo; chỉ PASS khi cả năm cùng đạt.

## Hồ sơ liên quan

- Build Source implementation: `20261228-025323-BUILD-SOURCE-IMPL-02`.
- Build Source verification: `20261228-142200-BUILD-SOURCE-RECONCILE-01`.
- Device smoke: `20261228-152400-BUILD-SOURCE-DEVICE-SMOKE-03`.
- Smoke evidence reconciliation: `20261228-153153-BUILD-SOURCE-SMOKE-RECONCILE-01`.
- Progress restore: `20261228-153612-PROGRESS-RESTORE-01`.
- Phiên cập nhật hiện trạng và đối chiếu runtime: ghi trong command history tương ứng của session hiện tại.

## File và backup

- Source: `ctrlui/app/src/main/java/dev/bosz/ctrlui/core/application/build/`.
- Source: `ctrlui/app/src/main/java/dev/bosz/ctrlui/platform/android/media/`.
- Source: `ctrlui/app/src/main/java/dev/bosz/ctrlui/features/build/`.
- Source: `ctrlui/app/src/main/java/dev/bosz/ctrlui/app/`.
- Test: `ctrlui/app/src/test/java/dev/bosz/ctrlui/features/build/`.
- Hồ sơ: `ctrlui/Progress.md`.
- Command history: `ctrlui/artifacts/command-history/`.
- Backup Progress trước cập nhật: ghi trong history của session hiện tại.
EOF

chmod 600 "$PROGRESS_TMP"
mv -f "$PROGRESS_TMP" "$PROGRESS"

HISTORY_MD_TMP="$(mktemp "$HISTORY_DIR/.$SESSION.md.XXXXXX")"
{
    printf '# CtrlUi Command History — PROGRESS-SMOKE-RECONCILE\n\n'
    printf -- '- Session: %s\n' "$SESSION"
    printf -- '- Time: %s\n' "$(date '+%Y-%m-%d %H:%M:%S %z')"
    printf -- '- Objective: reconcile Progress with confirmed Build Source runtime evidence.\n'
    printf -- '- Cloud baseline: th3h3m0i-del/ten-reepo main@%s\n' "$CLOUD_BASELINE"
    printf -- '- Local HEAD: %s\n' "$LOCAL_HEAD"
    printf -- '- Continues: 20261228-153153-BUILD-SOURCE-SMOKE-RECONCILE-01 and 20261228-153612-PROGRESS-RESTORE-01\n'
    printf -- '- Scope: ctrlui/Progress.md and paired command-history files only.\n'
    printf -- '- Runtime evidence: Bosz supplied exit 0; Debug Build, install, launch and manual image-to-preparation-to-back smoke PASS.\n'
    printf -- '- Restore evidence: Progress SHA256 matched original backup after restoring from parent commit.\n'
    printf -- '- Source mutation: none.\n'
    printf -- '- Backup: %s/Progress.md.before\n' "$BACKUP_DIR"
    printf -- '- Temp/log: %s\n' "$RUN_DIR"
    printf -- '- Status: GENERATED\n\n'
    printf '## Reconciliation\n\n'
    printf '%s\n' '- Progress now records the basic device smoke as PASS.'
    printf '%s\n' '- Unverified Photo Picker edge cases remain pending.'
    printf '%s\n' '- Preparation is still UI/navigation only; no analysis provider is claimed.'
    printf '%s\n' '- Previous history records remain immutable.'
    printf '%s\n' '- This .sh stores the exact command executed.'
} > "$HISTORY_MD_TMP"
chmod 600 "$HISTORY_MD_TMP"
mv -f "$HISTORY_MD_TMP" "$HISTORY_DIR/$SESSION.md"

printf 'MUTATE | PROGRESS=%s\n' "$PROGRESS"
printf 'MUTATE | HISTORY_MD=%s\n' "$HISTORY_DIR/$SESSION.md"
printf 'MUTATE | HISTORY_SH=%s\n' "$HISTORY_DIR/$SESSION.sh"

# ==================== REPORT ====================
printf '\n===== PROGRESS PREVIEW =====\n'
sed -n '1,180p' "$PROGRESS"

printf '\n===== BACKUP AND HASHES =====\n'
printf 'BACKUP=%s\n' "$BACKUP_DIR/Progress.md.before"
sha256sum "$PROGRESS" "$BACKUP_DIR/Progress.md.before" \
    "$HISTORY_DIR/$SESSION.md" "$HISTORY_DIR/$SESSION.sh"

printf '\n===== GIT STATUS =====\n'
git -C "$GIT_ROOT" status -s --untracked-files=all

printf '\n===== GIT DIFF STAT =====\n'
git -C "$GIT_ROOT" diff HEAD --stat

printf '\nREPORT | SESSION=%s\n' "$SESSION"
printf 'REPORT | PROGRESS=UPDATED_LOCAL\n'
printf 'REPORT | HISTORY=CREATED_LOCAL\n'
printf 'REPORT | CLOUD_SYNC=NOT_PERFORMED\n'
# Cleanup trace/trap
set +x 2>/dev/null || true
exec 10>&- 2>/dev/null || true
trap - DEBUG 2>/dev/null || true
