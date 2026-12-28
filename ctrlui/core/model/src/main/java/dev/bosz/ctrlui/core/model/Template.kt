package dev.bosz.ctrlui.core.model

data class Template(
    val id: TemplateId,
    val name: String,
    val screenIds: List<ScreenId> = emptyList(),
    val flowIds: List<FlowId> = emptyList()
) {
    init {
        require(name.isNotBlank()) { "Template name must not be blank" }
        require(screenIds.distinct().size == screenIds.size) {
            "Template Screen IDs must be unique"
        }
        require(flowIds.distinct().size == flowIds.size) {
            "Template Flow IDs must be unique"
        }
    }
}
