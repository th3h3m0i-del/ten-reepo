package dev.bosz.ceilingcanvas.storage

import android.content.Context
import dev.bosz.ceilingcanvas.storage.db.CanvasDatabaseFactory
import dev.bosz.ceilingcanvas.storage.db.RoomProjectStore

/** Mặt tiền kho dự án: một [ProjectRepository] duy nhất cho cả tiến trình, không lộ kiểu Room ra ngoài. */
object ProjectStorage {
    @Volatile
    private var instance: ProjectRepository? = null

    fun repository(context: Context): ProjectRepository =
        instance ?: synchronized(this) {
            instance ?: ProjectRepository(RoomProjectStore(CanvasDatabaseFactory.open(context))).also { instance = it }
        }
}
