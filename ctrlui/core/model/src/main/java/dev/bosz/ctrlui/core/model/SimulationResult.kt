package dev.bosz.ctrlui.core.model

enum class SimulationStatus {
    COMPLETED,
    FAILED,
    CANCELLED
}

enum class SimulationStepStatus {
    COMPLETED,
    FAILED,
    SKIPPED
}

data class SimulationStep(
    val index: Int,
    val screenId: ScreenId,
    val actionId: ActionId? = null,
    val status: SimulationStepStatus,
    val detail: String? = null
) {
    init {
        require(index > 0) { "Simulation step index must be positive" }
    }
}

data class SimulationResult(
    val id: SimulationId,
    val templateId: TemplateId,
    val status: SimulationStatus,
    val steps: List<SimulationStep>,
    val durationMillis: Long
) {
    init {
        require(durationMillis >= 0) { "Simulation duration must not be negative" }
        require(steps.map { it.index }.distinct().size == steps.size) {
            "Simulation step indexes must be unique"
        }
    }
}
