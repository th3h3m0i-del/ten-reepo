package dev.bosz.ceilingcanvas.storage.selftest

import android.content.Context
import android.os.SystemClock
import androidx.room3.Room
import androidx.room3.withWriteTransaction
import androidx.sqlite.driver.AndroidSQLiteDriver
import dev.bosz.ceilingcanvas.commands.CreateNode
import dev.bosz.ceilingcanvas.commands.DeleteNode
import dev.bosz.ceilingcanvas.commands.EditorState
import dev.bosz.ceilingcanvas.commands.LogEvent
import dev.bosz.ceilingcanvas.commands.MoveNode
import dev.bosz.ceilingcanvas.commands.ResizeNode
import dev.bosz.ceilingcanvas.commands.SetPaint
import dev.bosz.ceilingcanvas.model.ColorArgb
import dev.bosz.ceilingcanvas.model.Dim
import dev.bosz.ceilingcanvas.model.Document
import dev.bosz.ceilingcanvas.model.DocumentJson
import dev.bosz.ceilingcanvas.model.Frame
import dev.bosz.ceilingcanvas.model.Paint
import dev.bosz.ceilingcanvas.model.Rect
import dev.bosz.ceilingcanvas.model.RectNode
import dev.bosz.ceilingcanvas.model.TextNode
import dev.bosz.ceilingcanvas.model.TokenSet
import dev.bosz.ceilingcanvas.model.TokenValue
import dev.bosz.ceilingcanvas.storage.LoadResult
import dev.bosz.ceilingcanvas.storage.LoadSource
import dev.bosz.ceilingcanvas.storage.ProjectRepository
import dev.bosz.ceilingcanvas.storage.db.CanvasDatabase
import dev.bosz.ceilingcanvas.storage.db.EventEntity
import dev.bosz.ceilingcanvas.storage.db.RoomProjectStore
import org.json.JSONArray
import org.json.JSONObject

/** Tự kiểm tra lưu trữ Room thật trên máy (chỉ bản debug). Dùng cơ sở dữ liệu riêng canvas-selftest.db. */
object StorageSelfTest {
    const val DB_NAME = "canvas-selftest.db"
    private const val ID_PERSIST = "st-persist"
    private const val ID_COMPACT = "st-compact"
    private const val ID_BIG = "st-big"
    private const val ID_CASCADE = "st-cascade"

    private fun open(context: Context): CanvasDatabase =
        Room.databaseBuilder<CanvasDatabase>(context.applicationContext, DB_NAME)
            .setDriver(AndroidSQLiteDriver())
            .build()

    private fun initialDoc(): Document {
        val tokens = TokenSet()
            .with("color.primary", TokenValue.ColorToken(ColorArgb.fromHex("#1E88E5")))
            .with("space.m", TokenValue.DimensionToken(16f))
        return Document(name = "Mẫu", tokens = tokens)
    }

    private fun buildSession(): EditorState {
        var s = EditorState(initialDoc())
        val (f, s1) = s.newId()
        s = s1.execute(CreateNode(Frame(f, "Màn hình", Rect(0f, 0f, 394f, 853f), Paint.Solid(ColorArgb.WHITE)), null))
        val (r, s2) = s.newId()
        s = s2.execute(
            CreateNode(RectNode(r, "Nút", Rect(20.5f, 40f, 200f, 100f), Paint.TokenRef("color.primary"), Dim.Ref("space.m")), f),
        )
        val (t, s3) = s.newId()
        s = s3.execute(
            CreateNode(TextNode(t, "Tiêu đề", Rect(24f, 48f, 120f, 24f), "Xin chào", Paint.Solid(ColorArgb.BLACK), Dim.Fixed(18f)), f),
        )
        s = s.execute(MoveNode(r, 30.25f, 60f))
        s = s.execute(ResizeNode(r, 180f, 90f))
        s = s.execute(SetPaint(t, Paint.TokenRef("color.primary")))
        s = s.undo()
        s = s.redo()
        s = s.execute(SetPaint(r, null))
        s = s.execute(DeleteNode(t))
        s = s.undo()
        return s
    }

    private fun buildBig(moves: Int): EditorState {
        var s = EditorState(initialDoc())
        val (f, s1) = s.newId()
        s = s1.execute(CreateNode(Frame(f, "Màn hình", Rect(0f, 0f, 394f, 853f), Paint.Solid(ColorArgb.WHITE)), null))
        for (i in 1..moves) s = s.execute(MoveNode(f, (i % 50).toFloat(), (i % 70).toFloat()))
        return s
    }

    private fun enc(d: Document): String = DocumentJson.encode(d)

    private fun describe(r: LoadResult): String = when (r) {
        is LoadResult.Loaded -> "Loaded(${r.source}, note=${r.note}, log=${r.state.log.size})"
        LoadResult.NotFound -> "NotFound"
        is LoadResult.Unreadable -> "Unreadable(${r.reason})"
    }

    suspend fun run(context: Context, phase: String): String {
        val out = JSONObject().put("mode", "storage-selftest").put("phase", phase)
        val checks = JSONArray()
        val timings = JSONObject()
        val rec: (String, Boolean, String) -> Unit = { name, ok, detail ->
            checks.put(JSONObject().put("name", name).put("ok", ok).put("detail", detail.take(300)))
        }
        try {
            when (phase) {
                "write" -> {
                    context.deleteDatabase(DB_NAME)
                    val db = open(context)
                    try {
                        write(db, rec, timings)
                    } finally {
                        db.close()
                    }
                }
                "verify" -> {
                    val path = context.getDatabasePath(DB_NAME)
                    rec("db-file-exists", path.exists(), path.path)
                    val db = open(context)
                    try {
                        verify(db, rec, timings)
                    } finally {
                        db.close()
                    }
                }
                "cleanup" -> {
                    val deleted = context.deleteDatabase(DB_NAME)
                    val dbDir = context.getDatabasePath(DB_NAME).parentFile
                    dbDir?.listFiles { f -> f.name.startsWith(DB_NAME) }?.forEach { it.delete() }
                    val left = dbDir?.listFiles { f -> f.name.startsWith(DB_NAME) }?.map { it.name } ?: emptyList()
                    rec("deleted", deleted && !context.getDatabasePath(DB_NAME).exists(), "deleted=$deleted")
                    rec("no-leftover-files", left.isEmpty(), "left=$left")
                }
                else -> rec("phase-known", false, "phase lạ: $phase")
            }
        } catch (t: Throwable) {
            rec("no-exception", false, "${t::class.java.simpleName}: ${t.message}")
        }
        val failed = JSONArray()
        for (i in 0 until checks.length()) {
            val c = checks.getJSONObject(i)
            if (!c.getBoolean("ok")) failed.put(c.getString("name"))
        }
        out.put("overall", if (failed.length() == 0 && checks.length() > 0) "PASS" else "FAIL")
        out.put("checks", checks).put("failed", failed).put("timings", timings)
        return out.toString()
    }

    private suspend fun write(db: CanvasDatabase, rec: (String, Boolean, String) -> Unit, timings: JSONObject) {
        val projects = db.projectDao()
        val events = db.eventDao()
        val store = RoomProjectStore(db)
        var t = 1_700_000_000_000L
        val clock = { t += 1000L; t }
        fun repo(id: String) = ProjectRepository(store, clock, { id })
        val s = buildSession()

        rec("empty-at-start", store.summaries().isEmpty(), "summaries=${store.summaries().size}")

        val id1 = repo(ID_PERSIST).create("persist", initialDoc())
        val a1 = repo(id1).append(id1, s.log)
        rec("append-count", a1.eventCount == s.log.size && !a1.needsCompaction, "count=${a1.eventCount} expected=${s.log.size}")
        rec("save-snapshot", repo(id1).saveSnapshot(id1, s.document, s.log.size), "")
        val l1 = repo(id1).load(id1)
        val ok1 = l1 is LoadResult.Loaded && l1.source == LoadSource.REPLAY && l1.note == null &&
            enc(l1.state.document) == enc(s.document) && l1.state.undoStack.size == s.undoStack.size &&
            l1.state.redoStack.size == s.redoStack.size && l1.state.log == s.log
        rec("load-replay-matches", ok1, describe(l1))

        val dup = runCatching { repo(ID_PERSIST).create("dup", initialDoc()) }
        rec("duplicate-id-aborts", dup.isFailure, dup.exceptionOrNull()?.let { it::class.java.simpleName } ?: "không lỗi")
        rec("duplicate-keeps-original", store.summaries().first { it.id == id1 }.name == "persist", "")

        val miss = runCatching { repo("x").append("st-missing", s.log.take(2)) }
        rec("append-missing-fails", miss.isFailure, miss.exceptionOrNull()?.let { it::class.java.simpleName } ?: "không lỗi")
        rec("append-missing-leaves-no-rows", events.count("st-missing") == 0, "count=${events.count("st-missing")}")

        val ghost = runCatching { events.insertAll(listOf(EventEntity("ghost", 0, "{}"))) }
        if (ghost.isSuccess) events.deleteAll("ghost")
        rec("fk-rejects-orphan-event", ghost.isFailure, ghost.exceptionOrNull()?.let { it::class.java.simpleName } ?: "FK không được bật")

        val idC = repo(ID_CASCADE).create("cascade", initialDoc())
        repo(idC).append(idC, s.log.take(4))
        rec("cascade-events-before-delete", events.count(idC) == 4, "count=${events.count(idC)}")
        rec("delete-project", repo(idC).delete(idC), "")
        rec("cascade-removes-events", events.count(idC) == 0, "count=${events.count(idC)}")
        rec("delete-missing-returns-false", !repo(idC).delete(idC), "")

        val before = store.summaries().first { it.id == id1 }
        val rb = runCatching {
            db.withWriteTransaction<Unit> {
                projects.rename(id1, "rolled-back", 1L)
                throw IllegalStateException("rollback")
            }
        }
        val after = store.summaries().first { it.id == id1 }
        rec(
            "transaction-rolls-back",
            rb.isFailure && after.name == before.name && after.updatedAtEpochMs == before.updatedAtEpochMs,
            "name=${after.name} updatedAt=${after.updatedAtEpochMs}",
        )

        val idK = repo(ID_COMPACT).create("compact", initialDoc())
        repo(idK).append(idK, s.log)
        rec("compact", repo(idK).compact(idK, s.document), "")
        rec("compact-clears-events", events.count(idK) == 0, "count=${events.count(idK)}")
        val lk = repo(idK).load(idK)
        rec(
            "compact-load",
            lk is LoadResult.Loaded && lk.source == LoadSource.REPLAY && enc(lk.state.document) == enc(s.document) && lk.state.log.isEmpty(),
            describe(lk),
        )
        val fid = s.document.frames.first().id
        val an = repo(idK).append(idK, listOf(LogEvent.Executed(MoveNode(fid, 7f, 8f))))
        rec("append-after-compact-restarts-seq", an.eventCount == 1, "count=${an.eventCount}")

        rec("rename", repo(id1).rename(id1, "persist-renamed"), "")
        rec("rename-missing-returns-false", !repo(id1).rename("st-none", "x"), "")
        rec("summaries-ordered-by-update", store.summaries().first().id == id1, "first=${store.summaries().first().id}")

        val big = buildBig(1000)
        val idB = repo(ID_BIG).create("big", initialDoc())
        val t0 = SystemClock.elapsedRealtime()
        val ab = repo(idB).append(idB, big.log)
        timings.put("append1001Ms", SystemClock.elapsedRealtime() - t0)
        rec("big-append", ab.eventCount == 1001 && ab.needsCompaction, "count=${ab.eventCount} needsCompaction=${ab.needsCompaction}")
        rec("big-snapshot", repo(idB).saveSnapshot(idB, big.document, big.log.size), "")
        val t1 = SystemClock.elapsedRealtime()
        val lb = repo(idB).load(idB)
        timings.put("load1001Ms", SystemClock.elapsedRealtime() - t1)
        rec(
            "big-load-replay",
            lb is LoadResult.Loaded && lb.source == LoadSource.REPLAY && lb.note == null &&
                enc(lb.state.document) == enc(big.document) && lb.state.log.size == 1001,
            describe(lb),
        )
        rec("events-persisted-count", events.count(id1) == s.log.size && events.count(idK) == 1 && events.count(idB) == 1001, "")
    }

    private suspend fun verify(db: CanvasDatabase, rec: (String, Boolean, String) -> Unit, timings: JSONObject) {
        val store = RoomProjectStore(db)
        val events = db.eventDao()
        val repo = ProjectRepository(store)
        val s = buildSession()
        val sums = store.summaries().associateBy { it.id }

        rec("projects-present", sums.keys == setOf(ID_PERSIST, ID_COMPACT, ID_BIG), "ids=${sums.keys.sorted()}")
        rec(
            "names-preserved",
            sums[ID_PERSIST]?.name == "persist-renamed" && sums[ID_COMPACT]?.name == "compact" && sums[ID_BIG]?.name == "big",
            "names=${sums.values.map { it.name }.sorted()}",
        )
        rec("cascaded-project-absent", !sums.containsKey(ID_CASCADE) && events.count(ID_CASCADE) == 0, "")
        rec("orphan-absent", events.count("ghost") == 0 && events.count("st-missing") == 0, "")

        val l1 = repo.load(ID_PERSIST)
        rec(
            "persist-reloads-identical",
            l1 is LoadResult.Loaded && l1.source == LoadSource.REPLAY && l1.note == null &&
                enc(l1.state.document) == enc(s.document) && l1.state.undoStack.size == s.undoStack.size && l1.state.log == s.log,
            describe(l1),
        )

        val lk = repo.load(ID_COMPACT)
        val fid = s.document.frames.first().id
        rec(
            "compact-reloads-with-moved-frame",
            lk is LoadResult.Loaded && lk.source == LoadSource.REPLAY && lk.state.log.size == 1 &&
                lk.state.document.find(fid)?.bounds?.x == 7f,
            describe(lk),
        )

        val big = buildBig(1000)
        val t1 = SystemClock.elapsedRealtime()
        val lb = repo.load(ID_BIG)
        timings.put("load1001AfterReopenMs", SystemClock.elapsedRealtime() - t1)
        rec(
            "big-reloads-identical",
            lb is LoadResult.Loaded && lb.source == LoadSource.REPLAY && lb.note == null &&
                enc(lb.state.document) == enc(big.document) && lb.state.log.size == 1001,
            describe(lb),
        )
        rec(
            "event-counts",
            events.count(ID_PERSIST) == s.log.size && events.count(ID_COMPACT) == 1 && events.count(ID_BIG) == 1001,
            "persist=${events.count(ID_PERSIST)} compact=${events.count(ID_COMPACT)} big=${events.count(ID_BIG)}",
        )
    }
}
