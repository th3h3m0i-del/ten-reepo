package dev.bosz.ceilingcanvas.storage

import dev.bosz.ceilingcanvas.commands.CommandJson
import dev.bosz.ceilingcanvas.commands.EditorState
import dev.bosz.ceilingcanvas.commands.LogEvent
import dev.bosz.ceilingcanvas.model.Document
import dev.bosz.ceilingcanvas.model.DocumentJson
import java.util.UUID

enum class LoadSource { REPLAY, SNAPSHOT_FALLBACK }

sealed interface LoadResult {
    data class Loaded(val state: EditorState, val source: LoadSource, val note: String?) : LoadResult

    data object NotFound : LoadResult

    data class Unreadable(val reason: String) : LoadResult
}

data class AppendResult(val eventCount: Int, val needsCompaction: Boolean)

private val CURRENT_DOC_SCHEMA: Int = Document(name = "x").schema

/**
 * Lưu và mở dự án: tài liệu gốc + nhật ký sự kiện + ảnh chụp.
 * Mở dự án phát lại gốc + sự kiện (giữ lịch sử hoàn tác); nếu ảnh chụp ngang số sự kiện mà lệch kết quả,
 * hoặc phát lại lỗi, thì lùi về ảnh chụp (mất lịch sử) và ghi chú lý do.
 */
class ProjectRepository(
    private val store: ProjectStore,
    private val clock: () -> Long = { System.currentTimeMillis() },
    private val newId: () -> String = { UUID.randomUUID().toString() },
    private val compactThreshold: Int = DEFAULT_COMPACT_THRESHOLD,
) {
    suspend fun summaries(): List<ProjectSummary> = store.summaries()

    suspend fun create(name: String, document: Document): String {
        val now = clock()
        val json = DocumentJson.encode(document)
        val id = newId()
        store.create(ProjectRow(id, name, now, now, document.schema, CommandJson.SCHEMA_VERSION, json, json, 0))
        return id
    }

    suspend fun append(id: String, events: List<LogEvent>): AppendResult {
        val count = store.append(id, events.map { CommandJson.encodeEvent(it) }, clock())
        return AppendResult(count, count > compactThreshold)
    }

    suspend fun saveSnapshot(id: String, document: Document, eventCount: Int): Boolean =
        store.saveSnapshot(id, DocumentJson.encode(document), eventCount, clock())

    suspend fun compact(id: String, document: Document): Boolean =
        store.rebase(id, DocumentJson.encode(document), clock())

    suspend fun rename(id: String, name: String): Boolean = store.rename(id, name, clock())

    suspend fun delete(id: String): Boolean = store.delete(id)

    suspend fun load(id: String): LoadResult {
        val stored = store.load(id) ?: return LoadResult.NotFound
        val row = stored.row
        if (row.docSchema != CURRENT_DOC_SCHEMA) {
            return LoadResult.Unreadable("Phiên bản tài liệu ${row.docSchema} không được hỗ trợ")
        }
        var problem: String
        if (row.logSchema != CommandJson.SCHEMA_VERSION) {
            problem = "Phiên bản nhật ký ${row.logSchema} không được hỗ trợ"
        } else {
            try {
                val base = DocumentJson.decode(row.baseJson)
                val events = stored.events.map { CommandJson.decodeEvent(it) }
                val state = EditorState.replay(base, events)
                val consistent = row.snapshotSeq != events.size ||
                    DocumentJson.encode(state.document) == row.snapshotJson
                if (consistent) return LoadResult.Loaded(state, LoadSource.REPLAY, null)
                problem = "Ảnh chụp không khớp kết quả phát lại"
            } catch (e: RuntimeException) {
                problem = "Không phát lại được nhật ký: ${e.message}"
            }
        }
        return try {
            LoadResult.Loaded(EditorState(DocumentJson.decode(row.snapshotJson)), LoadSource.SNAPSHOT_FALLBACK, problem)
        } catch (e: RuntimeException) {
            LoadResult.Unreadable("$problem; ảnh chụp cũng hỏng: ${e.message}")
        }
    }

    companion object {
        const val DEFAULT_COMPACT_THRESHOLD = 1000
    }
}
