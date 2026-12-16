package dev.bosz.ceilingcanvas.storage

import org.junit.Assert.assertEquals
import org.junit.Test

class StorageModuleTest {
    @Test
    fun moduleNameMatchesDirectory() {
        assertEquals("storage", StorageModule.NAME)
    }
}
