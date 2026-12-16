package dev.bosz.ceilingcanvas.storage.db

import androidx.room3.Dao
import androidx.room3.Insert
import androidx.room3.Query

@Dao
interface EventDao {
    @Insert
    suspend fun insertAll(events: List<EventEntity>)

    @Query("SELECT * FROM event WHERE projectId = :projectId ORDER BY seq ASC")
    suspend fun forProject(projectId: String): List<EventEntity>

    @Query("SELECT COUNT(*) FROM event WHERE projectId = :projectId")
    suspend fun count(projectId: String): Int

    @Query("DELETE FROM event WHERE projectId = :projectId")
    suspend fun deleteAll(projectId: String): Int
}
