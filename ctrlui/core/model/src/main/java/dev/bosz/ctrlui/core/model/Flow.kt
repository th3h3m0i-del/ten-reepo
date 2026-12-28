package dev.bosz.ctrlui.core.model

data class Action(
    val id: ActionId,
    val screenId: ScreenId,
    val nodeId: NodeId? = null,
    val metadata: Map<String, String> = emptyMap()
)

data class Transition(
    val id: TransitionId,
    val fromScreenId: ScreenId,
    val toScreenId: ScreenId,
    val actionId: ActionId? = null
)

data class Flow(
    val id: FlowId,
    val screenIds: List<ScreenId>,
    val transitions: List<Transition> = emptyList(),
    val actions: List<Action> = emptyList()
)
