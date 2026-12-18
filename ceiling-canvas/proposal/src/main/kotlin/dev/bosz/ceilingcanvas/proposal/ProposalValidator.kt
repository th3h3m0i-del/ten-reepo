package dev.bosz.ceilingcanvas.proposal

import dev.bosz.ceilingcanvas.commands.Command
import dev.bosz.ceilingcanvas.commands.CreateNode
import dev.bosz.ceilingcanvas.commands.DeleteNode
import dev.bosz.ceilingcanvas.commands.EditorState
import dev.bosz.ceilingcanvas.commands.MoveNode
import dev.bosz.ceilingcanvas.commands.ResizeNode
import dev.bosz.ceilingcanvas.commands.SetPaint
import dev.bosz.ceilingcanvas.model.Dim
import dev.bosz.ceilingcanvas.model.Document
import dev.bosz.ceilingcanvas.model.DocumentJson
import dev.bosz.ceilingcanvas.model.Frame
import dev.bosz.ceilingcanvas.model.ModelException
import dev.bosz.ceilingcanvas.model.Node
import dev.bosz.ceilingcanvas.model.NodeId
import dev.bosz.ceilingcanvas.model.Paint
import dev.bosz.ceilingcanvas.model.Rect
import dev.bosz.ceilingcanvas.model.RectNode
import dev.bosz.ceilingcanvas.model.TextNode
import java.nio.charset.StandardCharsets
import java.security.MessageDigest

sealed interface ValidationResult {
    data class Validated(
        val projectId: String,
        val baseState: EditorState,
        val candidateState: EditorState,
        val commands: List<Command>,
        val aliases: Map<String, NodeId>,
    ) : ValidationResult

    data class Rejected(
        val operationIndex: Int?,
        val path: String,
        val message: String,
    ) : ValidationResult
}

/**
 * Kiểm tra Proposal độc lập với ScenarioParser.
 *
 * Không sửa state đầu vào. Mọi operation được mô phỏng trên EditorState tạm;
 * chỉ trả candidateState khi toàn bộ chuỗi hợp lệ.
 */
object ProposalValidator {
    private const val MAX_CONTEXT_BYTES = 1024 * 1024
    private const val MAX_NODES = 500
    private const val MAX_TOKENS = 256
    private const val MAX_FRAME_DEPTH = 8
    private const val MAX_OPERATIONS = 100
    private const val MAX_TEXT_CODE_POINTS = 2_000
    private const val MAX_ABS_POSITION = 1_000_000f
    private const val MAX_SIZE = 100_000f
    private const val MAX_DIMENSION_VALUE = 1_000f
    private val ALIAS_PATTERN = Regex("^[a-z][a-z0-9_-]{0,31}$")
    private const val HEX = "0123456789abcdef"

    private class Rejection(
        val errorPath: String,
        override val message: String,
    ) : IllegalArgumentException(message)

    fun validate(
        projectId: String,
        currentState: EditorState,
        proposal: ProposalV1,
    ): ValidationResult {
        try {
            val stableState = EditorStateSnapshot.copyOf(currentState)
            requireValue(projectId.isNotBlank(), "$.projectId", "projectId không được rỗng")

            val originalDocument = stableState.document
            validateBaseDocument(originalDocument, projectId)

            val documentJson = DocumentJson.encode(originalDocument)
            val fingerprint = "sha256:" + sha256(documentJson)
            val contextId = "ctx-sha256:" + sha256(
                "ceiling-canvas.context.v1\n$projectId\n$fingerprint"
            )

            requireValue(
                proposal.base.documentFingerprint == fingerprint,
                "$.base.documentFingerprint",
                "Fingerprint không khớp tài liệu hiện tại",
            )
            requireValue(
                proposal.base.contextId == contextId,
                "$.base.contextId",
                "Context ID không khớp projectId và tài liệu hiện tại",
            )
            requireValue(
                proposal.operations.size in 1..MAX_OPERATIONS,
                "$.operations",
                "Số operation phải nằm trong 1..$MAX_OPERATIONS",
            )

            val originalIds = originalDocument.allNodes().map { it.id }.toSet()
            val aliases = LinkedHashMap<String, NodeId>()
            val declaredAliases = HashSet<String>()
            val commandPlan = ArrayList<Command>(proposal.operations.size)
            var temporaryState = stableState

            proposal.operations.forEachIndexed { index, operation ->
                val operationPath = "$.operations[$index]"
                try {
                    val command: Command = when (operation) {
                        is CreateOperation -> {
                            requireValue(
                                ALIAS_PATTERN.matches(operation.alias),
                                "$operationPath.arguments.alias",
                                "Alias không đúng regex ^[a-z][a-z0-9_-]{0,31}$",
                            )
                            requireValue(
                                declaredAliases.add(operation.alias),
                                "$operationPath.arguments.alias",
                                "Alias đã được khai báo trước đó",
                            )

                            validateProposedNode(
                                operation.node,
                                temporaryState.document,
                                "$operationPath.arguments",
                            )

                            val parentId = operation.parent?.let { ref ->
                                resolveReference(
                                    ref,
                                    originalIds,
                                    aliases,
                                    temporaryState.document,
                                    "$operationPath.arguments.parent",
                                )
                            }

                            if (parentId == null) {
                                requireValue(
                                    operation.node is ProposedFrame,
                                    "$operationPath.arguments.parent",
                                    "parent null chỉ hợp lệ với Frame gốc",
                                )
                            } else {
                                requireValue(
                                    temporaryState.document.find(parentId) is Frame,
                                    "$operationPath.arguments.parent",
                                    "Parent phải là Frame đang tồn tại",
                                )
                            }

                            val siblings = if (parentId == null) {
                                temporaryState.document.frames
                            } else {
                                (temporaryState.document.find(parentId) as? Frame)?.children
                                    ?: reject(
                                        "$operationPath.arguments.parent",
                                        "Không tìm thấy danh sách con của Frame cha",
                                    )
                            }

                            val insertionIndex = operation.index ?: siblings.size
                            requireValue(
                                insertionIndex in 0..siblings.size,
                                "$operationPath.arguments.index",
                                "Index nằm ngoài danh sách anh em hiện tại",
                            )

                            val (newId, allocatedState) = temporaryState.newId()
                            temporaryState = allocatedState

                            val node = when (val proposed = operation.node) {
                                is ProposedFrame -> Frame(
                                    id = newId,
                                    name = proposed.name,
                                    bounds = proposed.bounds,
                                    fill = proposed.fill,
                                )
                                is ProposedRect -> RectNode(
                                    id = newId,
                                    name = proposed.name,
                                    bounds = proposed.bounds,
                                    fill = proposed.fill,
                                    cornerRadius = proposed.cornerRadius,
                                )
                                is ProposedText -> TextNode(
                                    id = newId,
                                    name = proposed.name,
                                    bounds = proposed.bounds,
                                    text = proposed.text,
                                    color = proposed.color,
                                    fontSize = proposed.fontSize,
                                )
                            }

                            CreateNode(node, parentId, operation.index).also {
                                temporaryState = temporaryState.execute(it)
                                aliases[operation.alias] = newId
                            }
                        }

                        is MoveOperation -> {
                            val id = resolveReference(
                                operation.target,
                                originalIds,
                                aliases,
                                temporaryState.document,
                                "$operationPath.arguments.target",
                            )
                            val current = temporaryState.document.find(id)
                                ?: reject("$operationPath.arguments.target", "Target không còn tồn tại")
                            val bounds = current.bounds.copy(x = operation.x, y = operation.y)
                            validateBounds(bounds, "$operationPath.arguments")
                            MoveNode(id, operation.x, operation.y).also {
                                temporaryState = temporaryState.execute(it)
                            }
                        }

                        is ResizeOperation -> {
                            val id = resolveReference(
                                operation.target,
                                originalIds,
                                aliases,
                                temporaryState.document,
                                "$operationPath.arguments.target",
                            )
                            val current = temporaryState.document.find(id)
                                ?: reject("$operationPath.arguments.target", "Target không còn tồn tại")
                            val bounds = current.bounds.resizedTo(operation.width, operation.height)
                            validateBounds(bounds, "$operationPath.arguments")
                            ResizeNode(id, operation.width, operation.height).also {
                                temporaryState = temporaryState.execute(it)
                            }
                        }

                        is PaintOperation -> {
                            val id = resolveReference(
                                operation.target,
                                originalIds,
                                aliases,
                                temporaryState.document,
                                "$operationPath.arguments.target",
                            )
                            val target = temporaryState.document.find(id)
                                ?: reject("$operationPath.arguments.target", "Target không còn tồn tại")

                            requireValue(
                                target !is TextNode || operation.paint != null,
                                "$operationPath.arguments.paint",
                                "Text không được đặt paint null",
                            )
                            validatePaint(
                                operation.paint,
                                temporaryState.document,
                                "$operationPath.arguments.paint",
                            )
                            SetPaint(id, operation.paint).also {
                                temporaryState = temporaryState.execute(it)
                            }
                        }

                        is DeleteOperation -> {
                            val id = resolveReference(
                                operation.target,
                                originalIds,
                                aliases,
                                temporaryState.document,
                                "$operationPath.arguments.target",
                            )
                            DeleteNode(id).also {
                                temporaryState = temporaryState.execute(it)
                            }
                        }
                    }

                    commandPlan += command
                    val problems = temporaryState.document.validate()
                    requireValue(
                        problems.isEmpty(),
                        operationPath,
                        "Document.validate thất bại: ${problems.joinToString("; ")}",
                    )
                    validateDocumentDimensions(
                        temporaryState.document,
                        "$operationPath.result",
                    )
                    validateContextLimits(
                        temporaryState.document,
                        projectId,
                        "$operationPath.result",
                    )
                } catch (e: Rejection) {
                    throw Rejection(e.errorPath, e.message)
                } catch (e: Exception) {
                    throw Rejection(
                        operationPath,
                        e.message ?: e::class.java.simpleName,
                    )
                }
            }

            return ValidationResult.Validated(
                projectId = projectId,
                baseState = stableState,
                candidateState = EditorStateSnapshot.copyOf(temporaryState),
                commands = EditorStateSnapshot.immutableList(commandPlan.map(EditorStateSnapshot::copyCommand)),
                aliases = EditorStateSnapshot.immutableMap(aliases),
            )
        } catch (e: Rejection) {
            return ValidationResult.Rejected(
                operationIndex = operationIndex(e.errorPath),
                path = e.errorPath,
                message = e.message,
            )
        } catch (e: Exception) {
            return ValidationResult.Rejected(
                operationIndex = null,
                path = "$",
                message = e.message ?: e::class.java.simpleName,
            )
        }
    }

    private fun validateBaseDocument(document: Document, projectId: String) {
        val problems = document.validate()
        requireValue(
            problems.isEmpty(),
            "$.context.document",
            "Tài liệu gốc không hợp lệ: ${problems.joinToString("; ")}",
        )
        validateDocumentDimensions(document, "$.context.document")
        validateContextLimits(document, projectId, "$.context.document")
    }

    /**
     * Giới hạn Context v1 phải đúng cho cả tài liệu gốc lẫn mọi candidate
     * trung gian sau từng operation. Không cắt ngầm hoặc chấp nhận trạng thái
     * chỉ hợp lệ ở bước cuối của chuỗi.
     */
    private fun validateContextLimits(
        document: Document,
        projectId: String,
        path: String,
    ) {
        val nodes = document.allNodes()
        requireValue(
            nodes.size <= MAX_NODES,
            path,
            "Context vượt $MAX_NODES nút",
        )
        requireValue(
            document.tokens.entries.size <= MAX_TOKENS,
            "$path.tokens",
            "Context vượt $MAX_TOKENS token",
        )

        fun checkFrameDepth(frames: List<Frame>, parentDepth: Int) {
            frames.forEach { frame ->
                val depth = parentDepth + 1
                requireValue(
                    depth <= MAX_FRAME_DEPTH,
                    "$path.frames",
                    "Độ sâu Frame vượt $MAX_FRAME_DEPTH",
                )
                checkFrameDepth(frame.children.filterIsInstance<Frame>(), depth)
            }
        }
        checkFrameDepth(document.frames, 0)

        val documentJson = DocumentJson.encode(document)
        val fingerprint = "sha256:" + sha256(documentJson)
        val contextId = "ctx-sha256:" + sha256(
            "ceiling-canvas.context.v1\n$projectId\n$fingerprint"
        )
        val envelope = buildString {
            append("{\"schema\":\"ceiling-canvas.context\",\"version\":1,")
            append("\"contextId\":").append(DocumentJson.quote(contextId)).append(',')
            append("\"documentFingerprint\":").append(DocumentJson.quote(fingerprint)).append(',')
            append("\"document\":").append(documentJson).append('}')
        }
        val bytes = envelope.toByteArray(StandardCharsets.UTF_8).size
        requireValue(
            bytes <= MAX_CONTEXT_BYTES,
            path,
            "Context JSON vượt $MAX_CONTEXT_BYTES byte",
        )
    }

    private fun validateDocumentDimensions(document: Document, path: String) {
        document.allNodes().forEachIndexed { index, node ->
            when (node) {
                is RectNode -> validateDim(
                    node.cornerRadius,
                    document,
                    "$path.nodes[$index].cornerRadius",
                )
                is TextNode -> validateDim(
                    node.fontSize,
                    document,
                    "$path.nodes[$index].fontSize",
                )
                is Frame -> Unit
            }
        }
    }

    private fun validateProposedNode(
        node: ProposedNode,
        document: Document,
        path: String,
    ) {
        validateBounds(node.bounds, "$path.bounds")
        when (node) {
            is ProposedFrame -> validatePaint(node.fill, document, "$path.fill")
            is ProposedRect -> {
                validatePaint(node.fill, document, "$path.fill")
                validateDim(node.cornerRadius, document, "$path.cornerRadius")
            }
            is ProposedText -> {
                requireValue(
                    node.text.codePointCount(0, node.text.length) <= MAX_TEXT_CODE_POINTS,
                    "$path.text",
                    "Text vượt $MAX_TEXT_CODE_POINTS Unicode code points",
                )
                validatePaint(node.color, document, "$path.color")
                validateDim(node.fontSize, document, "$path.fontSize")
            }
        }
    }

    private fun validateBounds(bounds: Rect, path: String) {
        requireValue(
            bounds.x.isFinite() && bounds.y.isFinite(),
            path,
            "Tọa độ phải hữu hạn",
        )
        requireValue(
            kotlin.math.abs(bounds.x) <= MAX_ABS_POSITION &&
                kotlin.math.abs(bounds.y) <= MAX_ABS_POSITION,
            path,
            "Tọa độ x/y vượt ±$MAX_ABS_POSITION dp",
        )
        requireValue(
            bounds.width.isFinite() && bounds.height.isFinite() &&
                bounds.width in 0f..MAX_SIZE && bounds.height in 0f..MAX_SIZE,
            path,
            "width/height phải nằm trong 0..$MAX_SIZE dp",
        )
    }

    private fun validatePaint(paint: Paint?, document: Document, path: String) {
        if (paint is Paint.TokenRef) {
            requireValue(
                document.resolveColor(paint) != null,
                path,
                "Token màu không tồn tại hoặc sai loại: ${paint.name}",
            )
        }
    }

    private fun validateDim(dim: Dim, document: Document, path: String) {
        val resolved = document.resolveDim(dim)
            ?: reject(path, "Token độ dài không tồn tại hoặc sai loại")
        requireValue(
            resolved.isFinite() && resolved in 0f..MAX_DIMENSION_VALUE,
            path,
            "Độ dài đã resolve phải nằm trong 0..$MAX_DIMENSION_VALUE dp",
        )
    }

    private fun resolveReference(
        ref: NodeRef,
        originalIds: Set<NodeId>,
        aliases: Map<String, NodeId>,
        document: Document,
        path: String,
    ): NodeId {
        val id = when (ref) {
            is NodeRef.ExistingId -> {
                requireValue(
                    ref.id in originalIds,
                    path,
                    "ID không thuộc Context gốc",
                )
                ref.id
            }
            is NodeRef.ScenarioAlias -> {
                requireValue(
                    ALIAS_PATTERN.matches(ref.alias),
                    path,
                    "Alias không đúng định dạng",
                )
                aliases[ref.alias]
                    ?: reject(path, "Alias chưa được create thành công hoặc chưa được khai báo")
            }
        }
        requireValue(
            document.find(id) != null,
            path,
            "Node đã bị xóa hoặc không còn tồn tại",
        )
        return id
    }

    private fun operationIndex(path: String): Int? =
        Regex("""^\$\.operations\[(\d+)]""")
            .find(path)
            ?.groupValues
            ?.get(1)
            ?.toIntOrNull()

    private fun requireValue(condition: Boolean, path: String, message: String) {
        if (!condition) reject(path, message)
    }

    private fun reject(path: String, message: String): Nothing =
        throw Rejection(path, message)

    private fun sha256(value: String): String {
        val bytes = MessageDigest.getInstance("SHA-256")
            .digest(value.toByteArray(StandardCharsets.UTF_8))
        return buildString(bytes.size * 2) {
            bytes.forEach { byte ->
                val valueByte = byte.toInt() and 0xff
                append(HEX[valueByte ushr 4])
                append(HEX[valueByte and 0x0f])
            }
        }
    }
}
