package dev.bosz.ceilingcanvas.canvas

import android.content.ClipData
import android.content.ClipboardManager
import android.content.Context
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Button
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.material3.TextField
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.unit.dp
import dev.bosz.ceilingcanvas.exportanchor.AsciiRenderer
import dev.bosz.ceilingcanvas.exportanchor.ContextExporter
import dev.bosz.ceilingcanvas.proposal.PreviewEngine
import dev.bosz.ceilingcanvas.proposal.PreviewSession
import dev.bosz.ceilingcanvas.proposal.ProposalValidator
import dev.bosz.ceilingcanvas.proposal.ScenarioParser
import dev.bosz.ceilingcanvas.proposal.ValidationResult

@Composable
internal fun AiExchangeDialog(
    projectId: String?,
    ui: CanvasUiState,
    onDismiss: () -> Unit,
) {
    val context = LocalContext.current

    var prompt by remember { mutableStateOf("") }
    var contextJson by remember { mutableStateOf("") }
    var asciiText by remember { mutableStateOf("") }
    var asciiError by remember { mutableStateOf("") }
    var scenarioJson by remember { mutableStateOf("") }
    var status by remember { mutableStateOf("") }

    var previewSession by remember { mutableStateOf<PreviewSession?>(null) }
    var previewSummary by remember { mutableStateOf("") }
    var previewAscii by remember { mutableStateOf("") }

    fun dismiss() {
        previewSession?.cancel()
        previewSession = null
        onDismiss()
    }

    fun copy(label: String, value: String) {
        if (value.isBlank()) return
        val clipboard = context.getSystemService(Context.CLIPBOARD_SERVICE) as ClipboardManager
        clipboard.setPrimaryClip(ClipData.newPlainText(label, value))
        status = "Đã sao chép: $label"
    }

    fun exportContext() {
        val id = projectId
        if (id == null) {
            status = "Không thể xuất: chưa mở dự án đã lưu."
            return
        }

        previewSession?.cancel()
        previewSession = null
        previewSummary = ""
        previewAscii = ""
        contextJson = ""
        asciiText = ""
        asciiError = ""

        try {
            val exported = ContextExporter.export(id, ui.document)
            contextJson = exported.json
            prompt = buildScenarioPrompt(
                contextId = exported.contextId,
                fingerprint = exported.documentFingerprint,
            )
            status = "Đã tạo Context JSON (${exported.utf8Bytes} byte)."
        } catch (error: Exception) {
            status = "Xuất Context thất bại: ${error.message ?: error.javaClass.simpleName}"
            return
        }

        try {
            asciiText = AsciiRenderer.render(ui.document).text
        } catch (error: Exception) {
            asciiError = error.message ?: error.javaClass.simpleName
        }
    }

    fun validateScenario() {
        val id = projectId
        if (id == null) {
            status = "Không thể kiểm tra: chưa mở dự án đã lưu."
            return
        }
        if (scenarioJson.isBlank()) {
            status = "Chưa có Scenario JSON."
            return
        }

        previewSession?.cancel()
        previewSession = null
        previewSummary = ""
        previewAscii = ""

        try {
            val proposal = ScenarioParser.parse(scenarioJson)
            when (val result = ProposalValidator.validate(id, ui.editor, proposal)) {
                is ValidationResult.Validated -> {
                    val session = PreviewEngine.create(result)
                    previewSession = session
                    previewSummary = buildString {
                        append("Hợp lệ: ")
                        append(result.commands.size)
                        append(" lệnh; ")
                        append(result.candidateState.document.allNodes().size)
                        append(" nút sau khi áp dụng.")
                    }
                    previewAscii = try {
                        AsciiRenderer.render(result.candidateState.document).text
                    } catch (error: Exception) {
                        "Không dựng được ASCII: ${error.message ?: error.javaClass.simpleName}"
                    }
                    status = "Scenario hợp lệ. Tài liệu gốc chưa thay đổi."
                }
                is ValidationResult.Rejected -> {
                    status = "Bị từ chối tại ${result.path}: ${result.message}"
                }
            }
        } catch (error: Exception) {
            status = "Parse thất bại: ${error.message ?: error.javaClass.simpleName}"
        }
    }

    fun applyPreview() {
        val session = previewSession
        if (session == null) {
            status = "Không có Preview đang hoạt động."
            return
        }

        when (val result = ProjectSession.applyPreview(session)) {
            PreviewApplyStatus.APPLIED -> {
                previewSession = null
                previewSummary = ""
                previewAscii = ""
                status = "Đã áp dụng vào phiên. Tự lưu chạy bất đồng bộ; chưa xác nhận đã lưu bền vững."
            }
            PreviewApplyStatus.REPLAY_REJECTED ->
                status = "Từ chối áp dụng: replay command không khớp candidate."
            PreviewApplyStatus.BUSY ->
                status = "Đang chuyển dự án; Preview chưa được áp dụng."
            PreviewApplyStatus.STALE ->
                status = "Preview đã cũ vì dự án hoặc EditorState thay đổi. Hãy xuất Context và tạo Preview mới."
            PreviewApplyStatus.NOT_ACTIVE ->
                status = "Preview đã bị hủy, đã dùng hoặc không còn hoạt động."
            PreviewApplyStatus.NO_ACTIVE_PROJECT ->
                status = "Không có dự án đang hoạt động để áp dụng."
            PreviewApplyStatus.MANAGER_MISMATCH ->
                status = "ProjectManager và phiên giao diện không cùng dự án."
        }
    }

    AlertDialog(
        onDismissRequest = { dismiss() },
        title = { Text("Trao đổi AI — MC-1f") },
        text = {
            Column(
                modifier = Modifier
                    .fillMaxWidth()
                    .heightIn(max = 560.dp)
                    .verticalScroll(rememberScrollState()),
                verticalArrangement = Arrangement.spacedBy(8.dp),
            ) {
                if (projectId == null) {
                    Text(
                        "Chưa có dự án đã lưu. Hãy tạo hoặc mở dự án trước khi xuất Context hay áp dụng Scenario."
                    )
                }

                Text("1. Xuất gói trao đổi")
                Button(
                    onClick = { exportContext() },
                    enabled = projectId != null,
                    modifier = Modifier.fillMaxWidth(),
                ) {
                    Text("Tạo Prompt + Context + ASCII")
                }

                if (prompt.isNotBlank()) {
                    Text("Context JSON: ${contextJson.length} ký tự")
                    Row(horizontalArrangement = Arrangement.spacedBy(4.dp)) {
                        TextButton(onClick = { copy("Prompt", prompt) }) {
                            Text("Sao chép Prompt")
                        }
                        TextButton(onClick = { copy("Context JSON", contextJson) }) {
                            Text("Sao chép JSON")
                        }
                    }
                    Row(horizontalArrangement = Arrangement.spacedBy(4.dp)) {
                        TextButton(
                            onClick = { copy("ASCII + Legend", asciiText) },
                            enabled = asciiText.isNotBlank(),
                        ) {
                            Text("Sao chép ASCII")
                        }
                        TextButton(
                            onClick = {
                                copy(
                                    "Gói Ceiling Canvas",
                                    buildString {
                                        append("=== PROMPT ===\n")
                                        append(prompt)
                                        append("\n\n=== CONTEXT JSON ===\n")
                                        append(contextJson)
                                        append("\n\n=== ASCII + LEGEND ===\n")
                                        append(if (asciiText.isNotBlank()) asciiText else asciiError)
                                    },
                                )
                            },
                        ) {
                            Text("Sao chép toàn bộ")
                        }
                    }
                    if (asciiText.isNotBlank()) {
                        Text("ASCII hiện tại")
                        Text(
                            asciiText,
                            style = MaterialTheme.typography.bodySmall,
                            fontFamily = FontFamily.Monospace,
                        )
                    } else if (asciiError.isNotBlank()) {
                        Text("ASCII không khả dụng: $asciiError")
                    }
                }

                Spacer(Modifier.height(4.dp))
                Text("2. Nhập Scenario JSON")
                TextField(
                    value = scenarioJson,
                    onValueChange = {
                        scenarioJson = it
                        previewSession?.cancel()
                        previewSession = null
                        previewSummary = ""
                        previewAscii = ""
                    },
                    modifier = Modifier.fillMaxWidth(),
                    minLines = 5,
                    maxLines = 10,
                    label = { Text("Dán Scenario JSON v1") },
                )
                Button(
                    onClick = { validateScenario() },
                    enabled = projectId != null && scenarioJson.isNotBlank(),
                    modifier = Modifier.fillMaxWidth(),
                ) {
                    Text("Kiểm tra và xem trước")
                }

                if (previewSession != null) {
                    Text("3. Preview chỉ đọc")
                    Text(previewSummary)
                    Text(
                        previewAscii,
                        style = MaterialTheme.typography.bodySmall,
                        fontFamily = FontFamily.Monospace,
                    )
                    Text("Chưa có thay đổi nào được áp dụng vào tài liệu gốc.")
                }

                if (status.isNotBlank()) {
                    Spacer(Modifier.height(4.dp))
                    Text(status)
                }
            }
        },
        confirmButton = {
            Row(horizontalArrangement = Arrangement.spacedBy(4.dp)) {
                if (previewSession != null) {
                    TextButton(
                        onClick = {
                            previewSession?.cancel()
                            previewSession = null
                            previewSummary = ""
                            previewAscii = ""
                            status = "Đã hủy Preview. Tài liệu gốc không thay đổi."
                        },
                    ) {
                        Text("Hủy Preview")
                    }
                }
                Button(
                    onClick = { applyPreview() },
                    enabled = previewSession != null,
                ) {
                    Text("Xác nhận áp dụng")
                }
            }
        },
        dismissButton = {
            TextButton(onClick = { dismiss() }) {
                Text("Đóng")
            }
        },
    )
}

private fun buildScenarioPrompt(
    contextId: String,
    fingerprint: String,
): String = """
Bạn là bộ tạo Scenario JSON v1 cho ứng dụng Ceiling Canvas.

YÊU CẦU:
[Dán yêu cầu thiết kế hoặc chỉnh sửa giao diện tại đây.]

ĐẦU RA:
- Chỉ trả về đúng một JSON object theo schema ceiling-canvas.scenario, version 1.
- Không Markdown, không code fence, không giải thích kèm theo JSON.
- base.contextId phải giữ nguyên chính xác: "$contextId"
- base.documentFingerprint phải giữ nguyên chính xác: "$fingerprint"
- operations phải có từ 1 đến 100 thao tác.
- Chỉ dùng create, move, resize, paint, delete.
- Chỉ tham chiếu ID tồn tại trong Context hoặc alias đã create trước đó.
- Không tự đặt NodeId cho nút mới; create phải khai báo alias.
- Không tham chiếu alias ở tương lai hoặc nút đã bị xóa.
- Không thêm trường ngoài schema; không sửa Context hoặc fingerprint.
- create chỉ hỗ trợ frame, rect, text theo hợp đồng Scenario v1.
- Rect và Text phải có Frame cha; parent null chỉ dành cho Frame gốc.
- Tọa độ move là tọa độ đích tuyệt đối trong hệ tọa độ của cha.
- Không thêm token mới; chỉ dùng token hiện có và đúng loại.
- Bounds, Dim, Paint và mọi giới hạn phải tuân thủ hợp đồng Scenario v1.
- Nếu yêu cầu không thể biểu diễn bằng năm thao tác được hỗ trợ, hãy nêu rõ giới hạn thay vì bịa thao tác hoặc ID.

CONTEXT JSON và ASCII/Legend được gửi kèm riêng. JSON là nguồn dữ liệu tọa độ chính xác; ASCII chỉ để hình dung bố cục.
""".trimIndent()
