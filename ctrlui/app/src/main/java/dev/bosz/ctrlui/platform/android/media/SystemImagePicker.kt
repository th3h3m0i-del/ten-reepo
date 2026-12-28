package dev.bosz.ctrlui.platform.android.media

import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.PickVisualMediaRequest
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.runtime.Composable

/**
 * Android Photo Picker boundary. The feature receives only the selected URI string.
 */
@Composable
fun SystemImagePicker(
    onImagePicked: (String?) -> Unit,
    content: @Composable (launchPicker: () -> Unit) -> Unit
) {
    val launcher = rememberLauncherForActivityResult(
        contract = ActivityResultContracts.PickVisualMedia(),
        onResult = { uri -> onImagePicked(uri?.toString()) }
    )

    content {
        launcher.launch(
            PickVisualMediaRequest(ActivityResultContracts.PickVisualMedia.ImageOnly)
        )
    }
}
