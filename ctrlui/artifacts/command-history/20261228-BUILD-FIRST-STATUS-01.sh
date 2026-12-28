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

# ── SETUP ─────────────────────────────────────────────────────────────
SESSION="20261228-BUILD-FIRST-STATUS-01"
GIT_ROOT="$(realpath "$HOME/ten-reepo")"
SOURCE_ROOT="$(realpath "$GIT_ROOT/ctrlui")"
PROGRESS="$SOURCE_ROOT/Progress.md"
HISTORY="$SOURCE_ROOT/artifacts/command-history"
TMP_ROOT="$HOME/None/tmp/ctrlui/$SESSION"
BACKUP_ROOT="$HOME/None/backup/ctrlui/$SESSION"
SELF="$(realpath "${BASH_SOURCE[0]}")"

for tool in git python3 realpath sha256sum; do
    command -v "$tool" >/dev/null 2>&1 || {
        printf 'SETUP=FAIL missing_tool=%s\n' "$tool"
        exit 1
    }
done

[[ -d "$GIT_ROOT/.git" && -d "$SOURCE_ROOT" && -f "$PROGRESS" ]] || {
    printf 'SETUP=FAIL repository_or_progress_not_found\n'
    exit 1
}

mkdir -p "$TMP_ROOT" "$HISTORY"

GIT_REL_PROGRESS="ctrlui/Progress.md"
if [[ -n "$(git -C "$GIT_ROOT" status --porcelain -- "$GIT_REL_PROGRESS")" ]]; then
    mkdir -p "$BACKUP_ROOT"
    cp -p "$PROGRESS" "$BACKUP_ROOT/Progress.md.before"
    BACKUP_RESULT="$BACKUP_ROOT/Progress.md.before"
else
    BACKUP_RESULT="none"
fi

printf 'STATION_SETUP=PASS\n'
printf 'GIT_ROOT=%s\nSOURCE_ROOT=%s\nSESSION=%s\n' \
    "$GIT_ROOT" "$SOURCE_ROOT" "$SESSION"

# ── MUTATE ────────────────────────────────────────────────────────────
python3 - "$PROGRESS" "$TMP_ROOT" "$SESSION" <<'PY'
import os
import re
import sys
import tempfile
from pathlib import Path

progress = Path(sys.argv[1])
tmp_root = Path(sys.argv[2])
session = sys.argv[3]

text = progress.read_text(encoding="utf-8")

old_race = "- Debug Build và Unit Test: PASS; chờ runtime regression test."
if old_race not in text:
    raise SystemExit("MUTATE=STOP expected_progress_anchor_missing")

text = text.replace(
    "- Home compact: giảm cuộn không cần thiết.\n"
    "  - Build Source: thumbnail ảnh, bỏ chọn ảnh, giữ ảnh hợp lệ khi hủy Photo Picker và chọn/bỏ chọn Template.\n"
    "  - Cả bốn bước kiểm tra UI được người dùng xác nhận đạt; UI smoke: PASS.",
    "- Home compact: giảm cuộn không cần thiết.\n"
    "  - Build Source: thumbnail ảnh, bỏ chọn ảnh, giữ ảnh hợp lệ khi hủy Photo Picker và chọn/bỏ chọn Template.\n"
    "  - Cả bốn bước kiểm tra UI được người dùng xác nhận đạt; UI smoke: PASS.\n"
    "- Async image validation race:\n"
    "  - Reducer dùng request ID để loại kết quả kiểm tra ảnh cũ đến muộn.\n"
    "  - Ba tình huống runtime: ảnh A → ảnh B; ảnh A → Template; ảnh A → bỏ chọn.\n"
    "  - Người dùng xác nhận cả ba tình huống runtime đều PASS.\n"
    "  - Debug Build và Unit Test: PASS.",
    1
)

start = text.index("## Đang làm")
end = text.index("## Hồ sơ liên quan", start)

replacement = """## Đang làm

- Build Foundation — khảo sát và thiết kế trước triển khai:
  - Chốt Gradle module graph và dependency edges.
  - Chốt package/API boundaries giữa Core, Data, Providers, Platform, Features và App.
  - Thiết kế canonical Screen, Node, Bounds, Flow, Transition, Action và Template.
  - Chốt stable IDs, provenance, confidence, hệ tọa độ và schema versioning.
  - Thiết kế provider contracts, lifecycle, cancellation và normalized errors.
  - Thiết kế orchestration, Room3 schema, Repository và migration strategy.
  - Chốt test layers và provider contract/regression tests.
- Build Source đã có UI chọn nguồn và kiểm tra ảnh; Preparation vẫn chỉ là UI/điều hướng.
- Template Catalog chưa nối Repository local; canonical Template model và persistence chưa triển khai.
- Chưa có pipeline phân tích ảnh, Node Editor hoặc Output.
- Chưa nghiệm thu Feature theo đủ năm tiêu chí.

## Tiếp theo

1. Hoàn tất khảo sát source Cloud và đối chiếu Architecture.md với Sổ neo đặc tả.
2. Đề xuất chính xác module graph, dependency edges và package/API boundaries.
3. Thiết kế canonical models, IDs, bounds, coordinate system và provenance.
4. Thiết kế provider contracts, cancellation, error taxonomy và orchestration.
5. Thiết kế Room3 schema, Repository, persistence và migration.
6. Chốt test strategy trước khi tạo source scaffold.
7. Triển khai Build theo từng lớp; chỉ nghiệm thu khi đủ năm tiêu chí.

"""

text = text[:start] + replacement + text[end:]

fd, name = tempfile.mkstemp(prefix=".Progress.", suffix=".tmp", dir=progress.parent)
try:
    with os.fdopen(fd, "w", encoding="utf-8", newline="") as stream:
        stream.write(text)
        stream.flush()
        os.fsync(stream.fileno())
    os.replace(name, progress)
except Exception:
    try:
        os.unlink(name)
    except FileNotFoundError:
        pass
    raise

print("PROGRESS_UPDATE=PASS")
PY

HISTORY_MD="$HISTORY/$SESSION.md"
HISTORY_SH="$HISTORY/$SESSION.sh"

cp -- "$SELF" "$HISTORY_SH"
cat > "$TMP_ROOT/history.md" <<EOF
# $SESSION

- Objective: Reconcile Progress with user-confirmed async image race runtime PASS and record Build-first direction.
- Cloud baseline: 4a1bc0039fecf2778dbb91569e02a74a6fb97007
- Scope: ctrlui/Progress.md only; no source mutation.
- Runtime evidence: user confirmed all three async image race scenarios PASS.
- Backup: $BACKUP_RESULT
- Temp/log: $TMP_ROOT
- Command: $HISTORY_SH
- Status: GENERATED; local execution result reported separately.
EOF
mv "$TMP_ROOT/history.md" "$HISTORY_MD"

printf 'STATION_MUTATE=PASS\n'
printf 'PROGRESS=%s\nHISTORY_MD=%s\nHISTORY_SH=%s\nBACKUP=%s\n' \
    "$PROGRESS" "$HISTORY_MD" "$HISTORY_SH" "$BACKUP_RESULT"

# ── REPORT ───────────────────────────────────────────────────────────
printf '\n[REPORT] FILES\n'
for file in "$PROGRESS" "$HISTORY_MD" "$HISTORY_SH"; do
    printf '%s  ' "$file"
    sha256sum "$file"
done

printf '\n[REPORT] GIT STATUS\n'
git -C "$GIT_ROOT" status -s
printf '\n[REPORT] DIFF STAT\n'
git -C "$GIT_ROOT" diff HEAD --stat

printf '\nSTATION_REPORT=PASS\n'
# Cleanup trace/trap
set +x 2>/dev/null || true
exec 10>&- 2>/dev/null || true
trap - DEBUG 2>/dev/null || true
