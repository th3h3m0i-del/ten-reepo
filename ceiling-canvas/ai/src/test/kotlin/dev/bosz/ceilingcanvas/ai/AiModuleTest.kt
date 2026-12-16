package dev.bosz.ceilingcanvas.ai

import org.junit.Assert.assertEquals
import org.junit.Test

class AiModuleTest {
    @Test
    fun moduleNameMatchesDirectory() {
        assertEquals("ai", AiModule.NAME)
    }
}
