#!/data/data/com.termux/files/usr/bin/bash
set -Eeuo pipefail

# ==================== SETUP ====================
SESSION="20261229-NODE-WORKSPACE-UX-03-FIX-01"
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
mkdir -p "$BACKUP_ROOT" "$TMP_ROOT" "$HISTORY_DIR"

for tool in bash realpath python git cp mkdir sha256sum tee; do
    command -v "$tool" >/dev/null
done

printf '%s\n' \
    "STATION=SETUP" \
    "SESSION=$SESSION" \
    "GIT_ROOT=$GIT_ROOT" \
    "SOURCE_ROOT=$SOURCE_ROOT" \
    "BACKUP_ROOT=$BACKUP_ROOT" \
    "TMP_ROOT=$TMP_ROOT"

# ==================== MUTATE ====================
cp -p "$SOURCE_FILE" "$BACKUP_ROOT/BuildSourceScreen.kt"
cp -p "$PROGRESS_FILE" "$BACKUP_ROOT/Progress.md"

python - "$SOURCE_FILE" "$PROGRESS_FILE" <<'PY'
from pathlib import Path
import os
import sys

source_path = Path(sys.argv[1])
progress_path = Path(sys.argv[2])
source = source_path.read_text()
progress = progress_path.read_text()

start_marker = "@Composable\nprivate fun WorkspaceContent("
end_marker = "@Composable\nprivate fun NodeDetails("
assert source.count(start_marker) == 1, "WorkspaceContent start marker count != 1"
assert source.count(end_marker) == 1, "NodeDetails boundary marker count != 1"

start = source.index(start_marker)
end = source.index(end_marker)
assert start < end, "Composable boundaries are reversed"

workspace = r'''@Composable
private fun WorkspaceContent(
    modifier: Modifier = Modifier,
    uri: String,
    screen: Screen,
    selectedNodeId: String?,
    imageWorkspace: @Composable (String, Screen, String?, (String?) -> Unit) -> Unit,
    onSelectNode: (String?) -> Unit,
    onBackToSource: () -> Unit
) {
    var isNodeListExpanded by remember(screen.id) {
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

    BoxWithConstraints(
        modifier = modifier.fillMaxSize()
    ) {
        val contentHeight = (maxHeight - 36.dp).coerceAtLeast(0.dp)
        val previewHeight = contentHeight * 0.31f
        val nodeHeight = contentHeight * 0.55f
        val outputHeight = contentHeight * 0.14f

        Column(
            modifier = Modifier.fillMaxSize(),
            verticalArrangement = Arrangement.spacedBy(6.dp)
        ) {
            Text(
                "${screen.sourceWidthPx} × ${screen.sourceHeightPx} px  ·  ${screen.nodes.size} Node",
                color = Color(0xFFA1AAB8),
                fontSize = 12.sp
            )

            Box(
                modifier = Modifier
                    .fillMaxWidth()
                    .height(previewHeight)
                    .clip(RoundedCornerShape(14.dp))
                    .background(Color(0xFF090D13)),
                contentAlignment = Alignment.Center
            ) {
                imageWorkspace(uri, screen, selectedNodeId) { nodeId ->
                    onSelectNode(nodeId)
                }
            }

            Card(
                modifier = Modifier
                    .fillMaxWidth()
                    .height(nodeHeight),
                shape = RoundedCornerShape(16.dp),
                colors = CardDefaults.cardColors(
                    containerColor = Color(0xFF111720)
                )
            ) {
                Column(
                    modifier = Modifier
                        .fillMaxSize()
                        .padding(horizontal = 10.dp, vertical = 7.dp)
                ) {
                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        horizontalArrangement = Arrangement.SpaceBetween,
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Column {
                            Text(
                                "NODE WORKSPACE",
                                color = Color(0xFF22C55E),
                                fontSize = 10.sp,
                                fontWeight = FontWeight.SemiBold
                            )
                            Text(
                                "${screen.nodes.size} Node",
                                color = Color(0xFFF8FAFC),
                                fontSize = 15.sp,
                                fontWeight = FontWeight.SemiBold
                            )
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

                    if (isNodeListExpanded) {
                        if (screen.nodes.isEmpty()) {
                            Text(
                                "Chưa có Node để hiển thị. Ảnh nguồn vẫn được giữ làm Screen.",
                                color = Color(0xFFA1AAB8),
                                fontSize = 12.sp
                            )
                        } else {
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

                    Spacer(
                        modifier = Modifier
                            .fillMaxWidth()
                            .height(1.dp)
                            .background(Color(0xFF34404D))
                    )

                    Column(
                        modifier = Modifier
                            .fillMaxWidth()
                            .weight(if (isNodeListExpanded) 0.58f else 1f)
                            .verticalScroll(rememberScrollState())
                    ) {
                        Text(
                            "THÔNG TIN NODE",
                            color = Color(0xFF22D3EE),
                            fontSize = 10.sp,
                            fontWeight = FontWeight.SemiBold
                        )

                        if (selectedNode == null) {
                            Text(
                                "Chọn một Node từ ảnh hoặc danh sách để xem tọa độ và nguồn.",
                                color = Color(0xFFA1AAB8),
                                fontSize = 12.sp
                            )
                        } else {
                            NodeDetails(selectedNode)
                        }
                    }
                }
            }

            Card(
                modifier = Modifier
                    .fillMaxWidth()
                    .height(outputHeight),
                shape = RoundedCornerShape(14.dp),
                colors = CardDefaults.cardColors(
                    containerColor = Color(0xFF111720)
                )
            ) {
                Column(
                    modifier = Modifier
                        .fillMaxSize()
                        .padding(horizontal = 8.dp, vertical = 4.dp),
                    verticalArrangement = Arrangement.Center
                ) {
                    Text(
                        "OUTPUT · CHƯA TRIỂN KHAI",
                        color = Color(0xFF22C55E),
                        fontSize = 9.sp,
                        fontWeight = FontWeight.SemiBold
                    )

                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        horizontalArrangement = Arrangement.spacedBy(5.dp)
                    ) {
                        OutlinedButton(
                            onClick = {},
                            enabled = false,
                            modifier = Modifier.weight(1f)
                        ) {
                            Text("JSON", fontSize = 10.sp)
                        }
                        OutlinedButton(
                            onClick = {},
                            enabled = false,
                            modifier = Modifier.weight(1f)
                        ) {
                            Text("PNG", fontSize = 10.sp)
                        }
                        OutlinedButton(
                            onClick = {},
                            enabled = false,
                            modifier = Modifier.weight(1f)
                        ) {
                            Text("Metadata", fontSize = 10.sp)
                        }
                    }
                }
            }
        }
    }
}

'''

source = source[:start] + workspace + source[end:]

old = (
    "  - Debug Build của tranche tương tác đang được thực hiện; kiểm tra trực quan trên thiết bị vẫn còn."
)
new = (
    "  - Lần Debug Build đầu của tranche UX-03 thất bại do bản vá WorkspaceContent thiếu cấu trúc Compose; "
    "lỗi thuộc phạm vi bản vá, không dùng APK cũ thay thế. FIX-01 thay nguyên composable theo ranh giới khai báo; "
    "chờ kết quả Build mới và kiểm tra trực quan trên thiết bị."
)
assert progress.count(old) == 1, "Progress status anchor mismatch"
progress = progress.replace(old, new)

def atomic_write(path: Path, content: str, suffix: str) -> None:
    temp = path.with_name(path.name + suffix + ".staging")
    temp.write_text(content)
    os.replace(temp, path)

atomic_write(source_path, source, ".ux03-fix01")
atomic_write(progress_path, progress, ".ux03-fix01")
PY

HISTORY_SH="$HISTORY_DIR/20261229-NODE-WORKSPACE-UX-03-FIX-01.sh"
HISTORY_MD="$HISTORY_DIR/20261229-NODE-WORKSPACE-UX-03-FIX-01.md"
cp -p "$SCRIPT_PATH" "$HISTORY_SH"
python - "$HISTORY_MD" <<'PY'
from pathlib import Path
import os
import sys

target = Path(sys.argv[1])
content = """# Command History — NODE-WORKSPACE-UX-03-FIX-01

- Session: `20261229-NODE-WORKSPACE-UX-03-FIX-01`
- Cloud baseline: `b1f390dc54f18018ba5381713611b6f4c052f661`
- Cause: previous broad regex replacement damaged the `WorkspaceContent()` composable structure.
- Repair: replace the entire composable between exact declaration markers; keep `NodeDetails()` and `PreparationContent()` outside the replacement range.
- Behavior retained: collapsed by default, selected Node only, image tap does not expand, expanded LazyColumn animates to selected index.
- Backup: `~/None/backup/ctrlui/20261229-NODE-WORKSPACE-UX-03-FIX-01/`
- Status: awaiting Debug Build output.
"""
temp = target.with_name(target.name + ".staging")
temp.write_text(content)
os.replace(temp, target)
PY

printf '%s\n' \
    "MUTATE=PASS" \
    "WORKSPACE_COMPOSABLE=REPLACED_BY_EXACT_DECLARATION_BOUNDARIES" \
    "NODE_DETAILS_AND_PREPARATION_CONTENT=OUTSIDE_REPLACEMENT" \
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
    [ ! -f "$file" ] || sha256sum "$file"
done

git -C "$GIT_ROOT" status -s
git -C "$GIT_ROOT" diff HEAD --stat
printf '%s\n' "SESSION=$SESSION" "BUILD_EXIT=$BUILD_EXIT"
