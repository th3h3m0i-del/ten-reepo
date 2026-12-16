package dev.bosz.ceilingcanvas.storage.db

import androidx.room3.Dao
import androidx.room3.Insert
import androidx.room3.Query

@Dao
interface ProjectDao {
    @Insert
    suspend fun insert(project: ProjectEntity)

    @Query("SELECT id, name, updatedAtEpochMs FROM project ORDER BY updatedAtEpochMs DESC, id ASC")
    suspend fun summaries(): List<ProjectSummaryRow>

    @Query("SELECT * FROM project WHERE id = :id")
    suspend fun find(id: String): ProjectEntity?

    @Query("UPDATE project SET name = :name, updatedAtEpochMs = :now WHERE id = :id")
    suspend fun rename(id: String, name: String, now: Long): Int

    @Query("UPDATE project SET snapshotJson = :json, snapshotSeq = :seq, updatedAtEpochMs = :now WHERE id = :id")
    suspend fun updateSnapshot(id: String, json: String, seq: Int, now: Long): Int

    @Query("UPDATE project SET baseJson = :json, snapshotJson = :json, snapshotSeq = 0, updatedAtEpochMs = :now WHERE id = :id")
    suspend fun rebase(id: String, json: String, now: Long): Int

    @Query("UPDATE project SET updatedAtEpochMs = :now WHERE id = :id")
    suspend fun touch(id: String, now: Long): Int

    @Query("DELETE FROM project WHERE id = :id")
    suspend fun delete(id: String): Int
}
