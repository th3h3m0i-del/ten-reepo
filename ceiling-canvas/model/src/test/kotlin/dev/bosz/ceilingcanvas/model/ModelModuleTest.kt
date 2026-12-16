package dev.bosz.ceilingcanvas.model

import org.junit.Assert.assertEquals
import org.junit.Test

class ModelModuleTest {
    @Test
    fun moduleNameMatchesDirectory() {
        assertEquals("model", ModelModule.NAME)
    }
}
