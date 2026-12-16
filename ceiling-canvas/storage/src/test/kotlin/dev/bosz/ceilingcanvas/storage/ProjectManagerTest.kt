package dev.bosz.ceilingcanvas.storage

import dev.bosz.ceilingcanvas.commands.CommandJson
import dev.bosz.ceilingcanvas.commands.CreateNode
import dev.bosz.ceilingcanvas.commands.EditorState
import dev.bosz.ceilingcanvas.model.ColorArgb
import dev.bosz.ceilingcanvas.model.Document
import dev.bosz.ceilingcanvas.model.Frame
import dev.bosz.ceilingcanvas.model.Paint
import dev.bosz.ceilingcanvas.model.Rect
import kotlinx.coroutines.runBlocking
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotEquals
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test
import java.util.concurrent.CopyOnWriteArrayList

class ProjectManagerTest {
    private class Rig {
        val store = FakeProjectStore()
        val repo = ProjectRepository(store)
        val problems = CopyOnWriteArrayList<String>()
        val manager = ProjectManager(repo, { Document(name = "Mẫu") }, 60_000L, { problems.add(it) })

        suspend fun events(id: String): Int = (repo.load(id) as LoadResult.Loaded).state.log.size
    }

    private fun addFrame(s: EditorState): EditorState {
        val (id, e) = s.newId()
        return e.execute(CreateNode(Frame(id, "F", Rect(0f, 0f, 100f, 100f), Paint.Solid(ColorArgb.WHITE)), null))
    }

    @Test
    fun startCreatesDemoProjectWhenEmpty() = runBlocking<Unit> {
        val r = Rig()
        try {
            val p = r.manager.start()
            assertEquals(p.id, r.manager.currentId)
            assertEquals(1, r.manager.list().size)
            assertTrue(p.state.log.isEmpty())
        } finally {
            r.manager.close()
        }
    }

    @Test
    fun createFlushesPendingEventsOfPreviousProject() = runBlocking<Unit> {
        val r = Rig()
        try {
            val p1 = r.manager.start()
            r.manager.submit(addFrame(p1.state))
            val p2 = r.manager.create()
            assertEquals(1, r.events(p1.id))
            assertEquals(p2.id, r.manager.currentId)
            assertEquals(2, r.manager.list().size)
        } finally {
            r.manager.close()
        }
    }

    @Test
    fun openSwitchesAndAutosavesTheNewProjectOnly() = runBlocking<Unit> {
        val r = Rig()
        try {
            val p1 = r.manager.start()
            val p2 = r.manager.create()
            val o = r.manager.open(p1.id)!!
            assertEquals(p1.id, o.id)
            assertEquals(p1.id, r.manager.currentId)
            r.manager.submit(addFrame(o.state))
            r.manager.flushAndWait()
            assertEquals(1, r.events(p1.id))
            assertEquals(0, r.events(p2.id))
        } finally {
            r.manager.close()
        }
    }

    @Test
    fun openingCurrentProjectReturnsNull() = runBlocking<Unit> {
        val r = Rig()
        try {
            val p1 = r.manager.start()
            assertNull(r.manager.open(p1.id))
            assertEquals(p1.id, r.manager.currentId)
        } finally {
            r.manager.close()
        }
    }

    @Test
    fun openFailureKeepsCurrentProjectAndAutosave() = runBlocking<Unit> {
        val r = Rig()
        try {
            val p1 = r.manager.start()
            r.store.create(ProjectRow("bad", "Hỏng", 1L, 1L, -1, CommandJson.SCHEMA_VERSION, "{}", "{}", 0))
            assertNull(r.manager.open("bad"))
            assertEquals(p1.id, r.manager.currentId)
            assertFalse(r.problems.isEmpty())
            r.manager.submit(addFrame(p1.state))
            r.manager.flushAndWait()
            assertEquals(1, r.events(p1.id))
        } finally {
            r.manager.close()
        }
    }

    @Test
    fun renameTrimsAndRejectsBlankNames() = runBlocking<Unit> {
        val r = Rig()
        try {
            val p = r.manager.start()
            assertTrue(r.manager.rename(p.id, "  Mới  "))
            assertEquals("Mới", r.manager.list().first { it.id == p.id }.name)
            assertFalse(r.manager.rename(p.id, "   "))
            assertEquals("Mới", r.manager.list().first { it.id == p.id }.name)
        } finally {
            r.manager.close()
        }
    }

    @Test
    fun createNamesProjectsSequentially() = runBlocking<Unit> {
        val r = Rig()
        try {
            r.manager.start()
            r.manager.create()
            r.manager.create()
            assertEquals(setOf("Mẫu", "Dự án 2", "Dự án 3"), r.manager.list().map { it.name }.toSet())
        } finally {
            r.manager.close()
        }
    }

    @Test
    fun deletingAnotherProjectKeepsCurrent() = runBlocking<Unit> {
        val r = Rig()
        try {
            val p1 = r.manager.start()
            val p2 = r.manager.create()
            val res = r.manager.delete(p1.id)
            assertTrue(res.deleted)
            assertNull(res.replacement)
            assertEquals(p2.id, r.manager.currentId)
            assertEquals(1, r.manager.list().size)
        } finally {
            r.manager.close()
        }
    }

    @Test
    fun deletingCurrentSwitchesToRemainingProject() = runBlocking<Unit> {
        val r = Rig()
        try {
            val p1 = r.manager.start()
            val p2 = r.manager.create()
            val p3 = r.manager.create()
            val res = r.manager.delete(p3.id)
            assertTrue(res.deleted)
            val rep = res.replacement
            assertNotNull(rep)
            assertTrue(rep!!.id == p1.id || rep.id == p2.id)
            assertEquals(rep.id, r.manager.currentId)
            assertEquals(2, r.manager.list().size)
            assertTrue(r.repo.load(p3.id) is LoadResult.NotFound)
        } finally {
            r.manager.close()
        }
    }

    @Test
    fun deletingLastProjectCreatesReplacement() = runBlocking<Unit> {
        val r = Rig()
        try {
            val p1 = r.manager.start()
            val res = r.manager.delete(p1.id)
            val rep = res.replacement
            assertNotNull(rep)
            assertNotEquals(p1.id, rep!!.id)
            assertEquals(rep.id, r.manager.currentId)
            assertEquals(1, r.manager.list().size)
        } finally {
            r.manager.close()
        }
    }

    @Test
    fun deletingCurrentWithPendingEventsDoesNotThrow() = runBlocking<Unit> {
        val r = Rig()
        try {
            val p1 = r.manager.start()
            r.manager.submit(addFrame(p1.state))
            val res = r.manager.delete(p1.id)
            assertNotNull(res.replacement)
            assertTrue(r.repo.load(p1.id) is LoadResult.NotFound)
        } finally {
            r.manager.close()
        }
    }

    @Test
    fun autosaveWorksOnReplacementAfterDelete() = runBlocking<Unit> {
        val r = Rig()
        try {
            val p1 = r.manager.start()
            val rep = r.manager.delete(p1.id).replacement!!
            r.manager.submit(addFrame(rep.state))
            r.manager.flushAndWait()
            assertEquals(1, r.events(rep.id))
        } finally {
            r.manager.close()
        }
    }
}
