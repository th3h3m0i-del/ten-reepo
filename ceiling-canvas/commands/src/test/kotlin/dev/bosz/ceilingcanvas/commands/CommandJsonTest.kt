package dev.bosz.ceilingcanvas.commands

import dev.bosz.ceilingcanvas.model.ColorArgb
import dev.bosz.ceilingcanvas.model.Dim
import dev.bosz.ceilingcanvas.model.Document
import dev.bosz.ceilingcanvas.model.DocumentJson
import dev.bosz.ceilingcanvas.model.Frame
import dev.bosz.ceilingcanvas.model.NodeId
import dev.bosz.ceilingcanvas.model.Paint
import dev.bosz.ceilingcanvas.model.Rect
import dev.bosz.ceilingcanvas.model.RectNode
import dev.bosz.ceilingcanvas.model.TextNode
import dev.bosz.ceilingcanvas.model.TokenSet
import dev.bosz.ceilingcanvas.model.TokenValue
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Assert.fail
import org.junit.Test

class CommandJsonTest {
    private fun expectFailure(block: () -> Unit) {
        try {
            block()
        } catch (e: IllegalArgumentException) {
            return
        }
        fail("Mong đợi IllegalArgumentException (ModelException)")
    }

    private fun initial(): Document {
        val tokens = TokenSet()
            .with("color.primary", TokenValue.ColorToken(ColorArgb.fromHex("#1E88E5")))
            .with("space.m", TokenValue.DimensionToken(16f))
        return Document(name = "Mẫu", tokens = tokens)
    }

    private fun session(): EditorState {
        var s = EditorState(initial())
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

    @Test
    fun eachCommandRoundTrips() {
        val frame = Frame(
            NodeId("n1"),
            "Màn hình",
            Rect(0f, 0f, 394f, 853f),
            Paint.Solid(ColorArgb.WHITE),
            listOf(RectNode(NodeId("n2"), "Nút", Rect(1f, 2f, 3f, 4f), null, Dim.Fixed(0f))),
        )
        val commands = listOf<Command>(
            CreateNode(frame, null),
            CreateNode(RectNode(NodeId("n3"), "Nút", Rect(1.5f, 2f, 3f, 4f), Paint.TokenRef("color.primary"), Dim.Ref("space.m")), NodeId("n1"), 2),
            MoveNode(NodeId("n2"), 30.25f, -60f),
            ResizeNode(NodeId("n2"), 180f, 90.5f),
            SetPaint(NodeId("n2"), null),
            SetPaint(NodeId("n2"), Paint.Solid(ColorArgb.fromHex("#11223344"))),
            SetPaint(NodeId("n2"), Paint.TokenRef("color.primary")),
            DeleteNode(NodeId("n3")),
        )
        for (c in commands) {
            val json = CommandJson.encode(c)
            val back = CommandJson.decode(json)
            assertEquals(c, back)
            assertEquals(json, CommandJson.encode(back))
        }
    }

    @Test
    fun encodingIsExactAndDeterministic() {
        assertEquals("""{"t":"move","id":"n2","x":30.25,"y":60}""", CommandJson.encode(MoveNode(NodeId("n2"), 30.25f, 60f)))
        assertEquals("""{"t":"resize","id":"n2","w":180,"h":90}""", CommandJson.encode(ResizeNode(NodeId("n2"), 180f, 90f)))
        assertEquals("""{"t":"delete","id":"n3"}""", CommandJson.encode(DeleteNode(NodeId("n3"))))
        assertEquals("""{"t":"paint","id":"n2","paint":null}""", CommandJson.encode(SetPaint(NodeId("n2"), null)))
        val create = CommandJson.encode(CreateNode(RectNode(NodeId("n5"), "R", Rect(0f, 0f, 1f, 1f), null, Dim.Fixed(0f)), null))
        assertTrue(create.startsWith("""{"t":"create","node":{"type":"rect""""))
        assertTrue(create.endsWith(""","parent":null,"index":null}"""))
    }

    @Test
    fun eventsEncodeAndDecode() {
        assertEquals("""{"e":"undo"}""", CommandJson.encodeEvent(LogEvent.Undone))
        assertEquals("""{"e":"redo"}""", CommandJson.encodeEvent(LogEvent.Redone))
        val exec = LogEvent.Executed(DeleteNode(NodeId("n3")))
        assertEquals("""{"e":"exec","cmd":{"t":"delete","id":"n3"}}""", CommandJson.encodeEvent(exec))
        for (e in listOf(exec, LogEvent.Undone, LogEvent.Redone)) {
            assertEquals(e, CommandJson.decodeEvent(CommandJson.encodeEvent(e)))
        }
    }

    @Test
    fun logRoundTripAndReplayMatchesOriginal() {
        val state = session()
        val json = CommandJson.encodeLog(state.log)
        assertEquals(json, CommandJson.encodeLog(CommandJson.decodeLog(json)))
        val decoded = CommandJson.decodeLog(json)
        assertEquals(state.log, decoded)
        val replayed = EditorState.replay(initial(), decoded)
        assertEquals(DocumentJson.encode(state.document), DocumentJson.encode(replayed.document))
        assertEquals(state.undoStack.size, replayed.undoStack.size)
        assertEquals(state.redoStack.size, replayed.redoStack.size)
        assertEquals(state.log, replayed.log)
    }

    @Test
    fun decodingFailures() {
        val nodeJson = DocumentJson.encodeNode(RectNode(NodeId("n5"), "R", Rect(0f, 0f, 1f, 1f), null, Dim.Fixed(0f)))
        expectFailure { CommandJson.decode("""{"t":"explode","id":"n1"}""") }
        expectFailure { CommandJson.decode("{") }
        expectFailure { CommandJson.decode("""{"t":"delete"}""") }
        expectFailure { CommandJson.decode("""{"t":"delete","id":""}""") }
        expectFailure { CommandJson.decode("""{"t":"move","id":"n1","x":"a","y":1}""") }
        expectFailure { CommandJson.decode("""{"t":"move","id":"n1","x":1e999,"y":1}""") }
        expectFailure { CommandJson.decode("""{"t":"create","node":$nodeJson,"index":null}""") }
        expectFailure { CommandJson.decode("""{"t":"create","node":$nodeJson,"parent":null,"index":-1}""") }
        expectFailure { CommandJson.decode("""{"t":"create","node":$nodeJson,"parent":null,"index":1.5}""") }
        expectFailure { CommandJson.decode("""{"t":"paint","id":"n1"}""") }
        expectFailure { CommandJson.decodeEvent("""{"e":"rewind"}""") }
        expectFailure { CommandJson.decodeEvent("""{"e":"exec"}""") }
        expectFailure { CommandJson.decodeEvent("""{"e":"undo"} x""") }
    }

    @Test
    fun decodeLogRequiresArray() {
        expectFailure { CommandJson.decodeLog("""{"e":"undo"}""") }
        expectFailure { CommandJson.decodeLog("[1]") }
        assertEquals(emptyList<LogEvent>(), CommandJson.decodeLog("[]"))
    }

    @Test
    fun schemaVersionIsOne() {
        assertEquals(1, CommandJson.SCHEMA_VERSION)
    }
}
