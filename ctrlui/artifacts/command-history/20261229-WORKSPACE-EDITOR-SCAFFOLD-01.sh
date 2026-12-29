#!/data/data/com.termux/files/usr/bin/bash
set -uo pipefail

SESSION="20261229-WORKSPACE-EDITOR-SCAFFOLD-01"
GIT_ROOT="$(realpath "$HOME/ten-reepo")"
SOURCE_ROOT="$(realpath "$GIT_ROOT/ctrlui")"
TMP_ROOT="$HOME/None/tmp/ctrlui/$SESSION"
BACKUP_ROOT="$HOME/None/backup/ctrlui/$SESSION"
HISTORY_ROOT="$SOURCE_ROOT/artifacts/command-history"

BUILD_SOURCE="$SOURCE_ROOT/features/build/src/main/java/dev/bosz/ctrlui/features/build/BuildSourceScreen.kt"
IMAGE_WORKSPACE="$SOURCE_ROOT/platform/android/src/main/java/dev/bosz/ctrlui/platform/android/media/AndroidImageWorkspace.kt"
PROGRESS="$SOURCE_ROOT/Progress.md"

mkdir -p "$TMP_ROOT" "$BACKUP_ROOT" "$HISTORY_ROOT"

echo "=== SETUP ==="
printf 'GIT_ROOT=%s\nSOURCE_ROOT=%s\n' "$GIT_ROOT" "$SOURCE_ROOT"
printf 'BACKUP_ROOT=%s\nTMP_ROOT=%s\n' "$BACKUP_ROOT" "$TMP_ROOT"

for tool in python3 sha256sum git realpath; do
    command -v "$tool" || exit 20
done

printf 'SOURCE_ROOT_REALPATH=%s\n' "$(realpath "$SOURCE_ROOT")"
printf 'GIT_ROOT_REALPATH=%s\n' "$(realpath "$GIT_ROOT")"

echo "=== MUTATE ==="

cp -p "$BUILD_SOURCE" "$BACKUP_ROOT/BuildSourceScreen.kt.before"
cp -p "$IMAGE_WORKSPACE" "$BACKUP_ROOT/AndroidImageWorkspace.kt.before"
cp -p "$PROGRESS" "$BACKUP_ROOT/Progress.md.before"

python3 - "$BUILD_SOURCE" "$IMAGE_WORKSPACE" "$PROGRESS" <<'PY'
import os
import sys
from pathlib import Path

build_path = Path(sys.argv[1])
image_path = Path(sys.argv[2])
progress_path = Path(sys.argv[3])

build = build_path.read_text()
start_marker = "@Composable\nprivate fun WorkspaceContent("
end_marker = "@Composable\nprivate fun NodeDetails("
start = build.find(start_marker)
end = build.find(end_marker, start)

if start < 0 or end < 0:
    raise SystemExit("WorkspaceContent replacement boundary not found")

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
    var showAllNodes by remember(screen.id) {
        mutableStateOf(false)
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
                    if (nodeId != null) {
                        showAllNodes = false
                    }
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
                            onClick = {},
                            enabled = false
                        ) {
                            Text("＋ Thêm Node")
                        }
                    }

                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        horizontalArrangement = Arrangement.spacedBy(8.dp)
                    ) {
                        TextButton(
                            onClick = { showAllNodes = true },
                            enabled = !showAllNodes
                        ) {
                            Text("Danh sách")
                        }
                        TextButton(
                            onClick = {},
                            enabled = false
                        ) {
                            Text("Chỉnh sửa · sắp có")
                        }
                    }

                    Column(
                        modifier = Modifier
                            .fillMaxWidth()
                            .weight(0.42f)
                            .verticalScroll(rememberScrollState())
                    ) {
                        when {
                            screen.nodes.isEmpty() -> {
                                Text(
                                    "Chưa có Node để hiển thị. Ảnh nguồn vẫn được giữ làm Screen.",
                                    color = Color(0xFFA1AAB8),
                                    fontSize = 12.sp
                                )
                            }

                            else -> {
                                screen.nodes.forEachIndexed { index, node ->
                                    OutlinedButton(
                                        onClick = {
                                            showAllNodes = true
                                            onSelectNode(node.id.value)
                                        },
                                        modifier = Modifier.fillMaxWidth()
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
                                            }
                                        )
                                    }
                                }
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
                            .weight(0.58f)
                            .verticalScroll(rememberScrollState())
                    ) {
                        Text(
                            "NODE EDITOR",
                            color = Color(0xFF22D3EE),
                            fontSize = 10.sp,
                            fontWeight = FontWeight.SemiBold
                        )

                        val selectedNode = screen.nodes.firstOrNull {
                            it.id.value == selectedNodeId
                        }

                        if (selectedNode == null) {
                            Text(
                                "Chọn một Node từ ảnh hoặc danh sách để xem dữ liệu tại đây.",
                                color = Color(0xFFA1AAB8),
                                fontSize = 12.sp
                            )
                        } else {
                            NodeDetails(selectedNode)
                            Text(
                                "Trường chỉnh sửa thuộc tính, Bounds và thao tác lưu/xóa sẽ được triển khai trong tranche Node Editor.",
                                color = Color(0xFFA1AAB8),
                                fontSize = 11.sp
                            )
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
build = build[:start] + workspace + build[end:]

required_imports = [
    "import androidx.compose.foundation.background",
    "import androidx.compose.foundation.layout.BoxWithConstraints",
    "import androidx.compose.ui.draw.clip",
]
for item in required_imports:
    if item not in build:
        anchor = "import androidx.compose.foundation.rememberScrollState"
        pos = build.find(anchor)
        if pos < 0:
            raise SystemExit(f"Import insertion anchor missing: {anchor}")
        build = build[:pos] + item + "\n" + build[pos:]

image = r'''package dev.bosz.ctrlui.platform.android.media

import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.net.Uri
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.gestures.detectTapGestures
import androidx.compose.foundation.gestures.rememberTransformableState
import androidx.compose.foundation.gestures.transformable
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableFloatStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.produceState
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.asImageBitmap
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.layout.onSizeChanged
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.unit.IntSize
import androidx.compose.ui.unit.dp
import dev.bosz.ctrlui.core.model.Screen
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import kotlin.math.max
import kotlin.math.min

@Composable
fun AndroidImageWorkspace(
    uri: String,
    screen: Screen,
    selectedNodeId: String?,
    onSelectNode: (String?) -> Unit
) {
    val resolver = LocalContext.current.contentResolver

    val bitmap by produceState<Bitmap?>(
        initialValue = null,
        key1 = uri
    ) {
        value = withContext(Dispatchers.IO) {
            try {
                val parsed = Uri.parse(uri)
                val bounds = BitmapFactory.Options().apply {
                    inJustDecodeBounds = true
                }

                resolver.openInputStream(parsed)?.use {
                    BitmapFactory.decodeStream(it, null, bounds)
                }

                if (bounds.outWidth <= 0 || bounds.outHeight <= 0) {
                    null
                } else {
                    var sample = 1
                    while (
                        bounds.outWidth / sample > 2048 ||
                        bounds.outHeight / sample > 2048
                    ) {
                        sample *= 2
                    }

                    val options = BitmapFactory.Options().apply {
                        inSampleSize = sample
                        inPreferredConfig = Bitmap.Config.ARGB_8888
                    }

                    resolver.openInputStream(parsed)?.use {
                        BitmapFactory.decodeStream(it, null, options)
                    }
                }
            } catch (_: Exception) {
                null
            }
        }
    }

    var zoom by remember(uri, screen.id) {
        mutableFloatStateOf(1f)
    }
    var pan by remember(uri, screen.id) {
        mutableStateOf(Offset.Zero)
    }
    var viewportSize by remember(uri, screen.id) {
        mutableStateOf(IntSize.Zero)
    }

    val transformState = rememberTransformableState {
        zoomChange,
        panChange,
        _ ->

        val width = viewportSize.width.toFloat()
        val height = viewportSize.height.toFloat()
        if (width > 0f && height > 0f) {
            val fitScale = min(
                width / screen.sourceWidthPx.toFloat(),
                height / screen.sourceHeightPx.toFloat()
            )
            val newZoom = (zoom * zoomChange).coerceIn(1f, 8f)
            val imageWidth = screen.sourceWidthPx * fitScale * newZoom
            val imageHeight = screen.sourceHeightPx * fitScale * newZoom

            val maxPanX = max(0f, (imageWidth - width) / 2f)
            val maxPanY = max(0f, (imageHeight - height) / 2f)
            val nextPan = pan + panChange

            zoom = newZoom
            pan = Offset(
                x = nextPan.x.coerceIn(-maxPanX, maxPanX),
                y = nextPan.y.coerceIn(-maxPanY, maxPanY)
            )
        }
    }

    Canvas(
        modifier = Modifier
            .fillMaxSize()
            .onSizeChanged { viewportSize = it }
            .transformable(state = transformState)
            .pointerInput(screen, selectedNodeId, zoom, pan, viewportSize) {
                detectTapGestures { point ->
                    val width = size.width.toFloat()
                    val height = size.height.toFloat()

                    if (
                        width <= 0f ||
                        height <= 0f ||
                        screen.sourceWidthPx <= 0 ||
                        screen.sourceHeightPx <= 0
                    ) {
                        onSelectNode(null)
                    } else {
                        val fitScale = min(
                            width / screen.sourceWidthPx.toFloat(),
                            height / screen.sourceHeightPx.toFloat()
                        )
                        val imageWidth =
                            screen.sourceWidthPx * fitScale * zoom
                        val imageHeight =
                            screen.sourceHeightPx * fitScale * zoom
                        val imageLeft =
                            (width - imageWidth) / 2f + pan.x
                        val imageTop =
                            (height - imageHeight) / 2f + pan.y

                        val localX = point.x - imageLeft
                        val localY = point.y - imageTop

                        if (
                            localX < 0f ||
                            localY < 0f ||
                            localX > imageWidth ||
                            localY > imageHeight
                        ) {
                            onSelectNode(null)
                        } else {
                            val sourceX = localX / (fitScale * zoom)
                            val sourceY = localY / (fitScale * zoom)

                            val hit = screen.nodes.lastOrNull { node ->
                                val bounds = node.bounds
                                sourceX >= bounds.leftPx &&
                                    sourceX <= bounds.leftPx + bounds.widthPx &&
                                    sourceY >= bounds.topPx &&
                                    sourceY <= bounds.topPx + bounds.heightPx
                            }

                            onSelectNode(hit?.id?.value)
                        }
                    }
                }
            }
    ) {
        val width = size.width
        val height = size.height

        if (
            width > 0f &&
            height > 0f &&
            screen.sourceWidthPx > 0 &&
            screen.sourceHeightPx > 0
        ) {
            val fitScale = min(
                width / screen.sourceWidthPx.toFloat(),
                height / screen.sourceHeightPx.toFloat()
            )
            val imageWidth = screen.sourceWidthPx * fitScale * zoom
            val imageHeight = screen.sourceHeightPx * fitScale * zoom
            val imageLeft = (width - imageWidth) / 2f + pan.x
            val imageTop = (height - imageHeight) / 2f + pan.y

            bitmap?.let {
                drawImage(
                    image = it.asImageBitmap(),
                    dstOffset = androidx.compose.ui.unit.IntOffset(
                        imageLeft.toInt(),
                        imageTop.toInt()
                    ),
                    dstSize = IntSize(
                        imageWidth.toInt().coerceAtLeast(1),
                        imageHeight.toInt().coerceAtLeast(1)
                    )
                )
            }

            val scale = fitScale * zoom

            screen.nodes
                .filterNot { it.id.value == selectedNodeId }
                .forEach { node ->
                    val bounds = node.bounds

                    drawRect(
                        color = Color(0xFF22D3EE),
                        topLeft = Offset(
                            imageLeft + bounds.leftPx * scale,
                            imageTop + bounds.topPx * scale
                        ),
                        size = Size(
                            bounds.widthPx * scale,
                            bounds.heightPx * scale
                        ),
                        style = Stroke(width = 1.5.dp.toPx())
                    )
                }

            screen.nodes
                .firstOrNull { it.id.value == selectedNodeId }
                ?.let { node ->
                    val bounds = node.bounds
                    val topLeft = Offset(
                        imageLeft + bounds.leftPx * scale,
                        imageTop + bounds.topPx * scale
                    )
                    val boundsSize = Size(
                        bounds.widthPx * scale,
                        bounds.heightPx * scale
                    )

                    drawRect(
                        color = Color(0xFFFFB547).copy(alpha = 0.16f),
                        topLeft = topLeft,
                        size = boundsSize
                    )
                    drawRect(
                        color = Color(0xFFFFB547),
                        topLeft = topLeft,
                        size = boundsSize,
                        style = Stroke(width = 3.dp.toPx())
                    )
                }
        }
    }
}
'''

progress = progress_path.read_text()
section_start = progress.find("## Tiếp theo")
section_end = progress.find("## Hồ sơ liên quan", section_start)
if section_start < 0 or section_end < 0:
    raise SystemExit("Progress section boundary not found")

new_section = '''## Tiếp theo

- Workspace Editor Scaffold — Source đã được tái cấu trúc theo bố cục đã duyệt:
  - Image Preview giới hạn trong vùng riêng, giữ aspect ratio và dùng phép fit-center.
  - Node Workspace chia vùng danh sách và vùng Node Editor; Editor hiện chỉ hiển thị dữ liệu Node đọc được.
  - Vùng Output dành sẵn cho JSON, PNG và Metadata; các hành động chưa triển khai đang disabled, không giả lập kết quả.
  - Node CRUD, chỉnh thuộc tính/Bounds và Output thực tế vẫn là các tranche tiếp theo.
  - Build debug đang chờ kết quả từ command session; chưa nghiệm thu trực quan hoặc tính năng.
- Tiếp theo:
  1. Build/device visual verification cho Workspace Editor Scaffold; kiểm tra ảnh, BBox, hit-test, zoom/pan và phân vùng trên màn hình thật.
  2. Triển khai Node Editor: thêm/sửa/xóa Node, chỉnh thuộc tính và Bounds theo pixel nguồn.
  3. Hoàn thiện dữ liệu đầu ra Screen/Node, provenance, confidence, JSON, PNG Full/Crop và Metadata.
  4. Kiểm thử Build ảnh tĩnh trên thiết bị, sửa lỗi theo runtime evidence.
  5. Khảo sát và thiết kế Build Live: target app, Dump Tree, Vision/Hybrid, Overlay và điều khiển.
  6. Triển khai, kiểm thử Build Live và hoàn thiện đầu ra JSON/PNG/Metadata.
  7. Chỉ nghiệm thu Build khi đủ năm tiêu chí tại Sổ neo.
  8. Sau Build mới thiết kế `:data:local`, rồi tiếp tục Flow, Template và Simulator.

'''

progress = progress[:section_start] + new_section + progress[section_end:]

def atomic_write(path: Path, content: str):
    temp = path.with_name(path.name + f".tmp.{os.getpid()}")
    temp.write_text(content)
    os.chmod(temp, path.stat().st_mode)
    os.replace(temp, path)

atomic_write(build_path, build)
atomic_write(image_path, image)
atomic_write(progress_path, progress)
PY

echo "MUTATE_SOURCE=APPLIED"
echo "FILES_TOUCHED:"
printf '%s\n' "$BUILD_SOURCE" "$IMAGE_WORKSPACE" "$PROGRESS"

echo "=== REPORT ==="
BUILD_RC=0
bash "$SOURCE_ROOT/ctrlui-build.sh" debug > "$TMP_ROOT/build-debug.log" 2>&1 || BUILD_RC=$?

echo "BUILD_EXIT=$BUILD_RC"
tail -n 45 "$TMP_ROOT/build-debug.log"

APK_PATH="$(sed -n 's/^APK_PATH=//p' "$TMP_ROOT/build-debug.log" | tail -n 1)"
printf 'APK_PATH=%s\n' "$APK_PATH"

echo "SHA256:"
sha256sum "$BUILD_SOURCE" "$IMAGE_WORKSPACE" "$PROGRESS" \
    "$BACKUP_ROOT/BuildSourceScreen.kt.before" \
    "$BACKUP_ROOT/AndroidImageWorkspace.kt.before" \
    "$BACKUP_ROOT/Progress.md.before"

echo "BACKUPS:"
find "$BACKUP_ROOT" -maxdepth 1 -type f -print

echo "GIT STATUS:"
git -C "$GIT_ROOT" status -s

echo "GIT DIFF STAT:"
git -C "$GIT_ROOT" diff HEAD --stat

echo "BUILD_LOG=$TMP_ROOT/build-debug.log"
echo "VISUAL_ACCEPTANCE=MANUAL_PENDING"
echo "FEATURE_ACCEPTANCE=NOT_PASS"
