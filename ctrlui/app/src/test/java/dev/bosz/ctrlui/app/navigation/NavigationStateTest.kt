package dev.bosz.ctrlui.app.navigation

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNotEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class NavigationStateTest {
    @Test
    fun sameFeatureAndContextReuseTheSameInstance() {
        val first = NavigationState.initial().navigate(
            Destination.BUILD,
            newId = { "build-default" }
        )
        val withFlow = first.navigate(
            Destination.FLOW,
            newId = { "flow-default" }
        )
        val reopened = withFlow.navigate(Destination.BUILD)

        assertEquals("build-default", reopened.currentEntry.id)
        assertEquals(3, reopened.instances.size)
        assertEquals(
            listOf("root-home", "build-default"),
            reopened.backStack
        )
    }

    @Test
    fun differentContextsCreateIndependentInstances() {
        val first = NavigationState.initial().navigate(
            Destination.BUILD,
            contextId = "project-a",
            newId = { "build-a" }
        )
        val second = first.navigate(
            Destination.BUILD,
            contextId = "project-b",
            newId = { "build-b" }
        )

        val builds = second.instances.filter {
            it.destination == Destination.BUILD
        }

        assertEquals(2, builds.size)
        assertNotEquals(builds[0].id, builds[1].id)
    }

    @Test
    fun backDoesNotDeleteFeatureInstance() {
        val opened = NavigationState.initial().navigate(
            Destination.BUILD,
            newId = { "build-retained" }
        )

        val returned = opened.back()

        assertEquals(Destination.HOME, returned.currentEntry.destination)
        assertTrue(returned.instances.any { it.id == "build-retained" })

        val reopened = returned.navigate(Destination.BUILD)
        assertEquals("build-retained", reopened.currentEntry.id)
    }

    @Test
    fun savedNavigationStateCanBeRestored() {
        val state = NavigationState.initial()
            .navigate(Destination.BUILD, newId = { "build-saved" })
            .navigate(
                Destination.FLOW,
                contextId = "flow-context",
                newId = { "flow-saved" }
            )

        val restored = NavigationState.fromSaveList(state.toSaveList())

        assertEquals(state.backStack, restored.backStack)
        assertEquals(state.instances, restored.instances)
        assertEquals(state.currentEntry, restored.currentEntry)
    }
}
