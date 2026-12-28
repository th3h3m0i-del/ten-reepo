package dev.bosz.ctrlui.core.domain

import dev.bosz.ctrlui.core.common.AppError
import dev.bosz.ctrlui.core.common.AppResult
import dev.bosz.ctrlui.core.model.Flow

object FlowValidator {
    fun validate(flow: Flow): AppResult<Unit> {
        if (flow.screenIds.isEmpty()) {
            return invalid("A Flow must contain at least one Screen.")
        }

        if (flow.screenIds.distinct().size != flow.screenIds.size) {
            return invalid("A Flow cannot contain duplicate Screen IDs.")
        }

        if (flow.transitions.map { it.id }.distinct().size != flow.transitions.size) {
            return invalid("Transition IDs must be unique within a Flow.")
        }

        if (flow.actions.map { it.id }.distinct().size != flow.actions.size) {
            return invalid("Action IDs must be unique within a Flow.")
        }

        val screenIds = flow.screenIds.toSet()
        val actionIds = flow.actions.map { it.id }.toSet()

        if (flow.actions.any { it.screenId !in screenIds }) {
            return invalid("Every Action must belong to a Screen in the Flow.")
        }

        if (flow.transitions.any {
                it.fromScreenId !in screenIds || it.toScreenId !in screenIds
            }) {
            return invalid("Every Transition endpoint must belong to the Flow.")
        }

        if (flow.transitions.any {
                it.actionId != null && it.actionId !in actionIds
            }) {
            return invalid("A Transition cannot reference an unknown Action.")
        }

        return AppResult.Success(Unit)
    }

    private fun invalid(message: String): AppResult.Failure =
        AppResult.Failure(AppError.Validation(message, code = "invalid_flow"))
}
