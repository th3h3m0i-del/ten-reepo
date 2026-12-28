package dev.bosz.ctrlui.core.model

@JvmInline
value class ScreenId(val value: String) {
    init { require(value.isNotBlank()) { "ScreenId must not be blank" } }
}

@JvmInline
value class NodeId(val value: String) {
    init { require(value.isNotBlank()) { "NodeId must not be blank" } }
}

@JvmInline
value class FlowId(val value: String) {
    init { require(value.isNotBlank()) { "FlowId must not be blank" } }
}

@JvmInline
value class TransitionId(val value: String) {
    init { require(value.isNotBlank()) { "TransitionId must not be blank" } }
}

@JvmInline
value class ActionId(val value: String) {
    init { require(value.isNotBlank()) { "ActionId must not be blank" } }
}

@JvmInline
value class TemplateId(val value: String) {
    init { require(value.isNotBlank()) { "TemplateId must not be blank" } }
}

@JvmInline
value class SimulationId(val value: String) {
    init { require(value.isNotBlank()) { "SimulationId must not be blank" } }
}

@JvmInline
value class ObservationId(val value: String) {
    init { require(value.isNotBlank()) { "ObservationId must not be blank" } }
}
