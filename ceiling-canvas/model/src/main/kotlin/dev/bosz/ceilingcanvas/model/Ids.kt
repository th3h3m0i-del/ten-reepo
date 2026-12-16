package dev.bosz.ceilingcanvas.model

class ModelException(message: String) : IllegalArgumentException(message)

@JvmInline
value class NodeId(val value: String) {
    init {
        require(value.isNotBlank()) { "NodeId rỗng" }
    }

    override fun toString(): String = value
}
