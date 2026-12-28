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
SESSION="20261229-005000-CORE-BOUNDARY-01"
CLOUD_BASELINE="764f31535bc3fae8fab84585b20adfc312378fd5"

GIT_ROOT="$(realpath -e "$HOME/ten-reepo")"
SOURCE_ROOT="$(realpath -e "$GIT_ROOT/ctrlui")"
PROGRESS="$SOURCE_ROOT/Progress.md"
HISTORY_DIR="$SOURCE_ROOT/artifacts/command-history"
RUN_DIR="$HOME/None/tmp/ctrlui/$SESSION"

SCRIPT_SOURCE="$(realpath -e "${BASH_SOURCE[0]}")"
HISTORY_MD="$HISTORY_DIR/$SESSION.md"
HISTORY_SH="$HISTORY_DIR/$SESSION.sh"

for tool in realpath git date mkdir chmod cp mktemp mv sha256sum python3; do
    command -v "$tool" >/dev/null 2>&1 || exit 2
done

LOCAL_HEAD="$(git -C "$GIT_ROOT" rev-parse HEAD)"
[[ "$LOCAL_HEAD" == "$CLOUD_BASELINE" ]] || {
    printf 'SETUP_FAIL | HEAD_MISMATCH | CLOUD=%s | LOCAL=%s\n' "$CLOUD_BASELINE" "$LOCAL_HEAD"
    exit 2
}

mkdir -p "$HISTORY_DIR" "$RUN_DIR"
chmod 700 "$RUN_DIR"

[[ ! -e "$HISTORY_MD" && ! -e "$HISTORY_SH" ]] || {
    printf 'SETUP_FAIL | SESSION_ARTIFACT_ALREADY_EXISTS\n'
    exit 2
}

printf 'SETUP | SESSION=%s\n' "$SESSION"
printf 'SETUP | CLOUD_BASELINE=%s\n' "$CLOUD_BASELINE"
printf 'SETUP | GIT_ROOT=%s\n' "$GIT_ROOT"
printf 'SETUP | SOURCE_ROOT=%s\n' "$SOURCE_ROOT"
printf 'SETUP | LOCAL_HEAD=%s\n' "$LOCAL_HEAD"
printf 'SETUP | PROGRESS=%s\n' "$PROGRESS"
printf 'SETUP | HISTORY_DIR=%s\n' "$HISTORY_DIR"
printf 'SETUP | RUN_DIR=%s\n' "$RUN_DIR"

# ==================== MUTATE ====================
HISTORY_SH_TMP="$(mktemp "$HISTORY_DIR/.$SESSION.sh.XXXXXX")"
cp "$SCRIPT_SOURCE" "$HISTORY_SH_TMP"
chmod 600 "$HISTORY_SH_TMP"
mv -f "$HISTORY_SH_TMP" "$HISTORY_SH"

python3 - "$PROGRESS" "$SESSION" <<'PY'
from pathlib import Path
import os
import re
import sys
import tempfile

progress = Path(sys.argv[1])
session = sys.argv[2]
content = progress.read_text(encoding="utf-8")

completed_insert = """- Build Foundation tranche 2 — Core Foundation:
  - Tạo `:core:common`, `:core:model`, `:core:domain`.
  - Tạo `AppResult`/`AppError`, typed canonical IDs và các model nền.
  - Tạo `FlowValidator` cùng Unit Test cho Common, Model và Domain.
  - Build/Unit Test: PASS; `BUILD SUCCESSFUL`, 86 tác vụ Gradle được thực thi.
  - Runtime evidence: `ctrlui/artifacts/runtime-evidence/20261228T174811Z-24700/build-unit-test.log`.
  - Command history: `20261228-CORE-FOUNDATION-02`.

"""

doing_section = """## Đang làm

- Rà soát API/package boundaries giữa Core, Contracts và Application.
- Xác định dependency direction, trách nhiệm port/use case/UI projection và các điểm cần điều chỉnh trước khi triển khai Data.
- Chưa sửa source hoặc dependency trong bước rà soát này.

"""

next_section = """## Tiếp theo

1. Hoàn tất rà soát API/package boundaries giữa Core, Contracts và Application.
2. Chốt dependency graph và trách nhiệm package; chỉ sửa các điểm có căn cứ từ kiến trúc đã duyệt.
3. Thiết kế `:data:local`: Room3 schema, Repository, migration và asset storage theo canonical model và Repository contracts.
4. Thiết kế `:orchestration`: registry, capability resolution, cancellation và fallback policy.
5. Tạo các Provider theo hợp đồng; không để Feature gọi Provider trực tiếp.
6. Tích hợp Build Source vào Application Use Case và Repository.
7. Kiểm thử Regression/Integration; chỉ nghiệm thu Feature khi đủ năm tiêu chí.

"""

if content.count("## Đang làm\n") != 1:
    raise RuntimeError("Progress doing section anchor mismatch")
if content.count("## Tiếp theo\n") != 1:
    raise RuntimeError("Progress next section anchor mismatch")
if content.count("## Hồ sơ liên quan\n") != 1:
    raise RuntimeError("Progress related section anchor mismatch")

content = content.replace("## Đang làm\n", completed_insert + "## Đang làm\n", 1)

content, doing_count = re.subn(
    r"(?ms)^## Đang làm\n.*?(?=^## Tiếp theo\n)",
    doing_section,
    content,
    count=1
)
if doing_count != 1:
    raise RuntimeError("Progress doing section replacement failed")

content, next_count = re.subn(
    r"(?ms)^## Tiếp theo\n.*?(?=^## Hồ sơ liên quan\n)",
    next_section,
    content,
    count=1
)
if next_count != 1:
    raise RuntimeError("Progress next section replacement failed")

history_reference = f"- Core Foundation tranche 2 và boundary review: {session}."
if history_reference not in content:
    content = content.replace(
        "## Hồ sơ liên quan\n",
        "## Hồ sơ liên quan\n\n" + history_reference + "\n",
        1
    )

fd, temp_name = tempfile.mkstemp(
    prefix=".Progress.md.",
    suffix=".tmp",
    dir=str(progress.parent)
)
try:
    with os.fdopen(fd, "w", encoding="utf-8", newline="") as stream:
        stream.write(content)
        stream.flush()
        os.fsync(stream.fileno())
    os.chmod(temp_name, progress.stat().st_mode & 0o777)
    os.replace(temp_name, progress)
except Exception:
    try:
        os.unlink(temp_name)
    except FileNotFoundError:
        pass
    raise

print("MUTATE | PROGRESS_UPDATED=" + str(progress))
print("MUTATE | CORE_FOUNDATION_TRANCHE_2_RECORDED=COMPLETE")
print("MUTATE | API_PACKAGE_BOUNDARY_REVIEW_RECORDED=IN_PROGRESS")
print("MUTATE | DATA_LOCAL_RECORDED=GATED")
PY

HISTORY_MD_TMP="$(mktemp "$HISTORY_DIR/.$SESSION.md.XXXXXX")"
{
    printf '# CtrlUi Command History — CORE-BOUNDARY\n\n'
    printf -- '- Session: %s\n' "$SESSION"
    printf -- '- Time: %s\n' "$(date '+%Y-%m-%d %H:%M:%S %z')"
    printf '%s\n' '- Objective: reconcile Progress with Core Foundation tranche 2 Build/Unit Test evidence and begin API/package boundary review.'
    printf -- '- Cloud baseline: main@%s\n' "$CLOUD_BASELINE"
    printf '%s\n' '- Scope: update Progress.md and create this command-history pair; no application source or dependency changes.'
    printf '%s\n' '- Evidence: ctrlui/artifacts/runtime-evidence/20261228T174811Z-24700/build-unit-test.log'
    printf '%s\n' '- Boundary review: read-only inspection of Core Common/Model/Domain, Contracts, Application, AppGraph, Feature Build and Android adapters.'
    printf '%s\n' '- Backup: none; Progress is Git-tracked at the recorded baseline.'
    printf -- '- Temp: %s\n' "$RUN_DIR"
    printf '%s\n\n' '- Status: GENERATED'
    printf '%s\n\n' '## Exact command'
    printf '%s\n' '```bash'
    cat "$HISTORY_SH"
    printf '\n%s\n' '```'
} > "$HISTORY_MD_TMP"
chmod 600 "$HISTORY_MD_TMP"
mv -f "$HISTORY_MD_TMP" "$HISTORY_MD"

# ==================== REPORT ====================
printf '\nREPORT | SETUP=PASS\n'
printf 'REPORT | MUTATE=COMPLETED\n'

printf '\nREPORT | TOUCHED_FILES\n'
printf '%s\n' \
    "ctrlui/Progress.md" \
    "ctrlui/artifacts/command-history/$SESSION.md" \
    "ctrlui/artifacts/command-history/$SESSION.sh"

printf '\nREPORT | BACKUP=NONE_GIT_TRACKED_BASELINE\n'

printf '\nREPORT | HASHES\n'
sha256sum "$PROGRESS" "$HISTORY_MD" "$HISTORY_SH"

printf '\nREPORT | GIT_STATUS\n'
git -C "$GIT_ROOT" status -s

printf '\nREPORT | DIFF_STAT\n'
git -C "$GIT_ROOT" diff HEAD --stat

printf '\nREPORT | NEXT_ACTION=GIIT_PUSH\n'
__ww_rc=$?
# Cleanup trace/trap
set +x 2>/dev/null || true
exec 10>&- 2>/dev/null || true
trap - DEBUG 2>/dev/null || true
exit "$__ww_rc"
