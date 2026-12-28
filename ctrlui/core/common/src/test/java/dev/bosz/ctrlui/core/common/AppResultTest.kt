package dev.bosz.ctrlui.core.common

import org.junit.Assert.assertEquals
import org.junit.Assert.assertSame
import org.junit.Test

class AppResultTest {
    @Test
    fun successMapsItsValue() {
        val result = AppResult.Success(4).map { it * 2 }

        assertEquals(AppResult.Success(8), result)
    }

    @Test
    fun failurePassesThroughWithoutMapping() {
        val error = AppError.Validation("invalid input")
        val result = AppResult.Failure(error).map { it.toString() }

        assertSame(error, (result as AppResult.Failure).error)
    }

    @Test
    fun cancellationPassesThroughWithoutMapping() {
        val result = AppResult.Cancelled.map { it.toString() }

        assertEquals(AppResult.Cancelled, result)
    }
}
