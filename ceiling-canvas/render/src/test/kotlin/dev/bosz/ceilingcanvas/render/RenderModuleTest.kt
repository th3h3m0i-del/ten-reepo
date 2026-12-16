package dev.bosz.ceilingcanvas.render

import org.junit.Assert.assertEquals
import org.junit.Test

class RenderModuleTest {
    @Test
    fun moduleNameMatchesDirectory() {
        assertEquals("render", RenderModule.NAME)
    }
}
