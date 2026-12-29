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

SESSION="20261229-NODE-WORKSPACE-UX-02-FIX-02"
HOME_REAL="$(realpath "$HOME")"
GIT_ROOT="$(realpath "$HOME_REAL/ten-reepo")"
SOURCE_ROOT="$(realpath "$GIT_ROOT/ctrlui")"
SESSION_TMP="$HOME_REAL/None/tmp/ctrlui/$SESSION"
SESSION_BACKUP="$HOME_REAL/None/backup/ctrlui/$SESSION"
SOURCE_REL="ctrlui/features/build/src/main/java/dev/bosz/ctrlui/features/build/BuildSourceScreen.kt"
PROGRESS_REL="ctrlui/Progress.md"
SOURCE_FILE="$GIT_ROOT/$SOURCE_REL"
PROGRESS_FILE="$GIT_ROOT/$PROGRESS_REL"
HISTORY_DIR="$SOURCE_ROOT/artifacts/command-history"

echo "=== SETUP ==="
mkdir -p "$SESSION_TMP" "$SESSION_BACKUP" "$HISTORY_DIR"
printf 'GIT_ROOT=%s\nSOURCE_ROOT=%s\n' "$GIT_ROOT" "$SOURCE_ROOT"
printf 'SESSION_TMP=%s\nSESSION_BACKUP=%s\n' "$SESSION_TMP" "$SESSION_BACKUP"
printf 'BRANCH=%s\n' "$(git -C "$GIT_ROOT" branch --show-current)"
printf 'HEAD=%s\n' "$(git -C "$GIT_ROOT" rev-parse HEAD)"
for tool in python git sha256sum; do command -v "$tool"; done
test -f "$SOURCE_FILE"
test -f "$PROGRESS_FILE"
test ! -L "$SOURCE_FILE"
test ! -L "$PROGRESS_FILE"

echo "=== MUTATE ==="
cp -p "$SOURCE_FILE" "$SESSION_BACKUP/BuildSourceScreen.kt"
cp -p "$PROGRESS_FILE" "$SESSION_BACKUP/Progress.md"

python - "$SOURCE_FILE" "$PROGRESS_FILE" "$SESSION" <<'PY'
from pathlib import Path
import os
import re
import sys
import tempfile

source_path = Path(sys.argv[1])
progress_path = Path(sys.argv[2])
session = sys.argv[3]

source = source_path.read_text(encoding="utf-8")
progress = progress_path.read_text(encoding="utf-8")

pattern = re.compile(
    r'@Composable\s+'
    r'private fun NodeDetails\(node: Node\)\s*\{.*?\n\}'
    r'(?=\s*\n@Composable\s+private fun SourceCard)',
    re.DOTALL
)

matches = list(pattern.finditer(source))
if len(matches) != 1:
    raise SystemExit(
        f"STOP: NodeDetails function boundary expected 1 match, found {len(matches)}. No files written."
    )

replacement = r'''@Composable
private fun NodeDetails(node: Node) {
    val bounds = node.bounds
    val sources = node.provenance
        .map { it.source.name }
        .distinct()
        .joinToString(" + ")
        .ifBlank { "Không rõ" }

    InfoCard(
        buildString {
            append("Tọa độ: X=${bounds.leftPx}, Y=${bounds.topPx}\n")
            append("Kích thước: W=${bounds.widthPx}, H=${bounds.heightPx} px\n")
            append("Nguồn: $sources")
        }
    )
}'''

source_new = pattern.sub(lambda _: replacement, source, count=1)

progress_target = (
    "- Vùng thông tin chỉ hiển thị tọa độ, kích thước Bounds và nguồn phân tích; "
    "không hiển thị ID hoặc thông tin Provider."
)
if progress.count(progress_target) != 1:
    raise SystemExit(
        "STOP: Progress target description expected exactly once. No files written."
    )

def atomic_write(path: Path, content: str):
    fd, temp_name = tempfile.mkstemp(
        prefix=f".{path.name}.{session}.",
        suffix=".tmp",
        dir=str(path.parent)
    )
    try:
        with os.fdopen(fd, "w", encoding="utf-8", newline="") as stream:
            stream.write(content)
            stream.flush()
            os.fsync(stream.fileno())
        os.replace(temp_name, path)
    except BaseException:
        try:
            os.unlink(temp_name)
        except FileNotFoundError:
            pass
        raise

atomic_write(source_path, source_new)
print("NODE_DETAILS_FUNCTION_REPLACED=PASS")
print("NODE_DETAILS_FIELDS=coordinates,dimensions,source")
print("NODE_ID_PROVIDER_REMOVED=PASS")
print("PROGRESS_TARGET_CONFIRMED=PASS")
PY

cp -p "$0" "$HISTORY_DIR/$SESSION.sh"
cat > "$HISTORY_DIR/$SESSION.md" <<'EOF'
# Node Workspace viewer information correction

- Replaced NodeDetails using function-boundary matching.
- Viewer fields: X, Y, W, H and provenance source.
- Removed Node ID and Provider from viewer information.
- Progress target description confirmed against implementation scope.
- Backup: `~/None/backup/ctrlui/20261229-NODE-WORKSPACE-UX-02-FIX-02/`.
- Debug Build through `ctrlui-build.sh`.
- Device visual acceptance remains pending.
EOF

echo "=== REPORT ==="
echo "MUTATE=PASS"
echo "FILES_TOUCHED:"
printf '%s\n' "$SOURCE_REL" "$PROGRESS_REL" \
  "ctrlui/artifacts/command-history/$SESSION.sh" \
  "ctrlui/artifacts/command-history/$SESSION.md"
echo "BACKUP_FILES:"
find "$SESSION_BACKUP" -maxdepth 1 -type f -print
echo "SOURCE_HASH:"
sha256sum "$SOURCE_FILE"
echo "PROGRESS_HASH:"
sha256sum "$PROGRESS_FILE"

echo "=== DEBUG BUILD ==="
set +e
bash "$SOURCE_ROOT/ctrlui-build.sh" debug 2>&1 | tee "$SESSION_TMP/build.log"
BUILD_EXIT=${PIPESTATUS[0]}
set -e
echo "BUILD_EXIT=$BUILD_EXIT"

APK_PATH="$(sed -n 's/^APK_PATH=//p' "$SESSION_TMP/build.log" | tail -n 1)"
if [ -n "$APK_PATH" ] && [ -f "$APK_PATH" ]; then
  echo "APK_PATH=$APK_PATH"
  sha256sum "$APK_PATH"
else
  echo "APK_ARTIFACT=NOT_FOUND"
fi

echo "=== GIT STATUS ==="
git -C "$GIT_ROOT" status -s
echo "=== GIT DIFF HEAD -- STAT ==="
git -C "$GIT_ROOT" diff HEAD --stat
echo "BUILD_LOG=$SESSION_TMP/build.log"
echo "COMMAND_HISTORY=$HISTORY_DIR/$SESSION.sh"
echo "COMMAND_NOTES=$HISTORY_DIR/$SESSION.md"
__ww_rc=$?
# Cleanup trace/trap
set +x 2>/dev/null || true
exec 10>&- 2>/dev/null || true
trap - DEBUG 2>/dev/null || true
exit "$__ww_rc"
