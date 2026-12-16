package dev.bosz.ceilingcanvas.model

/**
 * Tuần tự hóa JSON tất định: thứ tự khóa cố định, token xếp theo tên, số theo dạng chuẩn, không khoảng trắng.
 * Cùng một tài liệu luôn cho cùng một chuỗi. decode kiểm schema, kiểu nút, màu và tham chiếu token.
 */
object DocumentJson {
    fun encode(doc: Document): String {
        val sb = StringBuilder()
        sb.append("{\"schema\":").append(doc.schema)
        sb.append(",\"name\":")
        str(sb, doc.name)
        sb.append(",\"nextSeq\":").append(doc.nextSeq)
        sb.append(",\"tokens\":{")
        var first = true
        for (name in doc.tokens.sortedNames()) {
            if (!first) sb.append(',')
            first = false
            str(sb, name)
            sb.append(':')
            when (val v = doc.tokens.entries.getValue(name)) {
                is TokenValue.ColorToken -> {
                    sb.append("{\"type\":\"color\",\"value\":")
                    str(sb, v.color.toHex())
                    sb.append('}')
                }
                is TokenValue.DimensionToken -> {
                    sb.append("{\"type\":\"dimension\",\"value\":").append(num(v.dp)).append('}')
                }
            }
        }
        sb.append("},\"frames\":[")
        doc.frames.forEachIndexed { i, f ->
            if (i > 0) sb.append(',')
            node(sb, f)
        }
        sb.append("]}")
        return sb.toString()
    }

    fun decode(json: String): Document {
        try {
            val root = Parser(json).parseRoot() as? Map<*, *> ?: throw ModelException("Gốc JSON phải là đối tượng")
            return readDoc(root)
        } catch (e: ModelException) {
            throw e
        } catch (e: RuntimeException) {
            throw ModelException("JSON không hợp lệ: ${e.message}")
        }
    }

    fun quote(s: String): String {
        val sb = StringBuilder()
        str(sb, s)
        return sb.toString()
    }

    fun number(v: Float): String = num(v)

    fun encodeNode(n: Node): String {
        val sb = StringBuilder()
        node(sb, n)
        return sb.toString()
    }

    fun encodePaint(p: Paint?): String {
        val sb = StringBuilder()
        paint(sb, p)
        return sb.toString()
    }

    fun decodeNode(o: JsonObject): Node = guard { readNode(o) }

    fun decodePaint(raw: Any?): Paint? = guard { readPaint(raw) }

    fun parseObject(json: String): JsonObject = guard {
        JsonObject(Parser(json).parseRoot() as? Map<*, *> ?: throw ModelException("Gốc JSON phải là đối tượng"))
    }

    fun parseArray(json: String): List<JsonObject> = guard {
        val root = Parser(json).parseRoot() as? List<*> ?: throw ModelException("Gốc JSON phải là mảng")
        root.map { item -> JsonObject(item as? Map<*, *> ?: throw ModelException("Phần tử mảng không phải đối tượng")) }
    }

    private fun <T> guard(block: () -> T): T {
        try {
            return block()
        } catch (e: ModelException) {
            throw e
        } catch (e: RuntimeException) {
            throw ModelException("JSON không hợp lệ: ${e.message}")
        }
    }

    internal fun num(v: Float): String {
        require(v.isFinite()) { "Số không hữu hạn: $v" }
        return if (v == Math.rint(v.toDouble()).toFloat() && Math.abs(v) < 1.0e7f) {
            v.toLong().toString()
        } else {
            v.toString()
        }
    }

    private fun str(sb: StringBuilder, s: String) {
        sb.append('"')
        for (ch in s) {
            when {
                ch == '"' -> sb.append("\\\"")
                ch == '\\' -> sb.append("\\\\")
                ch == '\n' -> sb.append("\\n")
                ch == '\r' -> sb.append("\\r")
                ch == '\t' -> sb.append("\\t")
                ch.code < 0x20 -> sb.append("\\u").append(ch.code.toString(16).padStart(4, '0'))
                else -> sb.append(ch)
            }
        }
        sb.append('"')
    }

    private fun paint(sb: StringBuilder, p: Paint?) {
        when (p) {
            null -> sb.append("null")
            is Paint.Solid -> {
                sb.append("{\"solid\":")
                str(sb, p.color.toHex())
                sb.append('}')
            }
            is Paint.TokenRef -> {
                sb.append("{\"token\":")
                str(sb, p.name)
                sb.append('}')
            }
        }
    }

    private fun dim(sb: StringBuilder, d: Dim) {
        when (d) {
            is Dim.Fixed -> sb.append("{\"dp\":").append(num(d.dp)).append('}')
            is Dim.Ref -> {
                sb.append("{\"token\":")
                str(sb, d.name)
                sb.append('}')
            }
        }
    }

    private fun common(sb: StringBuilder, n: Node) {
        sb.append(",\"id\":")
        str(sb, n.id.value)
        sb.append(",\"name\":")
        str(sb, n.name)
        sb.append(",\"x\":").append(num(n.bounds.x))
        sb.append(",\"y\":").append(num(n.bounds.y))
        sb.append(",\"w\":").append(num(n.bounds.width))
        sb.append(",\"h\":").append(num(n.bounds.height))
    }

    private fun node(sb: StringBuilder, n: Node) {
        when (n) {
            is Frame -> {
                sb.append("{\"type\":\"frame\"")
                common(sb, n)
                sb.append(",\"fill\":")
                paint(sb, n.fill)
                sb.append(",\"children\":[")
                n.children.forEachIndexed { i, c ->
                    if (i > 0) sb.append(',')
                    node(sb, c)
                }
                sb.append("]}")
            }
            is RectNode -> {
                sb.append("{\"type\":\"rect\"")
                common(sb, n)
                sb.append(",\"fill\":")
                paint(sb, n.fill)
                sb.append(",\"cornerRadius\":")
                dim(sb, n.cornerRadius)
                sb.append('}')
            }
            is TextNode -> {
                sb.append("{\"type\":\"text\"")
                common(sb, n)
                sb.append(",\"text\":")
                str(sb, n.text)
                sb.append(",\"color\":")
                paint(sb, n.color)
                sb.append(",\"fontSize\":")
                dim(sb, n.fontSize)
                sb.append('}')
            }
        }
    }

    private fun readDoc(root: Map<*, *>): Document {
        val j = JsonObject(root)
        val schema = j.l("schema").toInt()
        if (schema != Document.SCHEMA_VERSION) throw ModelException("Phiên bản schema không hỗ trợ: $schema")
        val tokenObj = j.obj("tokens")
        val entries = LinkedHashMap<String, TokenValue>()
        for (k in tokenObj.keys()) {
            val t = tokenObj.obj(k)
            entries[k] = when (val type = t.str("type")) {
                "color" -> TokenValue.ColorToken(ColorArgb.fromHex(t.str("value")))
                "dimension" -> TokenValue.DimensionToken(t.f("value"))
                else -> throw ModelException("Loại token không hỗ trợ: $type")
            }
        }
        val frames = j.arr("frames").map { item ->
            val node = readNode(JsonObject(item as? Map<*, *> ?: throw ModelException("Phần tử frames không phải đối tượng")))
            node as? Frame ?: throw ModelException("Nút gốc phải là Frame")
        }
        val doc = Document(
            name = j.str("name"),
            frames = frames,
            tokens = TokenSet(entries),
            nextSeq = j.l("nextSeq"),
            schema = schema,
        )
        val problems = doc.validate()
        if (problems.isNotEmpty()) throw ModelException("Tài liệu không hợp lệ: " + problems.joinToString("; "))
        return doc
    }

    private fun readNode(j: JsonObject): Node {
        val id = NodeId(j.str("id"))
        val name = j.str("name")
        val bounds = Rect(j.f("x"), j.f("y"), j.f("w"), j.f("h"))
        return when (val type = j.str("type")) {
            "frame" -> Frame(
                id,
                name,
                bounds,
                readPaint(j.raw("fill")),
                j.arr("children").map { c ->
                    readNode(JsonObject(c as? Map<*, *> ?: throw ModelException("Phần tử con không phải đối tượng")))
                },
            )
            "rect" -> RectNode(id, name, bounds, readPaint(j.raw("fill")), readDim(j.raw("cornerRadius")))
            "text" -> TextNode(
                id,
                name,
                bounds,
                j.str("text"),
                readPaint(j.raw("color")) ?: throw ModelException("Thiếu màu chữ"),
                readDim(j.raw("fontSize")),
            )
            else -> throw ModelException("Loại nút không hỗ trợ: $type")
        }
    }

    private fun readPaint(any: Any?): Paint? = when (any) {
        null -> null
        is Map<*, *> -> {
            val j = JsonObject(any)
            when {
                j.has("solid") -> Paint.Solid(ColorArgb.fromHex(j.str("solid")))
                j.has("token") -> Paint.TokenRef(j.str("token"))
                else -> throw ModelException("Paint không hợp lệ")
            }
        }
        else -> throw ModelException("Paint không hợp lệ")
    }

    private fun readDim(any: Any?): Dim = when (any) {
        is Map<*, *> -> {
            val j = JsonObject(any)
            when {
                j.has("dp") -> Dim.Fixed(j.f("dp"))
                j.has("token") -> Dim.Ref(j.str("token"))
                else -> throw ModelException("Độ dài không hợp lệ")
            }
        }
        else -> throw ModelException("Độ dài không hợp lệ")
    }
}

private class JsonNum(val raw: String)

class JsonObject internal constructor(private val m: Map<*, *>) {
    fun has(k: String): Boolean = m.containsKey(k)

    fun strOrNull(k: String): String? = if (m[k] == null) null else str(k)

    fun longOrNull(k: String): Long? = if (m[k] == null) null else l(k)

    fun raw(k: String): Any? = m[k]

    fun keys(): List<String> = m.keys.map { it as String }

    fun str(k: String): String = m[k] as? String ?: throw ModelException("Thiếu chuỗi '$k'")

    fun f(k: String): Float = (m[k] as? JsonNum)?.raw?.toFloat() ?: throw ModelException("Thiếu số '$k'")

    fun l(k: String): Long = (m[k] as? JsonNum)?.raw?.toLong() ?: throw ModelException("Thiếu số nguyên '$k'")

    fun obj(k: String): JsonObject = JsonObject(m[k] as? Map<*, *> ?: throw ModelException("Thiếu đối tượng '$k'"))

    fun arr(k: String): List<*> = m[k] as? List<*> ?: throw ModelException("Thiếu mảng '$k'")
}

private class Parser(private val s: String) {
    private var i = 0

    fun parseRoot(): Any? {
        val v = value()
        ws()
        if (i != s.length) fail("dữ liệu thừa sau JSON")
        return v
    }

    private fun fail(msg: String): Nothing = throw ModelException("JSON lỗi tại vị trí $i: $msg")

    private fun ws() {
        while (i < s.length && s[i].isWhitespace()) i++
    }

    private fun value(): Any? {
        ws()
        if (i >= s.length) fail("kết thúc đột ngột")
        val c = s[i]
        return when {
            c == '{' -> obj()
            c == '[' -> arr()
            c == '"' -> str()
            c == 't' -> lit("true", true)
            c == 'f' -> lit("false", false)
            c == 'n' -> lit("null", null)
            c == '-' || c.isDigit() -> num()
            else -> fail("ký tự lạ '$c'")
        }
    }

    private fun lit(word: String, v: Any?): Any? {
        if (!s.startsWith(word, i)) fail("mong đợi $word")
        i += word.length
        return v
    }

    private fun obj(): Map<String, Any?> {
        i++
        val m = LinkedHashMap<String, Any?>()
        ws()
        if (i < s.length && s[i] == '}') {
            i++
            return m
        }
        while (true) {
            ws()
            if (i >= s.length || s[i] != '"') fail("mong đợi khóa chuỗi")
            val k = str()
            ws()
            if (i >= s.length || s[i] != ':') fail("mong đợi ':'")
            i++
            val v = value()
            if (m.containsKey(k)) fail("khóa trùng $k")
            m[k] = v
            ws()
            if (i >= s.length) fail("thiếu '}'")
            if (s[i] == ',') {
                i++
            } else if (s[i] == '}') {
                i++
                return m
            } else {
                fail("mong đợi ',' hoặc '}'")
            }
        }
    }

    private fun arr(): List<Any?> {
        i++
        val out = ArrayList<Any?>()
        ws()
        if (i < s.length && s[i] == ']') {
            i++
            return out
        }
        while (true) {
            out.add(value())
            ws()
            if (i >= s.length) fail("thiếu ']'")
            if (s[i] == ',') {
                i++
            } else if (s[i] == ']') {
                i++
                return out
            } else {
                fail("mong đợi ',' hoặc ']'")
            }
        }
    }

    private fun str(): String {
        i++
        val sb = StringBuilder()
        while (true) {
            if (i >= s.length) fail("chuỗi không đóng")
            val c = s[i++]
            if (c == '"') return sb.toString()
            if (c != '\\') {
                sb.append(c)
                continue
            }
            if (i >= s.length) fail("escape dở dang")
            when (val e = s[i++]) {
                '"' -> sb.append('"')
                '\\' -> sb.append('\\')
                '/' -> sb.append('/')
                'n' -> sb.append('\n')
                'r' -> sb.append('\r')
                't' -> sb.append('\t')
                'b' -> sb.append('\b')
                'f' -> sb.append('\u000C')
                'u' -> {
                    if (i + 4 > s.length) fail("escape u dở dang")
                    sb.append(s.substring(i, i + 4).toInt(16).toChar())
                    i += 4
                }
                else -> fail("escape lạ '$e'")
            }
        }
    }

    private fun num(): JsonNum {
        val start = i
        while (i < s.length && (s[i].isDigit() || s[i] in "+-.eE")) i++
        val raw = s.substring(start, i)
        if (raw.toDoubleOrNull() == null) fail("số không hợp lệ: $raw")
        return JsonNum(raw)
    }
}
