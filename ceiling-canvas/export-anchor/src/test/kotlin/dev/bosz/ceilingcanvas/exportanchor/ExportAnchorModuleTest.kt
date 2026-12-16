package dev.bosz.ceilingcanvas.exportanchor

import org.junit.Assert.assertEquals
import org.junit.Test

class ExportAnchorModuleTest {
    @Test
    fun moduleNameMatchesDirectory() {
        assertEquals("export-anchor", ExportAnchorModule.NAME)
    }
}
