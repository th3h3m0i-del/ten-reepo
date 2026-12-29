package dev.bosz.ctrlui.features.build

import androidx.activity.compose.BackHandler
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.ui.draw.clip
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.itemsIndexed
import androidx.compose.foundation.lazy.rememberLazyListState
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import dev.bosz.ctrlui.core.application.build.AnalyzeStaticImageUseCase
import dev.bosz.ctrlui.core.application.build.LoadTemplatesResult
import dev.bosz.ctrlui.core.application.build.LoadTemplatesUseCase
import dev.bosz.ctrlui.core.application.build.ValidateImageInputUseCase
import dev.bosz.ctrlui.core.contracts.build.ImageInputValidationResult
import dev.bosz.ctrlui.core.model.Node
import dev.bosz.ctrlui.core.model.NodeId
import dev.bosz.ctrlui.core.model.Bounds
import dev.bosz.ctrlui.core.model.Screen
import dev.bosz.ctrlui.core.contracts.media.ImagePicker
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.launch
import java.util.UUID

@Composable
fun BuildSourceScreen(
    sessionId: String,
    imagePicker: ImagePicker,
    loadTemplates: LoadTemplatesUseCase,
    validateImageInput: ValidateImageInputUseCase,
    analyzeStaticImage: AnalyzeStaticImageUseCase,
    sessionStore: BuildSourceSessionStore,
    imagePreview: @Composable (String, String, () -> Unit) -> Unit,
    imageWorkspace: @Composable (String, Screen, String?, (String?) -> Unit) -> Unit,
    onBack: () -> Unit
) {
    var state by remember(sessionId) {
        mutableStateOf(sessionStore.get(sessionId))
    }
    val scope = rememberCoroutineScope()

    fun dispatch(event: BuildSourceEvent) {
        state = reduceBuildSourceState(state, event)
        sessionStore.save(sessionId, state)
    }

    fun startAnalysis(uri: String) {
        val requestId = UUID.randomUUID().toString()
        dispatch(BuildSourceEvent.AnalysisStarted(requestId))
        scope.launch {
            try {
                val screen = analyzeStaticImage.execute(uri)
                dispatch(BuildSourceEvent.AnalysisSucceeded(requestId, screen))
            } catch (cancelled: CancellationException) {
                throw cancelled
            } catch (failure: Exception) {
                val message = failure.message
                    ?.takeIf { it.isNotBlank() }
                    ?: "Không thể phân tích ảnh. Kiểm tra quyền đọc ảnh rồi thử lại."
                dispatch(BuildSourceEvent.AnalysisFailed(requestId, message))
            }
        }
    }

    BackHandler(enabled = state.isPreparing) {
        dispatch(BuildSourceEvent.BackToSource)
    }

    BuildSourceContent(
        state = state,
        imagePreview = imagePreview,
        imageWorkspace = imageWorkspace,
        onBack = {
            if (state.isPreparing) {
                dispatch(BuildSourceEvent.BackToSource)
            } else {
                onBack()
            }
        },
        onChooseImage = {
            dispatch(BuildSourceEvent.ImagePickerOpened)
            imagePicker.launch { uri ->
                if (uri == null) {
                    dispatch(BuildSourceEvent.ImagePickerCancelled)
                } else {
                    val requestId = UUID.randomUUID().toString()
                    dispatch(BuildSourceEvent.ImagePicked(requestId, uri))
                    scope.launch {
                        when (val result = validateImageInput.execute(uri)) {
                            is ImageInputValidationResult.Valid ->
                                dispatch(BuildSourceEvent.ImageValidated(requestId, uri, result.mimeType))
                            is ImageInputValidationResult.Invalid ->
                                dispatch(BuildSourceEvent.ImageRejected(requestId, result.reason))
                        }
                    }
                }
            }
        },
        onOpenTemplates = {
            dispatch(BuildSourceEvent.TemplatesRequested)
            scope.launch {
                when (val result = loadTemplates.execute()) {
                    is LoadTemplatesResult.Available ->
                        dispatch(
                            BuildSourceEvent.TemplatesLoaded(
                                result.templates.map {
                                    TemplateOption(it.id, it.name)
                                }
                            )
                        )
                    LoadTemplatesResult.Unavailable ->
                        dispatch(BuildSourceEvent.TemplatesUnavailable)
                    is LoadTemplatesResult.Failed ->
                        dispatch(BuildSourceEvent.TemplatesFailed(result.reason))
                    LoadTemplatesResult.Cancelled ->
                        dispatch(
                            BuildSourceEvent.TemplatesFailed(
                                "Tác vụ tải kho mẫu đã bị hủy."
                            )
                        )
                }
            }
        },
        onSelectTemplate = { option ->
            dispatch(BuildSourceEvent.TemplateSelected(option))
        },
        onClearSelection = {
            dispatch(BuildSourceEvent.SelectionCleared)
        },
        onContinue = {
            val selected = state.selection
            dispatch(BuildSourceEvent.ContinueToPreparation)
            if (selected is BuildSourceSelection.Image) {
                startAnalysis(selected.uri)
            }
        },
        onRetryAnalysis = {
            val selected = state.selection
            if (selected is BuildSourceSelection.Image) {
                startAnalysis(selected.uri)
            }
        },
        onSelectNode = { nodeId ->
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
    )
}

@Composable
private fun BuildSourceContent(
    state: BuildSourceUiState,
    imagePreview: @Composable (String, String, () -> Unit) -> Unit,
    imageWorkspace: @Composable (String, Screen, String?, (String?) -> Unit) -> Unit,
    onBack: () -> Unit,
    onChooseImage: () -> Unit,
    onOpenTemplates: () -> Unit,
    onSelectTemplate: (TemplateOption) -> Unit,
    onClearSelection: () -> Unit,
    onContinue: () -> Unit,
    onRetryAnalysis: () -> Unit,
    onSelectNode: (String?) -> Unit,
    onAddNode: () -> Unit,
    onUpdateNode: (Node) -> Unit,
    onDeleteNode: (String) -> Unit
) {
    Scaffold(containerColor = Color(0xFF050608)) { innerPadding ->
        Column(
            modifier = Modifier
                .fillMaxSize()
                .padding(innerPadding)
                .then(
                    if (state.screen == null) {
                        Modifier.verticalScroll(rememberScrollState())
                    } else {
                        Modifier
                    }
                )
                .padding(horizontal = 16.dp, vertical = 8.dp),
            verticalArrangement = Arrangement.Top
        ) {
            TextButton(onClick = onBack) {
                Text("← Quay lại", color = Color(0xFFA1AAB8))
            }

            Spacer(Modifier.height(12.dp))

            Text(
                text = if (state.isPreparing) "BUILD · WORKSPACE" else "XÂY DỰNG",
                color = Color(0xFF22C55E),
                fontSize = 10.sp,
                fontWeight = FontWeight.SemiBold,
                letterSpacing = 1.6.sp
            )

            Spacer(Modifier.height(8.dp))

            Text(
                text = when {
                    state.screen != null -> "Không gian màn hình"
                    state.isAnalyzing -> "Đang phân tích ảnh"
                    state.isPreparing -> "Chuẩn bị phân tích"
                    else -> "Chọn nguồn đầu vào"
                },
                color = Color(0xFFF8FAFC),
                fontSize = 27.sp,
                fontWeight = FontWeight.Bold
            )

            Spacer(Modifier.height(8.dp))

            if (state.screen != null) {
                WorkspaceContent(
                    modifier = Modifier.weight(1f),
                    uri = (state.selection as? BuildSourceSelection.Image)?.uri.orEmpty(),
                    screen = state.screen,
                    selectedNodeId = state.selectedNodeId,
                    imageWorkspace = imageWorkspace,
                    onSelectNode = onSelectNode,
                    onBackToSource = onBack,
                    onAddNode = onAddNode,
                    onUpdateNode = onUpdateNode,
                    onDeleteNode = onDeleteNode
                )
            } else if (state.isPreparing) {
                PreparationContent(
                    selection = state.selection,
                    isAnalyzing = state.isAnalyzing,
                    error = state.analysisError,
                    onRetry = onRetryAnalysis,
                    onBackToSource = onBack
                )
            } else {
                Text(
                    text = "Chọn một ảnh chụp màn hình hoặc một mẫu local để bắt đầu.",
                    color = Color(0xFFA1AAB8),
                    fontSize = 13.sp
                )

                Spacer(Modifier.height(16.dp))

                SourceCard(
                    title = "Ảnh chụp màn hình",
                    description = "Chọn một ảnh từ trình chọn ảnh hệ thống.",
                    actionLabel = "Chọn ảnh",
                    onClick = onChooseImage
                )

                when (val selection = state.selection) {
                    is BuildSourceSelection.Image -> {
                        Spacer(Modifier.height(8.dp))
                        imagePreview(selection.uri, selection.mimeType, onClearSelection)
                    }
                    else -> Unit
                }

                Spacer(Modifier.height(10.dp))

                SourceCard(
                    title = "Mẫu có sẵn",
                    description = "Chọn dữ liệu Template đã lưu tại thiết bị.",
                    actionLabel = "Mở kho mẫu",
                    onClick = onOpenTemplates
                )

                if (state.isValidatingImage) {
                    Spacer(Modifier.height(14.dp))
                    Row(horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                        CircularProgressIndicator()
                        Text("Đang kiểm tra khả năng đọc ảnh…", color = Color(0xFFA1AAB8))
                    }
                }

                when (val templates = state.templateLoadState) {
                    TemplateLoadState.Idle -> Unit
                    TemplateLoadState.Loading -> {
                        Spacer(Modifier.height(12.dp))
                        Row(horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                            CircularProgressIndicator()
                            Text("Đang tải kho mẫu…", color = Color(0xFFA1AAB8))
                        }
                    }
                    TemplateLoadState.Empty -> {
                        Spacer(Modifier.height(12.dp))
                        InfoCard("Kho mẫu chưa có dữ liệu.")
                    }
                    TemplateLoadState.Unavailable -> {
                        Spacer(Modifier.height(12.dp))
                        InfoCard("Kho mẫu chưa được kết nối. Chưa có Repository local để truy xuất.")
                    }
                    is TemplateLoadState.Failed -> {
                        Spacer(Modifier.height(12.dp))
                        InfoCard("Không tải được kho mẫu: ${templates.message}")
                    }
                    is TemplateLoadState.Ready -> {
                        Spacer(Modifier.height(12.dp))
                        Text("MẪU LOCAL", color = Color(0xFF22C55E), fontSize = 10.sp, fontWeight = FontWeight.SemiBold)
                        Spacer(Modifier.height(8.dp))
                        templates.options.forEach { option ->
                            OutlinedButton(
                                onClick = { onSelectTemplate(option) },
                                modifier = Modifier.fillMaxWidth()
                            ) {
                                Text(option.displayName)
                            }
                            Spacer(Modifier.height(6.dp))
                        }
                    }
                }

                if (state.selection is BuildSourceSelection.Template) {
                    Spacer(Modifier.height(10.dp))
                    InfoCard("Đã chọn mẫu · ${state.selection.option.displayName}")
                    TextButton(onClick = onClearSelection) {
                        Text("Bỏ chọn mẫu")
                    }
                }

                state.errorMessage?.let { message ->
                    Spacer(Modifier.height(8.dp))
                    Text(message, color = MaterialTheme.colorScheme.error, fontSize = 13.sp)
                }

                Spacer(Modifier.height(12.dp))

                Button(
                    onClick = onContinue,
                    enabled = state.canContinue,
                    modifier = Modifier.fillMaxWidth()
                ) {
                    Text("Tiếp tục")
                }
            }
        }
    }
}

@Composable
private fun WorkspaceContent(
    modifier: Modifier = Modifier,
    uri: String,
    screen: Screen,
    selectedNodeId: String?,
    imageWorkspace: @Composable (String, Screen, String?, (String?) -> Unit) -> Unit,
    onSelectNode: (String?) -> Unit,
    onBackToSource: () -> Unit,
    onAddNode: () -> Unit,
    onUpdateNode: (Node) -> Unit,
    onDeleteNode: (String) -> Unit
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

                        Row(verticalAlignment = Alignment.CenterVertically) {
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
                            NodeEditor(
                                node = selectedNode,
                                sourceWidthPx = screen.sourceWidthPx,
                                sourceHeightPx = screen.sourceHeightPx,
                                onSave = onUpdateNode,
                                onDelete = { onDeleteNode(selectedNode.id.value) }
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

@Composable
private fun SourceCard(
    title: String,
    description: String,
    actionLabel: String,
    onClick: () -> Unit
) {
    Card(
        modifier = Modifier.fillMaxWidth(),
        shape = RoundedCornerShape(18.dp),
        colors = CardDefaults.cardColors(containerColor = Color(0xFF111720))
    ) {
        Column(Modifier.padding(17.dp)) {
            Text(title, color = Color(0xFFF8FAFC), fontWeight = FontWeight.SemiBold, fontSize = 16.sp)
            Spacer(Modifier.height(5.dp))
            Text(description, color = Color(0xFFA1AAB8), fontSize = 12.sp)
            Spacer(Modifier.height(12.dp))
            OutlinedButton(onClick = onClick, modifier = Modifier.fillMaxWidth()) {
                Text(actionLabel)
            }
        }
    }
}

@Composable
private fun InfoCard(message: String) {
    Card(
        modifier = Modifier.fillMaxWidth(),
        shape = RoundedCornerShape(14.dp),
        colors = CardDefaults.cardColors(containerColor = Color(0xFF111720))
    ) {
        Text(
            message,
            modifier = Modifier.padding(14.dp),
            color = Color(0xFFA1AAB8),
            fontSize = 13.sp
        )
    }
}

@Composable
private fun PreparationContent(
    selection: BuildSourceSelection?,
    isAnalyzing: Boolean,
    error: String?,
    onRetry: () -> Unit,
    onBackToSource: () -> Unit
) {
    Spacer(Modifier.height(18.dp))
    InfoCard(
        when (selection) {
            is BuildSourceSelection.Image -> "Đầu vào: ảnh ${selection.mimeType}"
            is BuildSourceSelection.Template -> "Đầu vào: mẫu ${selection.option.displayName}"
            null -> "Chưa có đầu vào hợp lệ."
        }
    )

    Spacer(Modifier.height(14.dp))
    when {
        isAnalyzing -> {
            Row(horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                CircularProgressIndicator()
                Column {
                    Text("Đang chạy Vision OCR…", color = Color(0xFFF8FAFC))
                    Text("Đang đọc văn bản và bounding box trên thiết bị.", color = Color(0xFFA1AAB8), fontSize = 12.sp)
                }
            }
        }
        error != null -> {
            Text(error, color = MaterialTheme.colorScheme.error, fontSize = 13.sp)
            Spacer(Modifier.height(10.dp))
            Button(onClick = onRetry, modifier = Modifier.fillMaxWidth()) {
                Text("Thử phân tích lại")
            }
        }
        selection is BuildSourceSelection.Template -> {
            Text(
                "Template đã chọn. Luồng nạp Template vào Workspace sẽ được triển khai ở tranche Template.",
                color = Color(0xFFA1AAB8),
                fontSize = 13.sp
            )
        }
        else -> {
            Text("Đang chờ phân tích ảnh.", color = Color(0xFFA1AAB8), fontSize = 13.sp)
        }
    }

    Spacer(Modifier.height(20.dp))
    OutlinedButton(onClick = onBackToSource, modifier = Modifier.fillMaxWidth()) {
        Text("Quay lại nguồn")
    }
}
