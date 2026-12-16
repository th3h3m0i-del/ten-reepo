package dev.bosz.ceilingcanvas.storage.db

import androidx.room3.Entity
import androidx.room3.PrimaryKey

@Entity(tableName = "project")
data class ProjectEntity(
    @PrimaryKey val id: String,
    val name: String,
    val createdAtEpochMs: Long,
    val updatedAtEpochMs: Long,
    val docSchema: Int,
    val logSchema: Int,
    val baseJson: String,
    val snapshotJson: String,
    val snapshotSeq: Int,
)

data class ProjectSummaryRow(
    val id: String,
    val name: String,
    val updatedAtEpochMs: Long,
)
