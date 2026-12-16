package dev.bosz.ceilingcanvas.storage.db

import android.content.Context
import androidx.room3.Room
import androidx.sqlite.driver.AndroidSQLiteDriver

object CanvasDatabaseFactory {
    fun open(context: Context): CanvasDatabase =
        Room.databaseBuilder<CanvasDatabase>(context.applicationContext, "canvas.db")
            .setDriver(AndroidSQLiteDriver())
            .build()
}
