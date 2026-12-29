#!/data/data/com.termux/files/usr/bin/bash
set -Eeuo pipefail

echo "===== SETUP ====="
SESSION="20261229-WORKSPACE-FIT-VIEWPORT-01"
HOME_REAL="$(realpath "$HOME")"
GIT_ROOT="$(git -C "$HOME_REAL/ten-reepo" rev-parse --show-toplevel)"
GIT_ROOT="$(realpath "$GIT_ROOT")"
SOURCE_ROOT="$(realpath "$GIT_ROOT/ctrlui")"
TMP_DIR="$HOME_REAL/None/tmp/ctrlui/$SESSION"
BACKUP_DIR="$HOME_REAL/None/backup/ctrlui/$SESSION"
HISTORY_DIR="$SOURCE_ROOT/artifacts/command-history"

BUILD_FILE="$SOURCE_ROOT/features/build/src/main/java/dev/bosz/ctrlui/features/build/BuildSourceScreen.kt"
PROGRESS_FILE="$SOURCE_ROOT/Progress.md"

mkdir -p "$TMP_DIR" "$BACKUP_DIR" "$HISTORY_DIR"

printf 'SETUP_STATUS=PASS\n'
printf 'GIT_ROOT=%s\n' "$GIT_ROOT"
printf 'SOURCE_ROOT=%s\n' "$SOURCE_ROOT"
printf 'TMP_DIR=%s\n' "$TMP_DIR"
printf 'BACKUP_DIR=%s\n' "$BACKUP_DIR"

echo "===== MUTATE ====="

cp -p "$BUILD_FILE" "$BACKUP_DIR/BuildSourceScreen.kt.before"
cp -p "$PROGRESS_FILE" "$BACKUP_DIR/Progress.md.before"

python3 - "$BUILD_FILE" "$PROGRESS_FILE" <<'PY'
from pathlib import Path
import os
import sys

build_path = Path(sys.argv[1])
progress_path = Path(sys.argv[2])

source = build_path.read_text(encoding="utf-8")

source = source.replace(
    "import androidx.compose.foundation.layout.Arrangement\n"
    "import androidx.compose.foundation.layout.Column\n",
    "import androidx.compose.foundation.layout.Arrangement\n"
    "import androidx.compose.foundation.layout.Box\n"
    "import androidx.compose.foundation.layout.Column\n",
    1
)

source = source.replace(
    "import androidx.compose.foundation.layout.fillMaxSize\n"
    "import androidx.compose.foundation.layout.fillMaxWidth\n"
    "import androidx.compose.foundation.layout.height\n",
    "import androidx.compose.foundation.layout.fillMaxSize\n"
    "import androidx.compose.foundation.layout.fillMaxWidth\n"
    "import androidx.compose.foundation.layout.height\n"
    "import androidx.compose.foundation.layout.heightIn\n"
    "import androidx.compose.foundation.layout.weight\n",
    1
)

source = source.replace(
    "import androidx.compose.ui.Modifier\n",
    "import androidx.compose.ui.Alignment\n"
    "import androidx.compose.ui.Modifier\n",
    1
)

source = source.replace(
    "                .padding(innerPadding)\n"
    "                .verticalScroll(rememberScrollState())\n"
    "                .padding(horizontal = 20.dp, vertical = 14.dp),",
    "                .padding(innerPadding)\n"
    "                .then(\n"
    "                    if (state.screen == null) {\n"
    "                        Modifier.verticalScroll(rememberScrollState())\n"
    "                    } else {\n"
    "                        Modifier\n"
    "                    }\n"
    "                )\n"
    "                .padding(horizontal = 16.dp, vertical = 8.dp),",
    1
)

source = source.replace(
    "                WorkspaceContent(\n"
    "                    uri =",
    "                WorkspaceContent(\n"
    "                    modifier = Modifier.weight(1f),\n"
    "                    uri =",
    1
)

start_marker = "@Composable\nprivate fun WorkspaceContent("
end_marker = "@Composable\nprivate fun NodeDetails("
start = source.index(start_marker)
end = source.index(end_marker, start)

replacement = r'''@Composable
private fun WorkspaceContent(
    modifier: Modifier = Modifier,
    uri: String,
    screen: Screen,
    selectedNodeId: String?,
    imageWorkspace: @Composable (String, Screen, String?, (String?) -> Unit) -> Unit,
    onSelectNode: (String?) -> Unit,
    onBackToSource: () -> Unit
) {
    var showAllNodes by remember(screen.id) {
        mutableStateOf(false)
    }

    Column(
        modifier = modifier.fillMaxSize(),
        verticalArrangement = Arrangement.spacedBy(8.dp)
    ) {
        Text(
            "${screen.sourceWidthPx} × ${screen.sourceHeightPx} px  ·  ${screen.nodes.size} Node",
            color = Color(0xFFA1AAB8),
            fontSize = 12.sp
        )

        Box(
            modifier = Modifier
                .fillMaxWidth()
                .weight(1f),
            contentAlignment = Alignment.Center
        ) {
            imageWorkspace(uri, screen, selectedNodeId) { nodeId ->
                if (nodeId != null) {
                    showAllNodes = false
                }
                onSelectNode(nodeId)
            }
        }

        Card(
            modifier = Modifier
                .fillMaxWidth()
                .heightIn(max = 220.dp),
            shape = RoundedCornerShape(16.dp),
            colors = CardDefaults.cardColors(
                containerColor = Color(0xFF111720)
            )
        ) {
            Column(Modifier.padding(10.dp)) {
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.SpaceBetween
                ) {
                    Column {
                        Text(
                            "NODE",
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
                        onClick = { showAllNodes = !showAllNodes }
                    ) {
                        Text(
                            if (showAllNodes) "Thu gọn" else "Mở rộng",
                            color = Color(0xFF22D3EE)
                        )
                    }
                }

                when {
                    screen.nodes.isEmpty() -> {
                        Text(
                            "Không nhận diện được văn bản. Ảnh vẫn được giữ làm Screen với danh sách Node rỗng.",
                            color = Color(0xFFA1AAB8),
                            fontSize = 12.sp
                        )
                    }

                    showAllNodes -> {
                        Column(
                            modifier = Modifier
                                .fillMaxWidth()
                                .heightIn(max = 150.dp)
                                .verticalScroll(rememberScrollState())
                        ) {
                            screen.nodes.forEachIndexed { index, node ->
                                OutlinedButton(
                                    onClick = { onSelectNode(node.id.value) },
                                    modifier = Modifier.fillMaxWidth()
                                ) {
                                    Text(
                                        text = buildString {
                                            append("${index + 1}. ")
                                            append(
                                                node.attributes["text"]
                                                    .orEmpty()
                                                    .take(64)
                                            )
                                        }
                                    )
                                }

                                if (selectedNodeId == node.id.value) {
                                    NodeDetails(node)
                                }

                                Spacer(Modifier.height(5.dp))
                            }
                        }
                    }

                    selectedNodeId != null -> {
                        screen.nodes
                            .firstOrNull { it.id.value == selectedNodeId }
                            ?.let { node ->
                                Column(
                                    modifier = Modifier
                                        .fillMaxWidth()
                                        .heightIn(max = 105.dp)
                                        .verticalScroll(rememberScrollState())
                                ) {
                                    NodeDetails(node)
                                }
                            }
                    }
                }
            }
        }

        OutlinedButton(
            onClick = onBackToSource,
            modifier = Modifier.fillMaxWidth()
        ) {
            Text("Quay lại nguồn")
        }
    }
}

'''

source = source[:start] + replacement + source[end:]

def atomic_write(path: Path, content: str):
    temp = path.with_name(path.name + ".atomic-tmp")
    temp.write_text(content, encoding="utf-8")
    os.replace(temp, path)

atomic_write(build_path, source)

progress = progress_path.read_text(encoding="utf-8")
progress = progress.replace(
    "1. Workspace Interaction tranche: đang sửa lỗi biên dịch gesture và đối chiếu lại thay đổi UI trên nền Build Source gốc; chưa nghiệm thu Build/Test hoặc kiểm thử trực quan.",
    "1. Workspace Interaction tranche: gesture compile repair và bố cục viewport vừa màn hình đã được cập nhật trong Source; đang chờ Build/device visual verification. Chưa nghiệm thu tính năng.",
    1
)
atomic_write(progress_path, progress)
PY

cat > "$HISTORY_DIR/$SESSION.md" <<'EOF'
# Workspace Fit Viewport

## Phạm vi
- BuildSourceScreen.kt
- Progress.md

## Thay đổi
- Chỉ giữ vertical scroll cho các trạng thái chưa có Screen.
- Workspace dùng chiều cao khả dụng; Canvas nằm trong vùng co giãn và được căn giữa.
- Giữ nguyên AndroidImageWorkspace, tỷ lệ ảnh, pixel Bounds, zoom/pan và hit-test.
- Node panel mặc định gọn; vùng danh sách chỉ cuộn khi mở rộng.
- Nút quay lại nguồn được neo bên dưới.
- Progress ghi nhận trạng thái chờ kiểm tra trực quan, không đánh dấu PASS.

## Ranh giới
Không sửa Vision, Core, Model, Navigation, dependency hoặc AndroidImageWorkspace.
Không Build, cài APK, commit hay push Cloud.
EOF

cp -p "$CTRLUI_COMMAND_SCRIPT" "$HISTORY_DIR/$SESSION.sh"
chmod 700 "$HISTORY_DIR/$SESSION.sh"

printf 'MUTATE_STATUS=PASS\n'
printf 'MUTATED=%s\n' "$BUILD_FILE"
printf 'MUTATED=%s\n' "$PROGRESS_FILE"
printf 'HISTORY=%s\n' "$HISTORY_DIR/$SESSION.sh"
printf 'HISTORY=%s\n' "$HISTORY_DIR/$SESSION.md"
printf 'BACKUP=%s\n' "$BACKUP_DIR/BuildSourceScreen.kt.before"
printf 'BACKUP=%s\n' "$BACKUP_DIR/Progress.md.before"

echo "===== REPORT ====="
for file in \
    "$BUILD_FILE" \
    "$PROGRESS_FILE" \
    "$HISTORY_DIR/$SESSION.sh" \
    "$HISTORY_DIR/$SESSION.md" \
    "$BACKUP_DIR/BuildSourceScreen.kt.before" \
    "$BACKUP_DIR/Progress.md.before"
do
    sha256sum "$file"
done

printf '\nGIT_STATUS:\n'
git -C "$GIT_ROOT" status -s

printf '\nDIFF_STAT:\n'
git -C "$GIT_ROOT" diff HEAD --stat

printf '\nREPORT_STATUS=COMPLETE\n'
