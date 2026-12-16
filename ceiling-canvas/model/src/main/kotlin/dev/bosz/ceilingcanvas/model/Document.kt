package dev.bosz.ceilingcanvas.model

/** Tài liệu bất biến. Mọi thao tác trả về tài liệu mới, tài liệu cũ không đổi. Thứ tự danh sách là thứ tự xếp lớp (cuối cùng nằm trên cùng). */
data class Document(
    val name: String,
    val frames: List<Frame> = emptyList(),
    val tokens: TokenSet = TokenSet(),
    val nextSeq: Long = 1L,
    val schema: Int = SCHEMA_VERSION,
) {
    init {
        require(nextSeq >= 1L) { "nextSeq phải >= 1" }
    }

    /** Cấp ID tất định theo bộ đếm: cùng tài liệu thì cùng ID. */
    fun allocateId(): Pair<NodeId, Document> = NodeId("n$nextSeq") to copy(nextSeq = nextSeq + 1L)

    /** Duyệt theo thứ tự trước (nút cha rồi con). */
    fun allNodes(): List<Node> {
        val out = ArrayList<Node>()
        fun walk(n: Node) {
            out.add(n)
            if (n is Frame) n.children.forEach { walk(it) }
        }
        frames.forEach { walk(it) }
        return out
    }

    fun find(id: NodeId): Node? = allNodes().firstOrNull { it.id == id }

    fun parentOf(id: NodeId): Frame? {
        fun search(f: Frame): Frame? {
            for (c in f.children) {
                if (c.id == id) return f
                if (c is Frame) {
                    val inner = search(c)
                    if (inner != null) return inner
                }
            }
            return null
        }
        for (f in frames) {
            val hit = search(f)
            if (hit != null) return hit
        }
        return null
    }

    fun insert(node: Node, parent: NodeId?, index: Int? = null): Document {
        val existing = allNodes().map { it.id }.toSet()
        val incoming = ArrayList<NodeId>()
        fun collect(n: Node) {
            incoming.add(n.id)
            if (n is Frame) n.children.forEach { collect(it) }
        }
        collect(node)
        if (incoming.toSet().size != incoming.size) throw ModelException("ID trùng trong nhánh cần chèn")
        for (id in incoming) {
            if (id in existing) throw ModelException("ID đã tồn tại: $id")
        }
        if (parent == null) {
            if (node !is Frame) throw ModelException("Chỉ Frame được đặt trực tiếp trên canvas")
            return copy(frames = insertAt(frames, node, index))
        }
        return update(parent) { p ->
            if (p !is Frame) throw ModelException("Nút cha $parent không phải Frame")
            p.copy(children = insertAt(p.children, node, index))
        }
    }

    fun update(id: NodeId, change: (Node) -> Node): Document {
        val updated = updateIn(frames, id, change) ?: throw ModelException("Không tìm thấy nút $id")
        val newFrames = updated.map { it as? Frame ?: throw ModelException("Nút gốc phải là Frame") }
        return copy(frames = newFrames)
    }

    fun remove(id: NodeId): Document {
        val kept = removeIn(frames, id) ?: throw ModelException("Không tìm thấy nút $id")
        val newFrames = kept.map { it as? Frame ?: throw ModelException("Nút gốc phải là Frame") }
        return copy(frames = newFrames)
    }

    fun resolveColor(paint: Paint?): ColorArgb? = when (paint) {
        null -> null
        is Paint.Solid -> paint.color
        is Paint.TokenRef -> (tokens.entries[paint.name] as? TokenValue.ColorToken)?.color
    }

    fun resolveDim(dim: Dim): Float? = when (dim) {
        is Dim.Fixed -> dim.dp
        is Dim.Ref -> (tokens.entries[dim.name] as? TokenValue.DimensionToken)?.dp
    }

    /** Trả về danh sách vấn đề (rỗng nghĩa là hợp lệ): ID trùng, ID vượt nextSeq, tham chiếu token thiếu hoặc sai loại. */
    fun validate(): List<String> {
        val problems = ArrayList<String>()
        val seen = HashSet<NodeId>()
        for (n in allNodes()) {
            if (!seen.add(n.id)) problems.add("ID trùng: ${n.id}")
            val seq = n.id.value.removePrefix("n").toLongOrNull()
            if (n.id.value.startsWith("n") && seq != null && seq >= nextSeq) {
                problems.add("ID ${n.id} không nhỏ hơn nextSeq=$nextSeq")
            }
            for (p in paintsOf(n)) {
                if (p is Paint.TokenRef && resolveColor(p) == null) {
                    problems.add("Token màu không tồn tại hoặc sai loại: ${p.name} (nút ${n.id})")
                }
            }
            for (d in dimsOf(n)) {
                if (d is Dim.Ref && resolveDim(d) == null) {
                    problems.add("Token độ dài không tồn tại hoặc sai loại: ${d.name} (nút ${n.id})")
                }
            }
        }
        return problems
    }

    companion object {
        const val SCHEMA_VERSION = 1
    }
}

private fun paintsOf(n: Node): List<Paint> = when (n) {
    is Frame -> listOfNotNull(n.fill)
    is RectNode -> listOfNotNull(n.fill)
    is TextNode -> listOf(n.color)
}

private fun dimsOf(n: Node): List<Dim> = when (n) {
    is Frame -> emptyList()
    is RectNode -> listOf(n.cornerRadius)
    is TextNode -> listOf(n.fontSize)
}

private fun <T> insertAt(list: List<T>, item: T, index: Int?): List<T> {
    val i = index ?: list.size
    if (i < 0 || i > list.size) throw ModelException("Chỉ số chèn ngoài phạm vi: $i")
    val out = ArrayList<T>(list.size + 1)
    out.addAll(list.subList(0, i))
    out.add(item)
    out.addAll(list.subList(i, list.size))
    return out
}

private fun updateIn(nodes: List<Node>, id: NodeId, change: (Node) -> Node): List<Node>? {
    var hit = false
    val result: List<Node> = nodes.map { n ->
        when {
            n.id == id -> {
                val replaced = change(n)
                if (replaced.id != id) throw ModelException("Không được đổi ID khi cập nhật: $id")
                hit = true
                replaced
            }
            n is Frame -> {
                val inner = updateIn(n.children, id, change)
                if (inner != null) {
                    hit = true
                    n.copy(children = inner)
                } else {
                    n
                }
            }
            else -> n
        }
    }
    return if (hit) result else null
}

private fun removeIn(nodes: List<Node>, id: NodeId): List<Node>? {
    var hit = false
    val out = ArrayList<Node>(nodes.size)
    for (n in nodes) {
        if (n.id == id) {
            hit = true
            continue
        }
        if (n is Frame) {
            val inner = removeIn(n.children, id)
            if (inner != null) {
                hit = true
                out.add(n.copy(children = inner))
                continue
            }
        }
        out.add(n)
    }
    return if (hit) out else null
}
