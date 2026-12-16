package dev.bosz.ceilingcanvas.storage.db

import androidx.room3.Entity
import androidx.room3.ForeignKey

@Entity(
    tableName = "event",
    primaryKeys = ["projectId", "seq"],
    foreignKeys = [
        ForeignKey(
            entity = ProjectEntity::class,
            parentColumns = ["id"],
            childColumns = ["projectId"],
            onDelete = ForeignKey.CASCADE,
        ),
    ],
)
data class EventEntity(
    val projectId: String,
    val seq: Int,
    val json: String,
)
