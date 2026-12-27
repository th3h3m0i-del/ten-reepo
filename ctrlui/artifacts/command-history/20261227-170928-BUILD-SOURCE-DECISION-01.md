# CtrlUi Command History

- Session: 20261227-170928-BUILD-SOURCE-DECISION-01
- Timestamp UTC: 2026-12-27T17:09:28Z
- Objective: Ghi nhận các quyết định Build source-selection đã được Bosz duyệt vào Progress.
- Approved scope: Chỉ cập nhật ctrlui/Progress.md và tạo cặp history CTRL-11.
- Cloud baseline: th3h3m0i-del/ten-reepo — main — 11ac67a0648f132f20dd06486876a4f3b50daf0b
- Files expected: ctrlui/Progress.md; ctrlui/artifacts/command-history/<session>.md; ctrlui/artifacts/command-history/<session>.sh
- Backup: /data/data/com.termux/files/home/None/backup/ctrlui/20261227-170928-BUILD-SOURCE-DECISION-01/Progress.md.before
- Temporary: /data/data/com.termux/files/home/None/tmp/ctrlui/20261227-170928-BUILD-SOURCE-DECISION-01
- Source changes: None.
- Anchor changes: None.
- Status: GENERATED
- Runtime evidence: Pending user execution output.

## Nguyên văn script thực thi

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

# ==================== SETUP ====================
SESSION="$(date -u +%Y%m%d-%H%M%S)-BUILD-SOURCE-DECISION-01"
GIT_ROOT="$(realpath -e "$HOME/ten-reepo")"
SOURCE_ROOT="$(realpath -e "$GIT_ROOT/ctrlui")"
PROGRESS="$SOURCE_ROOT/Progress.md"
HISTORY_DIR="$SOURCE_ROOT/artifacts/command-history"
RUN_DIR="$HOME/None/tmp/ctrlui/$SESSION"
BACKUP_DIR="$HOME/None/backup/ctrlui/$SESSION"
HISTORY_MD="$HISTORY_DIR/$SESSION.md"
HISTORY_SH="$HISTORY_DIR/$SESSION.sh"

mkdir -p "$RUN_DIR" "$BACKUP_DIR" "$HISTORY_DIR"

printf 'SETUP | SESSION=%s\n' "$SESSION"
printf 'SETUP | GIT_ROOT=%s\n' "$GIT_ROOT"
printf 'SETUP | SOURCE_ROOT=%s\n' "$SOURCE_ROOT"
printf 'SETUP | CLOUD_BASELINE=main@11ac67a0648f132f20dd06486876a4f3b50daf0b\n'
printf 'SETUP | SCOPE=PROGRESS_AND_COMMAND_HISTORY_ONLY\n'

# ==================== MUTATE ====================
if [[ -e "$HISTORY_MD" || -e "$HISTORY_SH" ]]; then
  printf 'MUTATE | STOP_HISTORY_COLLISION\n'
  exit 3
fi

cp -p "$PROGRESS" "$BACKUP_DIR/Progress.md.before"

PROGRESS_TMP="$SOURCE_ROOT/.Progress.md.$SESSION.tmp"
HISTORY_MD_TMP="$HISTORY_DIR/.$SESSION.md.tmp"
HISTORY_SH_TMP="$HISTORY_DIR/.$SESSION.sh.tmp"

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
- Duyệt thiết kế màn hình chọn nguồn Build thường:
  - Màn hình đầu vào: `BuildSourceScreen`.
  - Hai nguồn: Ảnh chụp màn hình và Mẫu có sẵn.
  - Build thường tách biệt với luồng Build Live.
  - Chọn ảnh: mở trình chọn ảnh hệ thống; nhận ảnh thì hiển thị trạng thái đã chọn.
  - Hủy chọn ảnh: quay lại màn hình, không phát sinh dữ liệu.
  - Không đọc được ảnh: báo lỗi cụ thể và cho phép chọn lại.
  - Chọn mẫu: mở danh sách mẫu local; danh sách rỗng phải hiển thị trạng thái trống, không tạo dữ liệu giả.
  - Chỉ chuyển sang bước chuẩn bị phân tích khi có đầu vào hợp lệ; không tự khởi chạy phân tích khi chưa có đầu vào.
  - Giữ trạng thái local/offline; chưa có dữ liệu gần đây thì không hiển thị mục giả.
  - Chưa quyết định cách lưu ảnh, vòng đời URI, hợp đồng Template và Source placement.

## Đang làm

- Khóa UI State, event và luồng chuyển trạng thái cho màn hình đầu vào Build.
- Chưa có Feature nghiệp vụ nào được nghiệm thu đủ năm tiêu chí.

## Tiếp theo

1. Thiết kế UI State, event và trạng thái tải/chọn/hủy/lỗi/rỗng của Build.
2. Thiết kế hợp đồng nhận ảnh, vòng đời URI, truy xuất Template và chuẩn bị phân tích.
3. Đối chiếu canonical models và dependency boundaries; xác định vị trí Source mà không tự suy diễn Gradle module.
4. Duyệt hợp đồng và phạm vi Source trước khi triển khai.
5. Kiểm thử Feature theo đủ năm tiêu chí tại Sổ neo; chỉ PASS khi cả năm đều đạt.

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

{
  printf '# CtrlUi Command History\n\n'
  printf '%s\n' "- Session: $SESSION"
  printf '%s\n' "- Timestamp UTC: $(date -u +%Y-%m-%dT%H:%M:%SZ)"
  printf '%s\n' '- Objective: Ghi nhận các quyết định Build source-selection đã được Bosz duyệt vào Progress.'
  printf '%s\n' '- Approved scope: Chỉ cập nhật ctrlui/Progress.md và tạo cặp history CTRL-11.'
  printf '%s\n' '- Cloud baseline: th3h3m0i-del/ten-reepo — main — 11ac67a0648f132f20dd06486876a4f3b50daf0b'
  printf '%s\n' '- Files expected: ctrlui/Progress.md; ctrlui/artifacts/command-history/<session>.md; ctrlui/artifacts/command-history/<session>.sh'
  printf '%s\n' "- Backup: $BACKUP_DIR/Progress.md.before"
  printf '%s\n' "- Temporary: $RUN_DIR"
  printf '%s\n' '- Source changes: None.'
  printf '%s\n' '- Anchor changes: None.'
  printf '%s\n' '- Status: GENERATED'
  printf '%s\n' '- Runtime evidence: Pending user execution output.'
  printf '\n## Nguyên văn script thực thi\n\n'
} > "$HISTORY_MD_TMP"

cp -p "$0" "$HISTORY_SH_TMP"
chmod 600 "$HISTORY_SH_TMP"
cat "$HISTORY_SH_TMP" >> "$HISTORY_MD_TMP"

mv "$HISTORY_SH_TMP" "$HISTORY_SH"
mv "$HISTORY_MD_TMP" "$HISTORY_MD"

printf 'MUTATE | PROGRESS_UPDATED\n'
printf 'MUTATE | HISTORY_CREATED_GENERATED\n'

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
# Cleanup trace/trap
set +x 2>/dev/null || true
exec 10>&- 2>/dev/null || true
trap - DEBUG 2>/dev/null || true
