package dev.bosz.ctrlui.core.contracts.media

/**
 * Application-facing image selection capability.
 * The implementation belongs to the Android platform boundary.
 */
fun interface ImagePicker {
    fun launch(onResult: (String?) -> Unit)
}
