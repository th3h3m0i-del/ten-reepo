package dev.bosz.ctrlui.core.domain

import dev.bosz.ctrlui.core.common.AppResult
import dev.bosz.ctrlui.core.model.Action
import dev.bosz.ctrlui.core.model.ActionId
import dev.bosz.ctrlui.core.model.Flow
import dev.bosz.ctrlui.core.model.FlowId
import dev.bosz.ctrlui.core.model.ScreenId
import dev.bosz.ctrlui.core.model.Transition
import dev.bosz.ctrlui.core.model.TransitionId
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class FlowValidatorTest {
    private val screenA = ScreenId("screen-a")
    private val screenB = ScreenId("screen-b")

    @Test
    fun validFlowPasses() {
        val action = Action(ActionId("action-1"), screenA)
        val flow = Flow(
            id = FlowId("flow-1"),
            screenIds = listOf(screenA, screenB),
            transitions = listOf(
                Transition(TransitionId("transition-1"), screenA, screenB, action.id)
            ),
            actions = listOf(action)
        )

        assertEquals(AppResult.Success(Unit), FlowValidator.validate(flow))
    }

    @Test
    fun emptyFlowFails() {
        val result = FlowValidator.validate(Flow(FlowId("flow-1"), emptyList()))

        assertTrue(result is AppResult.Failure)
    }

    @Test
    fun duplicateScreenFails() {
        val flow = Flow(FlowId("flow-1"), listOf(screenA, screenA))

        assertTrue(FlowValidator.validate(flow) is AppResult.Failure)
    }

    @Test
    fun transitionOutsideFlowFails() {
        val flow = Flow(
            id = FlowId("flow-1"),
            screenIds = listOf(screenA),
            transitions = listOf(
                Transition(TransitionId("transition-1"), screenA, screenB)
            )
        )

        assertTrue(FlowValidator.validate(flow) is AppResult.Failure)
    }

    @Test
    fun actionOutsideFlowFails() {
        val flow = Flow(
            id = FlowId("flow-1"),
            screenIds = listOf(screenA),
            actions = listOf(Action(ActionId("action-1"), screenB))
        )

        assertTrue(FlowValidator.validate(flow) is AppResult.Failure)
    }

    @Test
    fun transitionCannotReferenceUnknownAction() {
        val flow = Flow(
            id = FlowId("flow-1"),
            screenIds = listOf(screenA, screenB),
            transitions = listOf(
                Transition(
                    TransitionId("transition-1"),
                    screenA,
                    screenB,
                    ActionId("missing-action")
                )
            )
        )

        assertTrue(FlowValidator.validate(flow) is AppResult.Failure)
    }
}
