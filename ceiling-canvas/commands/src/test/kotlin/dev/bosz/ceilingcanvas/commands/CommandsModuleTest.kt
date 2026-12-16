package dev.bosz.ceilingcanvas.commands

import org.junit.Assert.assertEquals
import org.junit.Test

class CommandsModuleTest {
    @Test
    fun moduleNameMatchesDirectory() {
        assertEquals("commands", CommandsModule.NAME)
    }
}
