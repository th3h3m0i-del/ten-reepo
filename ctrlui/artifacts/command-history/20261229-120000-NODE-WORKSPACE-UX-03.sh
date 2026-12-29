#!/data/data/com.termux/files/usr/bin/bash
set -Eeuo pipefail

# ==================== SETUP ====================
SESSION="20261229-NODE-WORKSPACE-UX-03"
SCRIPT_PATH="$(realpath "${BASH_SOURCE[0]}")"
GIT_ROOT="$(realpath "$HOME/ten-reepo")"
SOURCE_ROOT="$(realpath "$GIT_ROOT/ctrlui")"
BACKUP_ROOT="$HOME/None/backup/ctrlui/$SESSION"
TMP_ROOT="$HOME/None/tmp/ctrlui/$SESSION"
SOURCE_REL="ctrlui/features/build/src/main/java/dev/bosz/ctrlui/features/build/BuildSourceScreen.kt"
PROGRESS_REL="ctrlui/Progress.md"
SOURCE_FILE="$GIT_ROOT/$SOURCE_REL"
PROGRESS_FILE="$GIT_ROOT/$PROGRESS_REL"
HISTORY_DIR="$SOURCE_ROOT/artifacts/command-history"
RUNTIME_DIR="$SOURCE_ROOT/artifacts/runtime-evidence"
mkdir -p "$BACKUP_ROOT" "$TMP_ROOT" "$HISTORY_DIR" "$RUNTIME_DIR"

for tool in bash realpath python git cp mkdir sha256sum tee; do
    command -v "$tool" >/dev/null
done

printf '%s\n' "STATION=SETUP" \
    "SESSION=$SESSION" \
    "GIT_ROOT=$GIT_ROOT" \
    "SOURCE_ROOT=$SOURCE_ROOT" \
    "SCRIPT_PATH=$SCRIPT_PATH" \
    "BACKUP_ROOT=$BACKUP_ROOT" \
    "TMP_ROOT=$TMP_ROOT"

# ==================== MUTATE ====================
cp -p "$SOURCE_FILE" "$BACKUP_ROOT/BuildSourceScreen.kt"
cp -p "$PROGRESS_FILE" "$BACKUP_ROOT/Progress.md"

python - "$SOURCE_FILE" "$PROGRESS_FILE" "$TMP_ROOT" <<'PY'
from pathlib import Path
import os
import re
import sys

source_path = Path(sys.argv[1])
progress_path = Path(sys.argv[2])
tmp_root = Path(sys.argv[3])

source = source_path.read_text()
progress = progress_path.read_text()

source = source.replace(
    "import androidx.compose.foundation.verticalScroll\n",
    "import androidx.compose.foundation.verticalScroll\n"
    "import androidx.compose.foundation.lazy.LazyColumn\n"
    "import androidx.compose.foundation.lazy.itemsIndexed\n"
    "import androidx.compose.foundation.lazy.rememberLazyListState\n"
)
source = source.replace(
    "import androidx.compose.runtime.Composable\n",
    "import androidx.compose.runtime.Composable\n"
    "import androidx.compose.runtime.LaunchedEffect\n"
)
source = source.replace(
    """    var isNodeListExpanded by remember(screen.id) {
        mutableStateOf(true)
    }
""",
    """    var isNodeListExpanded by remember(screen.id) {
        mutableStateOf(false)
    }
    val nodeListState = rememberLazyListState()
    val selectedNode = screen.nodes.firstOrNull {
        it.id.value == selectedNodeId
    }
    val selectedNodeIndex = screen.nodes.indexOfFirst {
        it.id.value == selectedNodeId
    }

    LaunchedEffect(isNodeListExpanded, selectedNodeIndex) {
        if (isNodeListExpanded && selectedNodeIndex >= 0) {
            nodeListState.animateScrollToItem(selectedNodeIndex)
        }
    }
"""
)
source = source.replace(
    """                imageWorkspace(uri, screen, selectedNodeId) { nodeId ->
                    if (nodeId != null) {
                        isNodeListExpanded = true
                    }
                    onSelectNode(nodeId)
                }
""",
    """                imageWorkspace(uri, screen, selectedNodeId) { nodeId ->
                    onSelectNode(nodeId)
                }
"""
)

replacement = """                    if (isNodeListExpanded) {
                        LazyColumn(
                            state = nodeListState,
                            modifier = Modifier
                                .fillMaxWidth()
                                .weight(0.42f)
                        ) {
                            itemsIndexed(
                                items = screen.nodes,
                                key = { _, node -> node.id.value }
                            ) { index, node ->
                                val isSelected = node.id.value == selectedNodeId
                                OutlinedButton(
                                    onClick = {
                                        onSelectNode(node.id.value)
                                    },
                                    modifier = Modifier.fillMaxWidth(),
                                    border = BorderStroke(
                                        1.dp,
                                        if (isSelected) {
                                            Color(0xFF22C55E)
                                        } else {
                                            Color(0xFF34404D)
                                        }
                                    ),
                                    colors = ButtonDefaults.outlinedButtonColors(
                                        containerColor = if (isSelected) {
                                            Color(0xFF173326)
                                        } else {
                                            Color(0xFF111720)
                                        },
                                        contentColor = if (isSelected) {
                                            Color(0xFF86EFAC)
                                        } else {
                                            Color(0xFFE2E8F0)
                                        }
                                    )
                                ) {
                                    Text(
                                        text = buildString {
                                            append("${index + 1}. ")
                                            append(
                                                node.attributes["text"]
                                                    .orEmpty()
                                                    .ifBlank { "Node chưa có nội dung" }
                                                    .take(64)
                                            )
                                        },
                                        fontWeight = if (isSelected) {
                                            FontWeight.Bold
                                        } else {
                                            FontWeight.Medium
                                        }
                                    )
                                }
                            }
                        }
                    } else {
                        if (selectedNode == null) {
                            Text(
                                "Chưa chọn Node. Chạm một Node trên ảnh để xem Node hiện hành.",
                                color = Color(0xFFA1AAB8),
                                fontSize = 12.sp
                            )
                        } else {
                            OutlinedButton(
                                onClick = {
                                    isNodeListExpanded = true
                                },
                                modifier = Modifier.fillMaxWidth(),
                                border = BorderStroke(1.dp, Color(0xFF22C55E)),
                                colors = ButtonDefaults.outlinedButtonColors(
                                    containerColor = Color(0xFF173326),
                                    contentColor = Color(0xFF86EFAC)
                                )
                            ) {
                                Text(
                                    text = buildString {
                                        append("${selectedNodeIndex + 1}. ")
                                        append(
                                            selectedNode.attributes["text"]
                                                .orEmpty()
                                                .ifBlank { "Node chưa có nội dung" }
                                                .take(64)
                                        )
                                    },
                                    fontWeight = FontWeight.Bold
                                )
                            }
                        }
                    }

"""
pattern = re.compile(
    r"                    if \(isNodeListExpanded\) \{.*?"
    r"(?=                    Spacer\(\n                        modifier = Modifier\n"
    r"                            \.fillMaxWidth\(\)\n"
    r"                            \.height\(1\.dp\))",
    re.S
)
source = pattern.sub(replacement, source, count=1)

source = source.replace(
    """                        val selectedNode = screen.nodes.firstOrNull {
                            it.id.value == selectedNodeId
                        }

""",
    ""
)

progress = progress.replace(
    "- Workspace tranche 2: nối Vision vào Build Source, hiển thị ảnh nguồn và overlay Bounds, danh sách/chọn Node, loading/error/retry.",
    "- Workspace tranche 2: nối Vision vào Build Source, hiển thị ảnh nguồn và overlay Bounds, danh sách/chọn Node, loading/error/retry."
)
progress = progress.replace(
    "- Workspace Editor Scaffold — hoàn thiện bố cục nền; đang tinh chỉnh tương tác Node Workspace:\n"
    "  - Image Preview giữ aspect ratio, fit-center và vùng hiển thị độc lập.\n"
    "  - Danh sách Node có trạng thái chọn trực quan; chạm Node trên ảnh tự mở danh sách và đồng bộ lựa chọn.\n"
    "  - Danh sách hỗ trợ collapse/expand; khi thu gọn vẫn giữ Node đang chọn và vùng thông tin.\n"
    "  - Vùng thông tin chỉ hiển thị tọa độ, kích thước Bounds và nguồn phân tích; không hiển thị ID hoặc thông tin Provider.\n"
    "  - Output JSON/PNG/Metadata và Node CRUD vẫn chưa triển khai; không giả lập hành động.\n"
    "  - Debug Build của tranche tương tác đang được thực hiện; kiểm tra trực quan trên thiết bị vẫn còn.",
    "- Workspace Editor Scaffold — đang hoàn thiện tương tác Node Workspace:\n"
    "  - Image Preview giữ aspect ratio, fit-center và vùng hiển thị độc lập.\n"
    "  - Node Workspace mặc định thu gọn; chỉ hiển thị Node đang chọn, hoặc hướng dẫn chọn Node khi chưa có lựa chọn.\n"
    "  - Chạm Node trên ảnh chỉ cập nhật lựa chọn hiện hành, không tự mở danh sách.\n"
    "  - Khi mở danh sách, tự cuộn đến Node đang chọn; khi lựa chọn thay đổi trong trạng thái mở, danh sách tiếp tục cuộn đồng bộ.\n"
    "  - Chọn Node trong danh sách đồng bộ với BBox và vùng thông tin; thu gọn trở lại chỉ hiển thị Node hiện hành.\n"
    "  - Vùng thông tin chỉ hiển thị tọa độ, kích thước Bounds và nguồn phân tích; không hiển thị ID hoặc thông tin Provider.\n"
    "  - Output JSON/PNG/Metadata và Node CRUD vẫn chưa triển khai; không giả lập hành động.\n"
    "  - Debug Build của tranche tương tác đang được thực hiện; kiểm tra trực quan trên thiết bị vẫn còn."
)
progress = progress.replace(
    "1. Build/device visual verification cho Workspace Editor Scaffold; kiểm tra ảnh, BBox, hit-test, zoom/pan và phân vùng trên màn hình thật.",
    "1. Build/device visual verification cho Node Workspace mới; kiểm tra trạng thái thu gọn mặc định, Node hiện hành, cuộn đến Node được chọn, BBox, hit-test, zoom/pan và phân vùng trên màn hình thật."
)
progress = progress.replace(
    "- Node Workspace selection/collapse and viewer-info refinement: `20261229-NODE-WORKSPACE-UX-02`.",
    "- Node Workspace selection/collapse and viewer-info refinement: `20261229-NODE-WORKSPACE-UX-02`.\n"
    "- Node Workspace collapsed-current-node and synchronized list scrolling: `20261229-NODE-WORKSPACE-UX-03`."
)

def atomic_write(path: Path, content: str, tag: str) -> None:
    temp = path.with_name(path.name + f".{tag}.staging")
    temp.write_text(content)
    os.replace(temp, path)

atomic_write(source_path, source, "node-workspace-ux-03")
atomic_write(progress_path, progress, "node-workspace-ux-03")
PY

HISTORY_SH="$HISTORY_DIR/20261229-120000-NODE-WORKSPACE-UX-03.sh"
HISTORY_MD="$HISTORY_DIR/20261229-120000-NODE-WORKSPACE-UX-03.md"
cp -p "$SCRIPT_PATH" "$HISTORY_SH"
python - "$SCRIPT_PATH" "$HISTORY_MD" <<'PY'
from pathlib import Path
import os
import sys

script = Path(sys.argv[1]).read_text()
target = Path(sys.argv[2])
body = (
    "# Command History — NODE-WORKSPACE-UX-03\n\n"
    "- Session: `20261229-NODE-WORKSPACE-UX-03`\n"
    "- Timestamp: `2026-12-29`\n"
    "- Scope: approved collapsed-current-node Workspace behavior and synchronized selected-row scrolling.\n"
    "- Baseline Cloud: `th3h3m0i-del/ten-reepo`, `main`, "
    "`26bcfd040257edd83d07575a9ec7b33fcc27d651`.\n"
    "- Files: `BuildSourceScreen.kt`, `Progress.md`, command-history `.sh` and `.md`.\n"
    "- Backup: `~/None/backup/ctrlui/20261229-NODE-WORKSPACE-UX-03/`.\n"
    "- Temp/log: `~/None/tmp/ctrlui/20261229-NODE-WORKSPACE-UX-03/`.\n"
    "- Status: `GENERATED` until Bosz returns execution output.\n\n"
    "## Exact executable script\n\n```bash\n" + script + "\n```\n"
)
temp = target.with_name(target.name + ".staging")
temp.write_text(body)
os.replace(temp, target)
PY

printf '%s\n' \
    "MUTATE=PASS" \
    "SOURCE_PATCH=written atomically" \
    "PROGRESS_PATCH=written atomically" \
    "COMMAND_HISTORY=$HISTORY_SH,$HISTORY_MD"

# ==================== REPORT ====================
BUILD_LOG="$TMP_ROOT/build-debug.log"
BUILD_EXIT=0
bash "$SOURCE_ROOT/ctrlui-build.sh" debug 2>&1 | tee "$BUILD_LOG" || BUILD_EXIT=$?

APK_PATH="$(sed -n 's/^APK_PATH=//p' "$BUILD_LOG" | tail -n 1)"
printf '%s\n' \
    "STATION=REPORT" \
    "BUILD_EXIT=$BUILD_EXIT" \
    "APK_PATH=${APK_PATH:-UNKNOWN}" \
    "BACKUP_SOURCE=$BACKUP_ROOT/BuildSourceScreen.kt" \
    "BACKUP_PROGRESS=$BACKUP_ROOT/Progress.md"

for file in \
    "$SOURCE_FILE" \
    "$PROGRESS_FILE" \
    "$HISTORY_SH" \
    "$HISTORY_MD" \
    "$BUILD_LOG"; do
    if [ -f "$file" ]; then
        sha256sum "$file"
    fi
done

git -C "$GIT_ROOT" status -s
git -C "$GIT_ROOT" diff HEAD --stat

printf '%s\n' "SESSION=$SESSION" "BUILD_EXIT=$BUILD_EXIT"
