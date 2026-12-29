# CtrlUi Command History — BUILD-INSTALL-RULES-01

- Session: 20261229-094751-BUILD-INSTALL-RULES-01
- Objective: anchor official Build and ADB installation rules in Progress.md.
- Cloud baseline: th3h3m0i-del/ten-reepo main@fc04ce822cf70f282180b7793de06c2de16e832f
- Progress SHA before: 16861b1c17574aacc4b4829516fa6f43bc0bf441e240c9858db84fc5928850d6
- Scope: Progress.md and command-history only.
- Build contract: ctrlui-build.sh owns Build and artifact verification; it does not install APK.
- Install contract: separate ADB install/launch/logcat workflow.
- Backup: /data/data/com.termux/files/home/None/backup/ctrlui/20261229-094751-BUILD-INSTALL-RULES-01/Progress.md.before
- Temp/log: /data/data/com.termux/files/home/None/tmp/ctrlui/20261229-094751-BUILD-INSTALL-RULES-01
- Cloud write/push: none.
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
SESSION="$(date +%Y%m%d-%H%M%S)-BUILD-INSTALL-RULES-01"
GIT_ROOT="$(realpath -e "$HOME/ten-reepo")"
SOURCE_ROOT="$(realpath -e "$GIT_ROOT/ctrlui")"
PROGRESS="$SOURCE_ROOT/Progress.md"
BUILD_SCRIPT="$SOURCE_ROOT/ctrlui-build.sh"

HISTORY_DIR="$SOURCE_ROOT/artifacts/command-history"
BACKUP_DIR="$HOME/None/backup/ctrlui/$SESSION"
RUN_DIR="$HOME/None/tmp/ctrlui/$SESSION"

SCRIPT_SOURCE="$(realpath -e "${BASH_SOURCE[0]}")"
LOCAL_HEAD="$(git -C "$GIT_ROOT" rev-parse HEAD)"
PROGRESS_SHA_BEFORE="$(sha256sum "$PROGRESS" | awk '{print $1}')"

for tool in realpath git date mkdir chmod mktemp mv cp sha256sum awk cat; do
    command -v "$tool" >/dev/null 2>&1 || {
        printf '[STOP] MISSING_TOOL=%s\n' "$tool"
        exit 2
    }
done

[[ -f "$PROGRESS" ]] || { printf '[STOP] PROGRESS_MISSING\n'; exit 2; }
[[ -f "$BUILD_SCRIPT" ]] || { printf '[STOP] BUILD_SCRIPT_MISSING\n'; exit 2; }
[[ -f "$SCRIPT_SOURCE" ]] || { printf '[STOP] SCRIPT_SOURCE_MISSING\n'; exit 2; }

mkdir -p "$HISTORY_DIR" "$BACKUP_DIR" "$RUN_DIR"
chmod 700 "$BACKUP_DIR" "$RUN_DIR"

HISTORY_SH="$HISTORY_DIR/$SESSION.sh"
HISTORY_MD="$HISTORY_DIR/$SESSION.md"
PROGRESS_BACKUP="$BACKUP_DIR/Progress.md.before"
RULES_TMP="$RUN_DIR/build-install-rules.md"
PROGRESS_TMP="$(mktemp "$SOURCE_ROOT/.Progress.md.XXXXXX")"
HISTORY_SH_TMP="$(mktemp "$HISTORY_DIR/.$SESSION.sh.XXXXXX")"
HISTORY_MD_TMP="$(mktemp "$HISTORY_DIR/.$SESSION.md.XXXXXX")"

printf '\n========== SETUP ==========\n'
printf 'SESSION=%s\n' "$SESSION"
printf 'GIT_ROOT=%s\n' "$GIT_ROOT"
printf 'SOURCE_ROOT=%s\n' "$SOURCE_ROOT"
printf 'LOCAL_HEAD=%s\n' "$LOCAL_HEAD"
printf 'PROGRESS_SHA_BEFORE=%s\n' "$PROGRESS_SHA_BEFORE"
printf 'BUILD_SCRIPT=%s\n' "$BUILD_SCRIPT"
printf 'BACKUP_DIR=%s\n' "$BACKUP_DIR"
printf 'RUN_DIR=%s\n' "$RUN_DIR"

# ==================== MUTATE ====================
cat > "$RULES_TMP" <<'RULES'
## Quy tắc Build và cài APK — bắt buộc

### Build qua Build Orchestrator

- `ctrlui/ctrlui-build.sh` là cổng Build chính thức và duy nhất của CtrlUi.
- Trước khi Build, xác định Source root và gọi script tại Source root; không nhầm Git root với Source root.
- Dùng `bash "$SOURCE_ROOT/ctrlui-build.sh" debug` để tạo Debug APK; dùng các mode `test`, `release`, `bundle`, `r8`, `all` hoặc `--check` đúng mục đích.
- Không gọi Gradle/Gradle Wrapper trực tiếp, không tự viết lại chuỗi Gradle task và không tự tạo cơ chế Build thay thế khi Orchestrator đã hỗ trợ.
- Orchestrator chịu trách nhiệm kiểm tra toolchain, chạy Gradle stage, lưu log từng stage kể cả khi thất bại, hậu kiểm APK/AAB và xuất `APK_PATH=` cùng kết quả.
- Khi cần cài APK vừa Build, lấy đường dẫn `APK_PATH=` từ output của chính lần chạy Orchestrator đó; không mặc định dùng APK cũ trong `app/build/outputs`.
- Build thất bại: dừng luồng cài đặt, chẩn đoán từ Source Cloud và Gradle stage logs; không lấy APK cũ để thay thế kết quả Build lỗi.
- Orchestrator chỉ Build và hậu kiểm artifact; **không cài APK lên thiết bị**.

### Cài APK và Device Smoke qua ADB

- Cài đặt là bước riêng sau khi Orchestrator Build thành công và xác định được APK đầu ra.
- Kiểm tra `adb devices -l`; chỉ tự chọn thiết bị khi có đúng một thiết bị ở trạng thái `device`. Nếu không có hoặc có nhiều thiết bị, dừng và báo rõ; không tự đoán serial.
- Xác minh APK được lấy từ `APK_PATH` của lần Build hiện tại và file tồn tại trước khi cài.
- Cài/cập nhật bằng `adb -s "$SERIAL" install -r "$APK_PATH"`; không tự uninstall, clear-data hoặc xóa dữ liệu ứng dụng.
- Mở ứng dụng bằng `adb -s "$SERIAL" shell am start -W -n dev.bosz.ctrlui/.app.MainActivity`.
- Thu Logcat qua ADB, kiểm tra process bằng `pidof`, quét crash markers và lưu output vào `artifacts/test-evidence/`.
- Nếu cần dumpsys, gọi qua thiết bị bằng `adb -s "$SERIAL" shell dumpsys ...`; không giả định Android system binaries nằm trong Termux PATH.
- Không dùng `termux-open` để thay thế luồng cài ADB; không chờ `lastUpdateTime` hoặc tự tạo cơ chế xác nhận cài đặt bằng installer UI.
- Không coi mở được Activity hoặc smoke test khởi động là nghiệm thu Workspace. Overlay/Bounds, Node selection và hiệu năng phải có kiểm tra riêng; PASS tính năng vẫn cần đủ năm tiêu chí tại Sổ neo.

### Trình tự chuẩn và hồ sơ

1. Xác định Source root, đọc trạng thái thiết bị ADB và chọn serial hợp lệ.
2. Chạy `ctrlui-build.sh debug`; chỉ tiếp tục nếu Orchestrator PASS và có `APK_PATH` hợp lệ.
3. Cài APK bằng `adb install -r`, mở MainActivity, thu process state và Logcat.
4. Lưu Gradle stage logs trong `artifacts/runtime-evidence/`; lưu install/device/runtime test logs trong `artifacts/test-evidence/`.
5. Lưu command history `.sh` và `.md` trong `artifacts/command-history/`; cập nhật trạng thái hồ sơ bằng output runtime thực tế, không đánh dấu PASS khi chưa có bằng chứng.
6. Không tự push/commit Cloud. Bosz quản lý đồng bộ Local lên GitHub.

RULES

cp -p "$PROGRESS" "$PROGRESS_BACKUP"

if grep -Fq '## Quy tắc Build và cài APK — bắt buộc' "$PROGRESS"; then
    printf '[STOP] RULE_SECTION_ALREADY_EXISTS; no Progress overwrite\n'
    exit 3
fi

awk -v insertfile="$RULES_TMP" '
BEGIN { inserted = 0 }
/^## Kiến trúc đã duyệt$/ && inserted == 0 {
    while ((getline line < insertfile) > 0) print line
    close(insertfile)
    print ""
    inserted = 1
}
{ print }
END {
    if (inserted == 0) exit 42
}
' "$PROGRESS" > "$PROGRESS_TMP"

chmod 600 "$PROGRESS_TMP"
mv -f "$PROGRESS_TMP" "$PROGRESS"

cp -p "$SCRIPT_SOURCE" "$HISTORY_SH_TMP"
chmod 600 "$HISTORY_SH_TMP"
mv -f "$HISTORY_SH_TMP" "$HISTORY_SH"

{
    printf '# CtrlUi Command History — BUILD-INSTALL-RULES-01\n\n'
    printf -- '- Session: %s\n' "$SESSION"
    printf -- '- Objective: anchor official Build and ADB installation rules in Progress.md.\n'
    printf -- '- Cloud baseline: th3h3m0i-del/ten-reepo main@%s\n' "$LOCAL_HEAD"
    printf -- '- Progress SHA before: %s\n' "$PROGRESS_SHA_BEFORE"
    printf -- '- Scope: Progress.md and command-history only.\n'
    printf -- '- Build contract: ctrlui-build.sh owns Build and artifact verification; it does not install APK.\n'
    printf -- '- Install contract: separate ADB install/launch/logcat workflow.\n'
    printf -- '- Backup: %s\n' "$PROGRESS_BACKUP"
    printf -- '- Temp/log: %s\n' "$RUN_DIR"
    printf -- '- Cloud write/push: none.\n'
    printf -- '- Status: GENERATED\n\n'
    printf '## Executable script — verbatim\n\n```bash\n'
    cat "$HISTORY_SH"
    printf '\n```\n'
} > "$HISTORY_MD_TMP"

chmod 600 "$HISTORY_MD_TMP"
mv -f "$HISTORY_MD_TMP" "$HISTORY_MD"

# ==================== REPORT ====================
printf '\n========== REPORT ==========\n'
printf 'SESSION=%s\n' "$SESSION"
printf 'PROGRESS=%s\n' "$PROGRESS"
printf 'PROGRESS_SHA_BEFORE=%s\n' "$PROGRESS_SHA_BEFORE"
printf 'PROGRESS_SHA_AFTER='
sha256sum "$PROGRESS"
printf 'BACKUP=%s\n' "$PROGRESS_BACKUP"
printf 'HISTORY_SH=%s\n' "$HISTORY_SH"
printf 'HISTORY_MD=%s\n' "$HISTORY_MD"
printf 'RULES_INSERTED_AT=before ## Kiến trúc đã duyệt\n'

printf '\n===== TOUCHED FILE HASHES =====\n'
sha256sum "$PROGRESS" "$PROGRESS_BACKUP" "$HISTORY_SH" "$HISTORY_MD"

printf '\n===== GIT STATUS =====\n'
git -C "$GIT_ROOT" status -s

printf '\n===== GIT DIFF HEAD STAT =====\n'
git -C "$GIT_ROOT" diff HEAD --stat

printf '\nREPORT | RESULT=LOCAL_PROGRESS_UPDATED'
printf '\nREPORT | CLOUD_PUSH=NOT_PERFORMED\n'
__ww_rc=$?
# Cleanup trace/trap
set +x 2>/dev/null || true
exec 10>&- 2>/dev/null || true
trap - DEBUG 2>/dev/null || true
exit "$__ww_rc"

```
