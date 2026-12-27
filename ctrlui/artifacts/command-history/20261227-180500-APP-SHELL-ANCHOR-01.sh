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
SESSION="20261227-180500-APP-SHELL-ANCHOR-01"
EXPECTED_CLOUD="6bd24204db5e2a2e1dbbd3167d0bb7fc17785aef"

for tool in realpath git python3 sha256sum; do
    command -v "$tool" >/dev/null
done

GIT_ROOT="$(realpath "$HOME/ten-reepo")"
SOURCE_ROOT="$(realpath "$GIT_ROOT/ctrlui")"
PROGRESS="$SOURCE_ROOT/Progress.md"
HISTORY_DIR="$SOURCE_ROOT/artifacts/command-history"
HISTORY_SH="$HISTORY_DIR/$SESSION.sh"
HISTORY_MD="$HISTORY_DIR/$SESSION.md"
BACKUP_DIR="$HOME/None/backup/ctrlui/$SESSION"
TMP_DIR="$HOME/None/tmp/ctrlui/$SESSION"
LOCAL_HEAD="$(git -C "$GIT_ROOT" rev-parse HEAD)"

printf 'SETUP | SESSION=%s\n' "$SESSION"
printf 'SETUP | CLOUD_BASELINE=%s\n' "$EXPECTED_CLOUD"
printf 'SETUP | LOCAL_HEAD=%s\n' "$LOCAL_HEAD"
printf 'SETUP | GIT_ROOT=%s\n' "$GIT_ROOT"
printf 'SETUP | SOURCE_ROOT=%s\n' "$SOURCE_ROOT"

# ==================== MUTATE ====================
mkdir -p "$BACKUP_DIR" "$TMP_DIR" "$HISTORY_DIR"
chmod 700 "$BACKUP_DIR" "$TMP_DIR"

cp -p "$PROGRESS" "$BACKUP_DIR/Progress.md.before"

HISTORY_CANDIDATE="$(mktemp "$HISTORY_DIR/.${SESSION}.sh.XXXXXX")"
cp -p "${BASH_SOURCE[0]}" "$HISTORY_CANDIDATE"
chmod 700 "$HISTORY_CANDIDATE"
mv "$HISTORY_CANDIDATE" "$HISTORY_SH"

python3 - "$PROGRESS" "$HISTORY_MD" "$HISTORY_SH" "$SESSION" "$EXPECTED_CLOUD" "$LOCAL_HEAD" <<'PY'
from pathlib import Path
import os
import sys
import tempfile

progress_path = Path(sys.argv[1])
history_md = Path(sys.argv[2])
history_sh = Path(sys.argv[3])
session, cloud_head, local_head = sys.argv[4:7]

def atomic_write(path, data):
    fd, candidate = tempfile.mkstemp(
        prefix="." + path.name + ".atomic.",
        dir=str(path.parent)
    )
    try:
        with os.fdopen(fd, "w", encoding="utf-8", newline="") as stream:
            stream.write(data)
        os.chmod(candidate, path.stat().st_mode if path.exists() else 0o600)
        os.replace(candidate, path)
    except Exception:
        try:
            os.unlink(candidate)
        except FileNotFoundError:
            pass
        raise

content = progress_path.read_text(encoding="utf-8")

section = f"""
## App Shell / Navigation — {session}

- Trạng thái: APPROVED cho màn hình, screen contract và bản đồ Source.
- Mẫu giao diện: Command Center, Cosmic Black; nội dung hiển thị thuần tiếng Việt.
- App Shell gồm nhận diện CtrlUi, menu, cài đặt, hành động chính Xây dựng, các lối vào Luồng/Mẫu/Mô phỏng và Mở Live.
- Live phải xác định loại phiên Build Live hoặc Flow Live trước khi đi tiếp.
- App Shell chỉ điều hướng; không chứa luật nghiệp vụ, không đọc Template, không gọi Accessibility và không tự thực thi tính năng.
- Bản đồ Source đã duyệt: App là composition root; AppGraph lắp ráp thành phần; navigation quản lý điều hướng; Design System cung cấp giao diện dùng chung; mỗi Feature quản lý nghiệp vụ và state riêng.
- Navigation không gọi trực tiếp database hoặc concrete provider. Feature gọi nghiệp vụ qua application/use-case contract phù hợp.
- Core không phụ thuộc Android/UI; Simulator luôn Offline và không gọi adapter thực thi thiết bị.
- Không yêu cầu quyền Android chỉ để mở App Shell; quyền chỉ được yêu cầu tại tính năng thực sự cần.
- Navigation State chỉ sở hữu trạng thái điều hướng; state nghiệp vụ thuộc Feature tương ứng.
- Back Stack phải giữ luồng quay lại giữa các màn hình mà không tự xóa dữ liệu Feature.
- Quy tắc chi tiết về Back Stack, Activity lifecycle, process death và phục hồi Live Session chưa được chốt; tiếp tục thiết kế riêng, không suy diễn thành Source/API.
- Không tạo Source scaffold, Gradle module, package hoặc build config trong bước này.
- Bước tiếp theo: thiết kế và chốt Navigation State, Back Stack, Activity lifecycle, process recreation và quy tắc phục hồi Live Session.
- Cloud baseline lúc sinh lệnh: `main` `{cloud_head}`.
- Local HEAD lúc sinh lệnh: `{local_head}`.
- Backup: `~/None/backup/ctrlui/{session}/Progress.md.before`.
- Command history: `ctrlui/artifacts/command-history/{session}.md` và `{session}.sh`.
"""

atomic_write(progress_path, content.rstrip() + "\n\n" + section.lstrip())

script = history_sh.read_text(encoding="utf-8")
record = f"""# {session}

- Status: GENERATED; awaiting Bosz runtime output.
- Scope: append approved App Shell / Navigation decisions and next design step to `ctrlui/Progress.md`.
- Cloud baseline: `main` at `{cloud_head}`.
- Local HEAD at command generation: `{local_head}`.
- Approved: App Shell screen, screen contract and Source map.
- Explicitly not approved/finalized: detailed Back Stack, Activity lifecycle, process-death restoration and Live Session recovery behavior.
- No Source, architecture document, Gradle configuration or build script mutation.
- Backup: `~/None/backup/ctrlui/{session}/Progress.md.before`.
- Temporary workspace: `~/None/tmp/ctrlui/{session}/`.
- Status remains GENERATED until runtime output is reviewed.

## Exact executable

```bash
{script.rstrip()}
```
"""
atomic_write(history_md, record)
PY

# ==================== REPORT ====================
printf '\nREPORT | SESSION=%s\n' "$SESSION"
printf 'REPORT | BACKUP=%s\n' "$BACKUP_DIR/Progress.md.before"
printf 'REPORT | TOUCHED=%s\n' "$PROGRESS"
printf 'REPORT | HISTORY=%s\n' "$HISTORY_MD $HISTORY_SH"

sha256sum "$PROGRESS" "$HISTORY_MD" "$HISTORY_SH" "$BACKUP_DIR/Progress.md.before"

printf '\nREPORT | GIT STATUS\n'
git -C "$GIT_ROOT" status -s
printf '\nREPORT | DIFF STAT\n'
git -C "$GIT_ROOT" diff HEAD --stat

# Cleanup trace/trap
set +x 2>/dev/null || true
exec 10>&- 2>/dev/null || true
trap - DEBUG 2>/dev/null || true
