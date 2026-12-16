package dev.bosz.ceilingcanvas.storage

class FakeProjectStore : ProjectStore {
    val rows = LinkedHashMap<String, ProjectRow>()
    val events = LinkedHashMap<String, MutableList<String>>()

    override suspend fun summaries(): List<ProjectSummary> =
        rows.values
            .sortedWith(compareByDescending<ProjectRow> { it.updatedAtEpochMs }.thenBy { it.id })
            .map { ProjectSummary(it.id, it.name, it.updatedAtEpochMs) }

    override suspend fun load(id: String): StoredProject? {
        val row = rows[id] ?: return null
        return StoredProject(row, events.getValue(id).toList())
    }

    override suspend fun create(row: ProjectRow) {
        check(!rows.containsKey(row.id)) { "Trùng ID ${row.id}" }
        rows[row.id] = row
        events[row.id] = ArrayList()
    }

    override suspend fun append(id: String, eventsJson: List<String>, nowEpochMs: Long): Int {
        val row = rows[id] ?: throw IllegalStateException("Không tìm thấy dự án $id")
        val list = events.getValue(id)
        list.addAll(eventsJson)
        rows[id] = row.copy(updatedAtEpochMs = nowEpochMs)
        return list.size
    }

    override suspend fun saveSnapshot(id: String, snapshotJson: String, coveredEvents: Int, nowEpochMs: Long): Boolean {
        val row = rows[id] ?: return false
        rows[id] = row.copy(snapshotJson = snapshotJson, snapshotSeq = coveredEvents, updatedAtEpochMs = nowEpochMs)
        return true
    }

    override suspend fun rebase(id: String, documentJson: String, nowEpochMs: Long): Boolean {
        val row = rows[id] ?: return false
        rows[id] = row.copy(baseJson = documentJson, snapshotJson = documentJson, snapshotSeq = 0, updatedAtEpochMs = nowEpochMs)
        events.getValue(id).clear()
        return true
    }

    override suspend fun rename(id: String, name: String, nowEpochMs: Long): Boolean {
        val row = rows[id] ?: return false
        rows[id] = row.copy(name = name, updatedAtEpochMs = nowEpochMs)
        return true
    }

    override suspend fun delete(id: String): Boolean {
        if (rows.remove(id) == null) return false
        events.remove(id)
        return true
    }
}
