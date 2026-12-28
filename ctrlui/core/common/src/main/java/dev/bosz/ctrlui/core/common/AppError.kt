package dev.bosz.ctrlui.core.common

sealed interface AppError {
    val code: String
    val message: String

    data class Validation(
        override val message: String,
        override val code: String = "validation"
    ) : AppError

    data class NotFound(
        override val message: String,
        override val code: String = "not_found"
    ) : AppError

    data class Conflict(
        override val message: String,
        override val code: String = "conflict"
    ) : AppError

    data class Unavailable(
        override val message: String,
        override val code: String = "unavailable"
    ) : AppError

    data class Unexpected(
        override val message: String,
        override val code: String = "unexpected"
    ) : AppError
}
