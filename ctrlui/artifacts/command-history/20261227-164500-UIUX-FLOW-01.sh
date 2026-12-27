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
SESSION="20261227-164500-UIUX-FLOW-01"
GIT_ROOT="$(realpath -e "$HOME/ten-reepo")"
SOURCE_ROOT="$(realpath -e "$GIT_ROOT/ctrlui")"
PROGRESS="$SOURCE_ROOT/Progress.md"
HISTORY_DIR="$SOURCE_ROOT/artifacts/command-history"
BACKUP_DIR="$HOME/None/backup/ctrlui/$SESSION"
TMP_DIR="$HOME/None/tmp/ctrlui/$SESSION"
HISTORY_MD="$HISTORY_DIR/$SESSION.md"
HISTORY_SH="$HISTORY_DIR/$SESSION.sh"

for tool in realpath git python3 cp mv mktemp mkdir chmod sha256sum; do
  command -v "$tool" >/dev/null 2>&1 || {
    printf 'SETUP | MISSING_TOOL=%s\n' "$tool"
    exit 1
  }
done

printf 'SETUP | SESSION=%s\n' "$SESSION"
printf 'SETUP | GIT_ROOT=%s\n' "$GIT_ROOT"
printf 'SETUP | SOURCE_ROOT=%s\n' "$SOURCE_ROOT"
printf 'SETUP | PROGRESS=%s\n' "$PROGRESS"
printf 'SETUP | LOCAL_HEAD=%s\n' "$(git -C "$GIT_ROOT" rev-parse HEAD)"

# ==================== MUTATE ====================
mkdir -p "$BACKUP_DIR" "$TMP_DIR" "$HISTORY_DIR"
chmod 700 "$BACKUP_DIR" "$TMP_DIR"

cp -p "$PROGRESS" "$BACKUP_DIR/Progress.md.before"

# Lưu nguyên văn executable vào command-history bằng atomic rename.
HISTORY_CANDIDATE="$(mktemp "$HISTORY_DIR/.${SESSION}.sh.XXXXXX")"
cp -p "${BASH_SOURCE[0]}" "$HISTORY_CANDIDATE"
chmod 700 "$HISTORY_CANDIDATE"
mv -f "$HISTORY_CANDIDATE" "$HISTORY_SH"

python3 - "$PROGRESS" "$HISTORY_MD" "$HISTORY_SH" "$SESSION" <<'PY'
from pathlib import Path
import os
import sys
import tempfile

progress_path = Path(sys.argv[1])
history_md = Path(sys.argv[2])
history_sh = Path(sys.argv[3])
session = sys.argv[4]

def atomic_write(path: Path, content: str):
    fd, candidate = tempfile.mkstemp(
        prefix=f".{path.name}.atomic.",
        dir=str(path.parent)
    )
    try:
        with os.fdopen(fd, "w", encoding="utf-8", newline="") as stream:
            stream.write(content)
        os.chmod(candidate, path.stat().st_mode if path.exists() else 0o600)
        os.replace(candidate, path)
    except Exception:
        try:
            os.unlink(candidate)
        except FileNotFoundError:
            pass
        raise

content = progress_path.read_text(encoding="utf-8")

start_marker = "### Trình tự dự án đã chốt\n"
end_marker = "\n### Quy tắc\n"

start = content.index(start_marker)
end = content.index(end_marker, start)

new_sequence = """### Trình tự dự án đã chốt — UI/UX-driven

1. **Khởi tạo dự án:** tạo `ctrlui/` và `Progress.md`.
2. **Kiến trúc nền và cấu hình tương thích:** duy trì các quyết định kiến trúc đã duyệt và compatibility baseline đã kiểm chứng. Không suy diễn rằng isolated build PASS đồng nghĩa ứng dụng CtrlUi đã build/runtime PASS.
3. **Thiết kế UI/UX trước Source chi tiết:** thiết kế và duyệt tuần tự từng màn hình. Mỗi màn hình phải thể hiện mục đích, bố cục, thành phần, hành động, trạng thái và điều hướng.
4. **Đặc tả hợp đồng màn hình:** sau khi màn hình được duyệt, xác định dữ liệu đầu vào/đầu ra, state, event, validation, lỗi, quyền cần thiết và quan hệ chuyển màn hình.
5. **Suy ra kiến trúc Source theo màn hình:** từ hợp đồng đã chốt mới xác định Model, Use Case, Repository, Provider, Orchestrator, Presentation và ranh giới module/API liên quan.
6. **Triển khai theo phạm vi đã duyệt:** chỉ triển khai Source tương ứng với màn hình và hợp đồng đã được duyệt; kiểm tra tích hợp và regression với các màn hình đã hoàn thành.
7. **Hoàn thiện luồng toàn ứng dụng:** đối chiếu điều hướng, dữ liệu, trạng thái và hành vi xuyên suốt giữa các màn hình.

UI/UX dẫn dắt thiết kế tương tác và Presentation; luật nghiệp vụ, canonical data và bất biến dữ liệu vẫn độc lập với UI.
"""

content = content[:start] + new_sequence + content[end:]

old_status = "- UI/UX: Blocked until technical configuration is completed and approved."
new_status = (
    "- UI/UX: APPROVED TO START — thiết kế từng màn hình trước Source chi tiết; "
    "mỗi màn hình phải được duyệt trước khi suy ra hợp đồng và Source tương ứng."
)
content = content.replace(old_status, new_status, 1)

old_next = (
    "- Tiếp theo sau khi khởi tạo thành công: khảo sát local runtime/toolchain "
    "và đối chiếu toàn bộ Sổ neo; sau đó lập đề xuất kiến trúc + cấu hình app để Bosz duyệt."
)
new_next = (
    "- Bước UI/UX tiếp theo: thiết kế App Shell / Navigation; duyệt màn hình này "
    "trước khi chuyển sang Build. Không tạo Source scaffold trong bước thiết kế."
)
content = content.replace(old_next, new_next, 1)

section = f"""
## Quy trình UI/UX-driven đã duyệt — {session}

- Trạng thái: APPROVED.
- Quyết định: thiết kế UI/UX trước Source chi tiết; duyệt từng màn hình rồi mới suy ra kiến trúc và Source tương ứng.
- Mỗi màn hình đi theo chu trình: thiết kế UI/UX → duyệt/khóa → đặc tả screen contract → suy ra Source boundary → triển khai khi phạm vi tương ứng được duyệt.
- Screen contract phải mô tả dữ liệu, state, event, hành động, validation, lỗi, quyền và điều hướng.
- Không thiết kế toàn bộ module/API/model trong khoảng trống trước khi hiểu các màn hình và luồng sử dụng.
- Luật nghiệp vụ và bất biến dữ liệu vẫn độc lập với UI; UI không được chứa luật nghiệp vụ.
- Thứ tự khởi đầu: App Shell / Navigation → Build → Flow → Template → Simulator → Live + Overlay.
- Bước tiếp theo: thiết kế App Shell / Navigation; sau khi duyệt mới chuyển sang Build.
- Compatibility build PASS trước đây chỉ áp dụng cho project thử nghiệm cô lập; chưa có on-device smoke test và chưa chứng minh ứng dụng CtrlUi đã build.
- Nhận diện script: `ctrlui/build.sh` là Local FM Standalone Build Orchestrator, được gọi trong compatibility pipeline. Chưa đổi tên vì đây không phải một script build riêng của ứng dụng CtrlUi; các command-history cũ còn tham chiếu đường dẫn này.
- Việc đổi tên script được để lại chờ xác định đúng artifact và phương án bảo toàn đường dẫn tương thích.
- Không sửa Source, Gradle config hoặc `ctrlui/build.sh` trong phiên này.
- Backup: `~/None/backup/ctrlui/{session}/Progress.md.before`.
- Command history: `ctrlui/artifacts/command-history/{session}.md` và `{session}.sh`.
""".replace("{session}", session)

content = content.rstrip() + "\n\n" + section
atomic_write(progress_path, content)

script_text = history_sh.read_text(encoding="utf-8")
history_content = f"""# {session}

- Status: GENERATED; awaiting Bosz runtime output.
- Cloud baseline: `th3h3m0i-del/ten-reepo` / `main` / `e3c57b666fa9f043d7dacd91e7a8f6d586920b26`.
- Scope: update `ctrlui/Progress.md`; create CTRL-11 history artifacts.
- Approved change: UI/UX-driven workflow; screen-by-screen design and approval before deriving corresponding Source.
- Next design target: App Shell / Navigation.
- Script rename: deferred; `ctrlui/build.sh` is Local FM Standalone Build Orchestrator and historical command scripts reference its path.
- No Source, Gradle configuration or build script content changed.
- Backup: `~/None/backup/ctrlui/{session}/Progress.md.before`.
- Exact executable is preserved below.

## Exact executable

```bash
{script_text.rstrip()}
# Cleanup trace/trap
set +x 2>/dev/null || true
exec 10>&- 2>/dev/null || true
trap - DEBUG 2>/dev/null || true
