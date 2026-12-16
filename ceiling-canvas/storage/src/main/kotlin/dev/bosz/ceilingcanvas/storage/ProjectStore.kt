package dev.bosz.ceilingcanvas.storage

data class ProjectSummary(
    val id: String,
    val name: String,
    val updatedAtEpochMs: Long,
)

data class ProjectRow(
    val id: String,
    val name: String,
    val createdAtEpochMs: Long,
    val updatedAtEpochMs: Long,
    val docSchema: Int,
    val logSchema: Int,
    val baseJson: String,
    val snapshotJson: String,
    val snapshotSeq: Int,
)

data class StoredProject(
    val row: ProjectRow,
    val events: List<String>,
)

/** Kho thao tác mức dòng. Cài đặt thật dùng Room; test dùng kho giả trong bộ nhớ. */
interface ProjectStore {
    suspend fun summaries(): List<ProjectSummary>

    suspend fun load(id: String): StoredProject?

    suspend fun create(row: ProjectRow)

    /** Nối sự kiện (đánh số liên tiếp) và trả tổng số sự kiện; ném IllegalStateException nếu không có dự án. */
    suspend fun append(id: String, eventsJson: List<String>, nowEpochMs: Long): Int

    suspend fun saveSnapshot(id: String, snapshotJson: String, coveredEvents: Int, nowEpochMs: Long): Boolean

    /** Đặt tài liệu gốc mới, ảnh chụp trùng gốc, xóa toàn bộ sự kiện. */
    suspend fun rebase(id: String, documentJson: String, nowEpochMs: Long): Boolean

    suspend fun rename(id: String, name: String, nowEpochMs: Long): Boolean

    suspend fun delete(id: String): Boolean
}
