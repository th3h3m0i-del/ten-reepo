package dev.bosz.ceilingcanvas.storage.db

import androidx.room3.withReadTransaction
import androidx.room3.withWriteTransaction
import dev.bosz.ceilingcanvas.storage.ProjectRow
import dev.bosz.ceilingcanvas.storage.ProjectStore
import dev.bosz.ceilingcanvas.storage.ProjectSummary
import dev.bosz.ceilingcanvas.storage.StoredProject

class RoomProjectStore(private val db: CanvasDatabase) : ProjectStore {
    private val projects: ProjectDao = db.projectDao()
    private val events: EventDao = db.eventDao()

    override suspend fun summaries(): List<ProjectSummary> =
        projects.summaries().map { ProjectSummary(it.id, it.name, it.updatedAtEpochMs) }

    override suspend fun load(id: String): StoredProject? = db.withReadTransaction<StoredProject?> {
        val project = projects.find(id)
        if (project == null) {
            null
        } else {
            StoredProject(project.toRow(), events.forProject(id).map { it.json })
        }
    }

    override suspend fun create(row: ProjectRow) {
        projects.insert(row.toEntity())
    }

    override suspend fun append(id: String, eventsJson: List<String>, nowEpochMs: Long): Int =
        db.withWriteTransaction<Int> {
            if (projects.touch(id, nowEpochMs) == 0) throw IllegalStateException("Không tìm thấy dự án $id")
            val start = events.count(id)
            if (eventsJson.isNotEmpty()) {
                events.insertAll(eventsJson.mapIndexed { i, json -> EventEntity(id, start + i, json) })
            }
            start + eventsJson.size
        }

    override suspend fun saveSnapshot(id: String, snapshotJson: String, coveredEvents: Int, nowEpochMs: Long): Boolean =
        projects.updateSnapshot(id, snapshotJson, coveredEvents, nowEpochMs) > 0

    override suspend fun rebase(id: String, documentJson: String, nowEpochMs: Long): Boolean =
        db.withWriteTransaction<Boolean> {
            if (projects.rebase(id, documentJson, nowEpochMs) == 0) {
                false
            } else {
                events.deleteAll(id)
                true
            }
        }

    override suspend fun rename(id: String, name: String, nowEpochMs: Long): Boolean =
        projects.rename(id, name, nowEpochMs) > 0

    override suspend fun delete(id: String): Boolean = projects.delete(id) > 0
}

private fun ProjectEntity.toRow(): ProjectRow = ProjectRow(
    id, name, createdAtEpochMs, updatedAtEpochMs, docSchema, logSchema, baseJson, snapshotJson, snapshotSeq,
)

private fun ProjectRow.toEntity(): ProjectEntity = ProjectEntity(
    id, name, createdAtEpochMs, updatedAtEpochMs, docSchema, logSchema, baseJson, snapshotJson, snapshotSeq,
)
