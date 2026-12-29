# Command History — 20261229-101927-NODE-EDITOR-CRUD-FIX-01

- Session: `20261229-101927-NODE-EDITOR-CRUD-FIX-01`
- Scope: Connect Node CRUD callbacks and editable text/Bounds UI.
- Cloud baseline: th3h3m0i-del/ten-reepo main @ e5aeed58250031cdf79a37e3a2a3d0697a50b007.
- Preserved: BuildSourceState.kt CRUD reducer already synced by Bosz; no rewrite.
- Files changed: BuildSourceScreen.kt, Progress.md, command-history .sh/.md.
- Backup: ~/None/backup/ctrlui/20261229-101927-NODE-EDITOR-CRUD-FIX-01/
- Temp/log: ~/None/tmp/ctrlui/20261229-101927-NODE-EDITOR-CRUD-FIX-01/
- Bounds: source-image pixels; positive size; constrained to source dimensions.
- Update behavior: preserve Node ID and provenance via Node.copy.
- Manual Node: generated NodeId, centered Bounds, empty provenance.
- Status: GENERATED; awaiting Build Orchestrator Unit Test.
- Next: JSON, PNG Full/Crop and Metadata output tranche.

## Original executable command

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

# ==================== SETUP ====================
GIT_ROOT="$(realpath "$HOME/ten-reepo")"
SOURCE_ROOT="$(realpath "$GIT_ROOT/ctrlui")"
SCREEN="$SOURCE_ROOT/features/build/src/main/java/dev/bosz/ctrlui/features/build/BuildSourceScreen.kt"
PROGRESS="$SOURCE_ROOT/Progress.md"
BUILD_SCRIPT="$SOURCE_ROOT/ctrlui-build.sh"
HISTORY_DIR="$SOURCE_ROOT/artifacts/command-history"

STAMP="$(date -u +%Y%m%d-%H%M%S)"
SESSION=""
for NN in $(seq -w 1 99); do
    CANDIDATE="${STAMP}-NODE-EDITOR-CRUD-FIX-${NN}"
    if [[ ! -e "$HISTORY_DIR/$CANDIDATE.sh" && ! -e "$HISTORY_DIR/$CANDIDATE.md" ]]; then
        SESSION="$CANDIDATE"
        break
    fi
done
[[ -n "$SESSION" ]] || { printf 'SETUP_FAIL=NO_UNIQUE_SESSION\n'; exit 20; }

BACKUP_ROOT="$HOME/None/backup/ctrlui/$SESSION"
TMP_ROOT="$HOME/None/tmp/ctrlui/$SESSION"
HISTORY_SH="$HISTORY_DIR/$SESSION.sh"
HISTORY_MD="$HISTORY_DIR/$SESSION.md"

for tool in bash realpath git python cp mkdir date seq sha256sum; do
    command -v "$tool" >/dev/null 2>&1
done

mkdir -p "$BACKUP_ROOT" "$TMP_ROOT" "$HISTORY_DIR"

printf '%s\n' \
    "STATION=SETUP" \
    "SESSION=$SESSION" \
    "GIT_ROOT=$GIT_ROOT" \
    "SOURCE_ROOT=$SOURCE_ROOT" \
    "BACKUP_ROOT=$BACKUP_ROOT" \
    "TMP_ROOT=$TMP_ROOT"

# ==================== MUTATE ====================
cp -p "$SCREEN" "$BACKUP_ROOT/BuildSourceScreen.kt"
cp -p "$PROGRESS" "$BACKUP_ROOT/Progress.md"

python - "$SCREEN" "$PROGRESS" "$SESSION" <<'PY'
from pathlib import Path
import os
import re
import stat
import sys

screen_path = Path(sys.argv[1])
progress_path = Path(sys.argv[2])
session = sys.argv[3]

def replace_once(source, old, new, label):
    count = source.count(old)
    if count != 1:
        raise RuntimeError(f"{label}: expected exactly 1 anchor, found {count}")
    return source.replace(old, new, 1)

def replace_function(source, function_name, replacement, next_function, label):
    pattern = (
        r'@Composable\s+'
        + r'private fun ' + re.escape(function_name) + r'\s*\(.*?'
        + r'(?=\n@Composable\s+private fun ' + re.escape(next_function) + r'\s*\()'
    )
    updated, count = re.subn(pattern, replacement.rstrip() + "\n", source, count=1, flags=re.S)
    if count != 1:
        raise RuntimeError(f"{label}: expected 1 function boundary, found {count}")
    return updated

def atomic_write(path, content):
    temp = path.with_name(path.name + ".tmp." + str(os.getpid()))
    temp.write_text(content)
    if path.exists():
        os.chmod(temp, stat.S_IMODE(path.stat().st_mode))
    os.replace(temp, path)

screen = screen_path.read_text()

# ----- Imports -----
screen = replace_once(
    screen,
    "import androidx.compose.material3.OutlinedButton\n",
    "import androidx.compose.material3.OutlinedButton\nimport androidx.compose.material3.OutlinedTextField\n",
    "import-textfield"
)
screen = replace_once(
    screen,
    "import dev.bosz.ctrlui.core.model.Node\n",
    "import dev.bosz.ctrlui.core.model.Node\nimport dev.bosz.ctrlui.core.model.NodeId\nimport dev.bosz.ctrlui.core.model.Bounds\n",
    "import-node-id-bounds"
)

# ----- Root callbacks: Screen -> reducer -----
screen = replace_once(
    screen,
    '''        onSelectNode = { nodeId ->
            dispatch(BuildSourceEvent.NodeSelected(nodeId))
        }
''',
    '''        onSelectNode = { nodeId ->
            dispatch(BuildSourceEvent.NodeSelected(nodeId))
        },
        onAddNode = {
            val current = state.screen
            if (current != null) {
                val width = minOf(160, current.sourceWidthPx)
                val height = minOf(96, current.sourceHeightPx)
                dispatch(
                    BuildSourceEvent.NodeCreated(
                        Node(
                            id = NodeId(UUID.randomUUID().toString()),
                            bounds = Bounds(
                                leftPx = (current.sourceWidthPx - width) / 2,
                                topPx = (current.sourceHeightPx - height) / 2,
                                widthPx = width,
                                heightPx = height
                            ),
                            attributes = mapOf("text" to ""),
                            provenance = emptyList()
                        )
                    )
                )
            }
        },
        onUpdateNode = { node ->
            dispatch(BuildSourceEvent.NodeUpdated(node))
        },
        onDeleteNode = { nodeId ->
            dispatch(BuildSourceEvent.NodeDeleted(nodeId))
        }
''',
    "root-crud-callbacks"
)

# ----- BuildSourceContent parameters -----
screen = replace_once(
    screen,
    '''    onRetryAnalysis: () -> Unit,
    onSelectNode: (String?) -> Unit
) {
''',
    '''    onRetryAnalysis: () -> Unit,
    onSelectNode: (String?) -> Unit,
    onAddNode: () -> Unit,
    onUpdateNode: (Node) -> Unit,
    onDeleteNode: (String) -> Unit
) {
''',
    "content-crud-parameters"
)

# ----- WorkspaceContent call -----
screen = replace_once(
    screen,
    '''                    onSelectNode = onSelectNode,
                    onBackToSource = onBack
''',
    '''                    onSelectNode = onSelectNode,
                    onBackToSource = onBack,
                    onAddNode = onAddNode,
                    onUpdateNode = onUpdateNode,
                    onDeleteNode = onDeleteNode
''',
    "workspace-crud-forward"
)

# ----- WorkspaceContent parameters -----
screen = replace_once(
    screen,
    '''    onSelectNode: (String?) -> Unit,
    onBackToSource: () -> Unit
) {
''',
    '''    onSelectNode: (String?) -> Unit,
    onBackToSource: () -> Unit,
    onAddNode: () -> Unit,
    onUpdateNode: (Node) -> Unit,
    onDeleteNode: (String) -> Unit
) {
''',
    "workspace-crud-parameters"
)

# ----- Add Node button beside list toggle -----
screen = replace_once(
    screen,
    '''                        TextButton(
                            onClick = {
                                isNodeListExpanded = !isNodeListExpanded
                            }
                        ) {
                            Text(
                                if (isNodeListExpanded) {
                                    "⌃ Thu gọn"
                                } else {
                                    "⌄ Mở danh sách"
                                }
                            )
                        }
''',
    '''                        Row(verticalAlignment = Alignment.CenterVertically) {
                            TextButton(onClick = onAddNode) {
                                Text("+ Node")
                            }
                            TextButton(
                                onClick = {
                                    isNodeListExpanded = !isNodeListExpanded
                                }
                            ) {
                                Text(
                                    if (isNodeListExpanded) {
                                        "⌃ Thu gọn"
                                    } else {
                                        "⌄ Mở danh sách"
                                    }
                                )
                            }
                        }
''',
    "workspace-add-node-button"
)

# ----- Replace read-only viewer call -----
screen = replace_once(
    screen,
    "                            NodeDetails(selectedNode)\n",
    '''                            NodeEditor(
                                node = selectedNode,
                                sourceWidthPx = screen.sourceWidthPx,
                                sourceHeightPx = screen.sourceHeightPx,
                                onSave = onUpdateNode,
                                onDelete = { onDeleteNode(selectedNode.id.value) }
                            )
''',
    "workspace-node-editor-call"
)

# ----- Replace function by declaration boundaries, not escaped body text -----
node_editor = r'''
@Composable
private fun NodeEditor(
    node: Node,
    sourceWidthPx: Int,
    sourceHeightPx: Int,
    onSave: (Node) -> Unit,
    onDelete: () -> Unit
) {
    var text by remember(node.id) {
        mutableStateOf(node.attributes["text"].orEmpty())
    }
    var left by remember(node.id) { mutableStateOf(node.bounds.leftPx.toString()) }
    var top by remember(node.id) { mutableStateOf(node.bounds.topPx.toString()) }
    var width by remember(node.id) { mutableStateOf(node.bounds.widthPx.toString()) }
    var height by remember(node.id) { mutableStateOf(node.bounds.heightPx.toString()) }
    var error by remember(node.id) { mutableStateOf<String?>(null) }

    Text(
        "Node ID: ${node.id.value}",
        color = Color(0xFFA1AAB8),
        fontSize = 10.sp
    )
    OutlinedTextField(
        value = text,
        onValueChange = { text = it },
        label = { Text("Nội dung / text") },
        modifier = Modifier.fillMaxWidth(),
        singleLine = false
    )
    Row(horizontalArrangement = Arrangement.spacedBy(6.dp)) {
        OutlinedTextField(
            value = left,
            onValueChange = { left = it },
            label = { Text("X") },
            modifier = Modifier.weight(1f),
            singleLine = true
        )
        OutlinedTextField(
            value = top,
            onValueChange = { top = it },
            label = { Text("Y") },
            modifier = Modifier.weight(1f),
            singleLine = true
        )
    }
    Row(horizontalArrangement = Arrangement.spacedBy(6.dp)) {
        OutlinedTextField(
            value = width,
            onValueChange = { width = it },
            label = { Text("W") },
            modifier = Modifier.weight(1f),
            singleLine = true
        )
        OutlinedTextField(
            value = height,
            onValueChange = { height = it },
            label = { Text("H") },
            modifier = Modifier.weight(1f),
            singleLine = true
        )
    }
    Text(
        "Bounds dùng pixel ảnh nguồn: $sourceWidthPx × $sourceHeightPx",
        color = Color(0xFFA1AAB8),
        fontSize = 10.sp
    )
    error?.let {
        Text(it, color = MaterialTheme.colorScheme.error, fontSize = 11.sp)
    }
    Row(horizontalArrangement = Arrangement.spacedBy(6.dp)) {
        Button(
            onClick = {
                val x = left.toIntOrNull()
                val y = top.toIntOrNull()
                val w = width.toIntOrNull()
                val h = height.toIntOrNull()
                if (x == null || y == null || w == null || h == null ||
                    x < 0 || y < 0 || w <= 0 || h <= 0 ||
                    x.toLong() + w > sourceWidthPx.toLong() ||
                    y.toLong() + h > sourceHeightPx.toLong()
                ) {
                    error = "Bounds không hợp lệ hoặc vượt khỏi ảnh nguồn."
                } else {
                    error = null
                    onSave(
                        node.copy(
                            bounds = Bounds(
                                leftPx = x,
                                topPx = y,
                                widthPx = w,
                                heightPx = h,
                                rotationDegrees = node.bounds.rotationDegrees
                            ),
                            attributes = node.attributes + ("text" to text)
                        )
                    )
                }
            },
            modifier = Modifier.weight(1f)
        ) {
            Text("Lưu sửa đổi")
        }
        OutlinedButton(
            onClick = onDelete,
            modifier = Modifier.weight(1f)
        ) {
            Text("Xóa Node")
        }
    }
}
'''
screen = replace_function(
    screen,
    "NodeDetails",
    node_editor,
    "SourceCard",
    "replace-node-details-function"
)

atomic_write(screen_path, screen)

# ----- Progress: record the approved design and implementation state -----
progress = progress_path.read_text()

old_status = "- Node Editor thêm/sửa/xóa, chỉnh thuộc tính/Bounds và xuất JSON/PNG/Metadata vẫn chưa triển khai."
new_status = "- Node Editor CRUD và chỉnh thuộc tính/Bounds: đang triển khai; reducer đã được đồng bộ lên Cloud tại commit e5aeed5, UI đang được nối trong tranche này."
if old_status in progress:
    progress = replace_once(progress, old_status, new_status, "progress-node-editor-status")
elif new_status not in progress:
    raise RuntimeError("progress-node-editor-status: neither expected old nor new status exists")

start_marker = "## Tiếp theo\n"
end_marker = "## Hồ sơ liên quan\n"
if progress.count(start_marker) != 1 or progress.count(end_marker) != 1:
    raise RuntimeError("progress-next-section: expected unique section boundaries")

start = progress.index(start_marker)
end = progress.index(end_marker, start)
next_section = f'''## Tiếp theo

- Node Editor design đã được Bosz duyệt; không yêu cầu duyệt lại và không lặp kiểm chứng UX-03/Scaffold đã hoàn tất.
- Tranche hiện tại: nối Node CRUD từ Workspace đến reducer; chỉnh text và Bounds theo pixel ảnh nguồn; giữ Node ID và provenance khi sửa; Node thủ công có provenance rỗng.
- Tranche tiếp theo: JSON, PNG Full/Crop và Metadata; khảo sát cơ chế lưu tệp hiện có trước khi triển khai.
- Sau đầu ra: Build, Unit Test và Device verification cho thay đổi mới; sau đó mới tiếp tục Build Live.
- Không nghiệm thu Build khi thiếu một trong năm tiêu chí tại Sổ neo.

'''
progress = progress[:start] + next_section + progress[end:]

history_line = f"- Node Editor CRUD UI repair: `{session}` (đang chờ Unit Test).\n"
if history_line not in progress:
    anchor = "- Progress/history reconciliation: `20261229-100439-PROGRESS-RECON-01`.\n"
    progress = replace_once(progress, anchor, anchor + history_line, "progress-history-entry")

atomic_write(progress_path, progress)
PY

cp -p "$0" "$HISTORY_SH"
{
    printf '# Command History — %s\n\n' "$SESSION"
    printf '%s\n' \
        "- Session: \`$SESSION\`" \
        "- Scope: Connect Node CRUD callbacks and editable text/Bounds UI." \
        "- Cloud baseline: th3h3m0i-del/ten-reepo main @ e5aeed58250031cdf79a37e3a2a3d0697a50b007." \
        "- Preserved: BuildSourceState.kt CRUD reducer already synced by Bosz; no rewrite." \
        "- Files changed: BuildSourceScreen.kt, Progress.md, command-history .sh/.md." \
        "- Backup: ~/None/backup/ctrlui/$SESSION/" \
        "- Temp/log: ~/None/tmp/ctrlui/$SESSION/" \
        "- Bounds: source-image pixels; positive size; constrained to source dimensions." \
        "- Update behavior: preserve Node ID and provenance via Node.copy." \
        "- Manual Node: generated NodeId, centered Bounds, empty provenance." \
        "- Status: GENERATED; awaiting Build Orchestrator Unit Test." \
        "- Next: JSON, PNG Full/Crop and Metadata output tranche."
    printf '\n## Original executable command\n\n```bash\n'
    cat "$HISTORY_SH"
    printf '\n```\n'
} > "$HISTORY_MD"

printf '%s\n' \
    "STATION=MUTATE" \
    "MUTATE=PASS" \
    "SCREEN_UPDATED=$SCREEN" \
    "PROGRESS_UPDATED=$PROGRESS" \
    "HISTORY_CREATED=$HISTORY_SH,$HISTORY_MD"

# ==================== REPORT ====================
printf '\n========== REPORT ==========\n'
printf 'SESSION=%s\n' "$SESSION"

printf '\n===== BUILD ORCHESTRATOR UNIT TEST =====\n'
set +e
bash "$BUILD_SCRIPT" test > "$TMP_ROOT/build-test.log" 2>&1
TEST_RC=$?
set -e
printf 'BUILD_TEST_EXIT=%s\n' "$TEST_RC"
tail -n 100 "$TMP_ROOT/build-test.log"

printf '\n===== FILES TOUCHED =====\n'
printf '%s\n' "$SCREEN" "$PROGRESS" "$HISTORY_SH" "$HISTORY_MD"

printf '\n===== BACKUPS =====\n'
find "$BACKUP_ROOT" -maxdepth 1 -type f -print

printf '\n===== HASHES =====\n'
sha256sum \
    "$SCREEN" "$PROGRESS" "$HISTORY_SH" "$HISTORY_MD" \
    "$BACKUP_ROOT/BuildSourceScreen.kt" \
    "$BACKUP_ROOT/Progress.md"

printf '\n===== GIT STATUS -S =====\n'
git -C "$GIT_ROOT" status -s

printf '\n===== GIT DIFF HEAD --STAT =====\n'
git -C "$GIT_ROOT" diff HEAD --stat

if [[ "$TEST_RC" -eq 0 ]]; then
    printf '\nSOURCE_MUTATION=PASS\nUNIT_TEST=PASS\n'
else
    printf '\nSOURCE_MUTATION=PASS\nUNIT_TEST=FAIL\n'
fi
printf 'CLOUD_PUSH=NOT_PERFORMED\n'
printf 'DEVICE_VISUAL=NOT_RUN\n'
printf 'SESSION=%s\n' "$SESSION"
__ww_rc=$?
# Cleanup trace/trap
set +x 2>/dev/null || true
exec 10>&- 2>/dev/null || true
trap - DEBUG 2>/dev/null || true
exit "$__ww_rc"

```
