package dev.bosz.ceilingcanvas.storage.db

import androidx.room3.Database
import androidx.room3.RoomDatabase

@Database(entities = [ProjectEntity::class, EventEntity::class], version = 1, exportSchema = true)
abstract class CanvasDatabase : RoomDatabase() {
    abstract fun projectDao(): ProjectDao

    abstract fun eventDao(): EventDao
}
