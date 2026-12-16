package dev.bosz.ceilingcanvas.storage

import dev.bosz.ceilingcanvas.commands.CreateNode
import dev.bosz.ceilingcanvas.commands.EditorState
import dev.bosz.ceilingcanvas.model.ColorArgb
import dev.bosz.ceilingcanvas.model.Document
import dev.bosz.ceilingcanvas.model.Frame
import dev.bosz.ceilingcanvas.model.Paint
import dev.bosz.ceilingcanvas.model.Rect
import kotlinx.coroutines.CoroutineExceptionHandler
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.delay
import kotlinx.coroutines.runBlocking
import kotlinx.coroutines.withTimeout
import org.junit.Assert.assertTrue
import org.junit.Test
import java.util.concurrent.CopyOnWriteArrayList

/**
 * Hồi quy: trên Android, ngoại lệ không xử lý trong coroutine nền làm app crash (trên JVM chỉ in ra stderr),
 * nên test phải gắn bộ xử lý ngoại lệ vào phạm vi để bắt chúng.
 */
class AutosaveCoordinatorCloseTest {
    private fun addFrame(s: EditorState): EditorState {
        val (id, e) = s.newId()
        return e.execute(CreateNode(Frame(id, "F", Rect(0f, 0f, 100f, 100f), Paint.Solid(ColorArgb.WHITE)), null))
    }

    private class Rig {
        val repo = ProjectRepository(FakeProjectStore())
        val uncaught = CopyOnWriteArrayList<Throwable>()
        val base = EditorState(Document(name = "T"))
        val id: String = runBlocking { repo.create("T", base.document) }
        val co = AutosaveCoordinator(
            repo,
            id,
            base.log.size,
            60_000L,
            {},
            CoroutineScope(SupervisorJob() + Dispatchers.IO + CoroutineExceptionHandler { _, e -> uncaught.add(e) }),
        )
    }

    @Test
    fun closeWhileWorkerIsIdleLeavesNoUncaughtException() = runBlocking<Unit> {
        val r = Rig()
        r.co.submit(addFrame(r.base))
        withTimeout(5_000) { r.co.flushAndAwait() }
        r.co.close()
        delay(300)
        assertTrue("ngoại lệ không xử lý: ${r.uncaught}", r.uncaught.isEmpty())
    }

    @Test
    fun closeCompletesPendingFlushRequests() = runBlocking<Unit> {
        val r = Rig()
        val pending = r.co.requestFlush()
        r.co.close()
        withTimeout(2_000) { pending.await() }
        delay(300)
        assertTrue("ngoại lệ không xử lý: ${r.uncaught}", r.uncaught.isEmpty())
    }

    @Test
    fun submitAndFlushAfterCloseDoNotThrow() = runBlocking<Unit> {
        val r = Rig()
        r.co.close()
        r.co.submit(addFrame(r.base))
        r.co.flush()
        delay(300)
        assertTrue("ngoại lệ không xử lý: ${r.uncaught}", r.uncaught.isEmpty())
    }
}
