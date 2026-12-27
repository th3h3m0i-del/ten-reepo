#!/data/data/com.termux/files/usr/bin/bash
set -Eeuo pipefail

SESSION="20261227-142500-NAV-PRINCIPLES-01"
GIT_ROOT="$HOME/ten-reepo"
SOURCE_ROOT="$GIT_ROOT/ctrlui"
ANCHOR="$SOURCE_ROOT/Sổ neo đặc tả.md"
PROGRESS="$SOURCE_ROOT/Progress.md"
HISTORY="$SOURCE_ROOT/artifacts/command-history"
BACKUP="$HOME/None/backup/ctrlui/$SESSION"
TMP_ROOT="$HOME/None/tmp/ctrlui/$SESSION"

echo "========== SETUP =========="
for tool in git python3 realpath sha256sum; do
    command -v "$tool"
done

GIT_ROOT="$(realpath "$GIT_ROOT")"
SOURCE_ROOT="$(realpath "$SOURCE_ROOT")"
ANCHOR="$SOURCE_ROOT/Sổ neo đặc tả.md"
PROGRESS="$SOURCE_ROOT/Progress.md"
HISTORY="$SOURCE_ROOT/artifacts/command-history"

printf 'SESSION=%s\nGIT_ROOT=%s\nSOURCE_ROOT=%s\n' \
    "$SESSION" "$GIT_ROOT" "$SOURCE_ROOT"
printf 'ANCHOR=%s\nPROGRESS=%s\n' "$ANCHOR" "$PROGRESS"
printf 'BACKUP=%s\nTMP_ROOT=%s\n' "$BACKUP" "$TMP_ROOT"
git -C "$GIT_ROOT" rev-parse --show-toplevel
git -C "$GIT_ROOT" branch --show-current

mkdir -p "$BACKUP" "$TMP_ROOT" "$HISTORY"

echo "========== MUTATE =========="

cp -p "$ANCHOR" "$BACKUP/Sổ neo đặc tả.md.before"
cp -p "$PROGRESS" "$BACKUP/Progress.md.before"

python3 - "$ANCHOR" "$PROGRESS" "$SESSION" <<'PY'
import os
import sys
from pathlib import Path

anchor_path = Path(sys.argv[1])
progress_path = Path(sys.argv[2])
session = sys.argv[3]

anchor_marker = f"<!-- CTRLUI-NAV-PRINCIPLES-{session} -->"
progress_marker = f"<!-- CTRLUI-NAV-PRINCIPLES-{session} -->"

anchor_addition = f"""

{anchor_marker}
## Quyết định Navigation State và phục hồi Live — {session}

- Trạng thái: APPROVED — 5 nguyên tắc nền tảng.
- Navigation State tách biệt Feature State; Navigation chỉ sở hữu trạng thái điều hướng, Feature sở hữu trạng thái nghiệp vụ của chính nó.
- Back Stack giữ khả năng quay lại Feature mà không tự xóa Feature State hoặc dữ liệu đã có.
- Activity recreation khôi phục trạng thái giao diện/điều hướng; không tạo mới hoặc khởi chạy lại Live Session chỉ vì Activity được tạo lại.
- Process Death không tự động tiếp tục hoặc phát lại hành động thực thi. Việc khôi phục trạng thái giao diện không chứng minh phiên thực thi còn hoạt động.
- Live Session chỉ được xem là có thể phục hồi sau khi xác minh trạng thái runtime; không suy ra trạng thái ACTIVE hoặc resumable chỉ từ Navigation State đã khôi phục.
- Phạm vi quyết định hiện tại chỉ khóa 5 nguyên tắc trên. Route schema, Back Stack representation, Saved State payload, Live Session state machine, persistence schema, transition guards và API cụ thể vẫn cần thiết kế/duyệt riêng.
- Không tạo Source scaffold, Gradle module, package hoặc build config từ quyết định này.
- Session: `{session}`.
"""

progress_addition = f"""

## Navigation State và phục hồi Live — {session}

- Trạng thái: APPROVED — 5 nguyên tắc nền tảng đã được Bosz duyệt.
- Đã ghi quyết định bền vững vào `ctrlui/Sổ neo đặc tả.md`.
- Phạm vi: tách Navigation State/Feature State; Back Stack không tự xóa Feature State; Activity recreation không tạo lại Live Session; Process Death không tự phát lại hành động; Live Session phải xác minh runtime trước khi phục hồi.
- Chưa chốt schema/API, route representation, Saved State payload, Live Session state machine hoặc persistence schema.
- Chưa sửa Source, Gradle, Manifest hoặc tạo scaffold.
- Session: `{session}`.
- Backup: `~/None/backup/ctrlui/{session}/`.
- Command history: `ctrlui/artifacts/command-history/{session}.md` và `{session}.sh`.
- Bước tiếp theo: tiếp tục thiết kế chi tiết Navigation State và Back Stack trên nền 5 nguyên tắc đã duyệt; chưa triển khai Source.
"""

def atomic_append(path: Path, marker: str, addition: str) -> None:
    content = path.read_text(encoding="utf-8")
    updated = content.rstrip() + "\n" + addition
    temp = path.with_name(path.name + "." + session + ".tmp")
    with temp.open("x", encoding="utf-8", newline="\n") as f:
        f.write(updated)
        f.flush()
        os.fsync(f.fileno())
    os.replace(temp, path)

atomic_append(anchor_path, anchor_marker, anchor_addition)
atomic_append(progress_path, progress_marker, progress_addition)
PY

HISTORY_MD="$HISTORY/$SESSION.md"
HISTORY_SH="$HISTORY/$SESSION.sh"
HISTORY_MD_TMP="$TMP_ROOT/$SESSION.md.tmp"
HISTORY_SH_TMP="$TMP_ROOT/$SESSION.sh.tmp"

cp "$0" "$HISTORY_SH_TMP"
chmod 755 "$HISTORY_SH_TMP"
mv "$HISTORY_SH_TMP" "$HISTORY_SH"

{
    printf '# Command History — %s\n\n' "$SESSION"
    printf '%s\n' \
      '- Status: GENERATED; runtime result pending.' \
      '- Scope: record the five approved Navigation State and Live recovery principles.' \
      '- Cloud baseline: `th3h3m0i-del/ten-reepo`, branch `main`, commit `e867b88745fb199e7863afcd4b799c8aa6ee541f`.' \
      '- Files changed: `ctrlui/Sổ neo đặc tả.md`, `ctrlui/Progress.md`.' \
      "- Backup: \`~/None/backup/ctrlui/$SESSION/\`." \
      "- Executable artifact: \`ctrlui/artifacts/command-history/$SESSION.sh\`." \
      '- No Source, Gradle, Manifest, scaffold, install, commit, or push.' \
      ''
    printf '%s\n' '## Exact executable command' '' '```bash'
    cat "$0"
    printf '\n%s\n' '```'
} > "$HISTORY_MD_TMP"
mv "$HISTORY_MD_TMP" "$HISTORY_MD"

echo "========== REPORT =========="
printf '\n-- Files touched --\n'
printf '%s\n' \
  "$ANCHOR" \
  "$PROGRESS" \
  "$HISTORY_MD" \
  "$HISTORY_SH"

printf '\n-- Backups --\n'
find "$BACKUP" -maxdepth 1 -type f -print

printf '\n-- SHA-256 --\n'
sha256sum \
  "$ANCHOR" \
  "$PROGRESS" \
  "$HISTORY_MD" \
  "$HISTORY_SH" \
  "$BACKUP/Sổ neo đặc tả.md.before" \
  "$BACKUP/Progress.md.before"

printf '\n-- Git status --\n'
git -C "$GIT_ROOT" status -s

printf '\n-- Git diff HEAD --stat --\n'
git -C "$GIT_ROOT" diff HEAD --stat
