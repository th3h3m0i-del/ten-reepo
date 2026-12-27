package dev.bosz.ctrlui.app.navigation

import androidx.compose.runtime.saveable.Saver
import androidx.compose.runtime.saveable.listSaver
import java.util.UUID

data class NavigationEntry(
    val id: String,
    val destination: Destination,
    val contextId: String
)

data class NavigationState(
    // Instances are retained separately from the active back stack.
    // Popping a route never deletes its feature instance or saved UI state.
    val instances: List<NavigationEntry>,
    val backStack: List<String>
) {
    val currentEntry: NavigationEntry
        get() {
            val activeId = backStack.lastOrNull()
            return instances.firstOrNull { it.id == activeId }
                ?: instances.first()
        }

    fun navigate(
        destination: Destination,
        contextId: String = DEFAULT_CONTEXT,
        newId: () -> String = { UUID.randomUUID().toString() }
    ): NavigationState {
        val normalizedContext = contextId.trim()
        require(normalizedContext.isNotEmpty()) {
            "contextId must not be blank"
        }

        val existing = instances.firstOrNull {
            it.destination == destination &&
                it.contextId == normalizedContext
        }

        val target = existing ?: NavigationEntry(
            id = newId(),
            destination = destination,
            contextId = normalizedContext
        )

        val nextInstances = if (existing == null) {
            instances + target
        } else {
            instances
        }

        val existingStackIndex = backStack.indexOf(target.id)
        val nextStack = if (existingStackIndex >= 0) {
            backStack.take(existingStackIndex + 1)
        } else {
            backStack + target.id
        }

        return copy(
            instances = nextInstances,
            backStack = nextStack
        )
    }

    fun back(): NavigationState {
        if (backStack.size <= 1) return this
        return copy(backStack = backStack.dropLast(1))
    }

    fun toSaveList(): List<String> = buildList {
        add("1")
        add(backStack.size.toString())
        addAll(backStack)
        add(instances.size.toString())
        instances.forEach { entry ->
            add(entry.id)
            add(entry.destination.name)
            add(entry.contextId)
        }
    }

    companion object {
        const val DEFAULT_CONTEXT = "default"

        fun initial(): NavigationState {
            val home = NavigationEntry(
                id = "root-home",
                destination = Destination.HOME,
                contextId = DEFAULT_CONTEXT
            )
            return NavigationState(
                instances = listOf(home),
                backStack = listOf(home.id)
            )
        }

        fun fromSaveList(values: List<String>): NavigationState {
            return try {
                require(values.size >= 3 && values[0] == "1")

                var index = 1
                val stackCount = values[index++].toInt()
                require(stackCount > 0)
                require(index + stackCount < values.size)

                val stack = values.subList(index, index + stackCount)
                index += stackCount

                val instanceCount = values[index++].toInt()
                require(instanceCount > 0)
                require(values.size == index + instanceCount * 3)

                val instances = buildList {
                    repeat(instanceCount) {
                        val id = values[index++]
                        val destination = Destination.valueOf(values[index++])
                        val contextId = values[index++]
                        require(id.isNotBlank() && contextId.isNotBlank())
                        add(NavigationEntry(id, destination, contextId))
                    }
                }

                val ids = instances.map { it.id }.toSet()
                require(ids.size == instances.size)
                require(stack.all { it in ids })

                NavigationState(instances, stack)
            } catch (_: Exception) {
                initial()
            }
        }
    }
}

val NavigationStateSaver: Saver<NavigationState, Any> =
    listSaver(
        save = { state -> state.toSaveList() },
        restore = { values -> NavigationState.fromSaveList(values) }
    )
