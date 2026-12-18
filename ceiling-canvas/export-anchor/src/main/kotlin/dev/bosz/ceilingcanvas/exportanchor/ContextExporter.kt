package dev.bosz.ceilingcanvas.exportanchor

import dev.bosz.ceilingcanvas.model.Document
import dev.bosz.ceilingcanvas.model.DocumentJson
import dev.bosz.ceilingcanvas.model.Frame
import java.nio.charset.StandardCharsets
import java.security.MessageDigest

/**
 * Context JSON v1 exporter.
 *
 * Export is all-or-nothing. The Document payload is the canonical output
 * of DocumentJson; this class only wraps it with context identity metadata.
 */
data class ContextExport(
    val contextId: String,
    val documentFingerprint: String,
    val json: String,
    val utf8Bytes: Int,
)

class ContextExportException(message: String) : IllegalArgumentException(message)

object ContextExporter {
    const val MAX_NODES = 500
    const val MAX_TOKENS = 256
    const val MAX_FRAME_DEPTH = 8
    const val MAX_CONTEXT_BYTES = 1024 * 1024

    private const val SCHEMA = "ceiling-canvas.context"
    private const val VERSION = 1
    private const val CONTEXT_ID_PREFIX = "ceiling-canvas.context.v1\n"

    fun export(projectId: String, document: Document): ContextExport {
        if (projectId.isBlank()) {
            throw ContextExportException("projectId không được rỗng")
        }
        if (document.schema != Document.SCHEMA_VERSION) {
            throw ContextExportException(
                "Document schema không hỗ trợ: ${document.schema}"
            )
        }

        validateDocument(document)

        val documentJson = try {
            DocumentJson.encode(document)
        } catch (error: RuntimeException) {
            throw ContextExportException(
                "Không thể tuần tự hóa Document: ${error.message ?: error.javaClass.simpleName}"
            )
        }

        val fingerprint = "sha256:" + sha256(documentJson)
        val contextIdInput = CONTEXT_ID_PREFIX + projectId + "\n" + fingerprint
        val contextId = "ctx-sha256:" + sha256(contextIdInput)

        val json = buildString {
            append("{\"schema\":")
            append(DocumentJson.quote(SCHEMA))
            append(",\"version\":")
            append(VERSION)
            append(",\"contextId\":")
            append(DocumentJson.quote(contextId))
            append(",\"documentFingerprint\":")
            append(DocumentJson.quote(fingerprint))
            append(",\"document\":")
            append(documentJson)
            append('}')
        }

        val byteCount = json.toByteArray(StandardCharsets.UTF_8).size
        if (byteCount > MAX_CONTEXT_BYTES) {
            throw ContextExportException(
                "Context JSON vượt giới hạn UTF-8: $byteCount > $MAX_CONTEXT_BYTES bytes"
            )
        }

        return ContextExport(
            contextId = contextId,
            documentFingerprint = fingerprint,
            json = json,
            utf8Bytes = byteCount,
        )
    }

    private fun validateDocument(document: Document) {
        val problems = document.validate()
        if (problems.isNotEmpty()) {
            throw ContextExportException(
                "Document không hợp lệ: ${problems.joinToString("; ")}"
            )
        }

        if (document.tokens.entries.size > MAX_TOKENS) {
            throw ContextExportException(
                "Token limit vượt ngưỡng: ${document.tokens.entries.size} > $MAX_TOKENS"
            )
        }

        var nodeCount = 0

        fun visit(frame: Frame, frameDepth: Int) {
            if (frameDepth > MAX_FRAME_DEPTH) {
                throw ContextExportException(
                    "Frame depth vượt ngưỡng: $frameDepth > $MAX_FRAME_DEPTH"
                )
            }

            nodeCount++
            if (nodeCount > MAX_NODES) {
                throw ContextExportException(
                    "Node limit vượt ngưỡng: $nodeCount > $MAX_NODES"
                )
            }

            for (child in frame.children) {
                nodeCount++
                if (nodeCount > MAX_NODES) {
                    throw ContextExportException(
                        "Node limit vượt ngưỡng: $nodeCount > $MAX_NODES"
                    )
                }
                if (child is Frame) {
                    // The child was counted above; visit its descendants only.
                    visitChildren(child, frameDepth + 1)
                }
            }
        }

        fun unusedMarker() = Unit
        @Suppress("UNUSED_VARIABLE")
        val marker = ::unusedMarker

        fun countTree(frame: Frame, frameDepth: Int) {
            if (frameDepth > MAX_FRAME_DEPTH) {
                throw ContextExportException(
                    "Frame depth vượt ngưỡng: $frameDepth > $MAX_FRAME_DEPTH"
                )
            }
            for (child in frame.children) {
                nodeCount++
                if (nodeCount > MAX_NODES) {
                    throw ContextExportException(
                        "Node limit vượt ngưỡng: $nodeCount > $MAX_NODES"
                    )
                }
                if (child is Frame) countTree(child, frameDepth + 1)
            }
        }

        // Count each root Frame and all descendants exactly once.
        nodeCount = 0
        for (root in document.frames) {
            nodeCount++
            if (nodeCount > MAX_NODES) {
                throw ContextExportException(
                    "Node limit vượt ngưỡng: $nodeCount > $MAX_NODES"
                )
            }
            countTree(root, 1)
        }
    }

    private fun sha256(value: String): String {
        val bytes = value.toByteArray(StandardCharsets.UTF_8)
        val digest = MessageDigest.getInstance("SHA-256").digest(bytes)
        return buildString(digest.size * 2) {
            for (byte in digest) {
                append("%02x".format(byte.toInt() and 0xff))
            }
        }
    }
}
