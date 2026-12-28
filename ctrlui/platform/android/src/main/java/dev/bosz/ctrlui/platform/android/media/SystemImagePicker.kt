package dev.bosz.ctrlui.platform.android.media

import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.PickVisualMediaRequest
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.runtime.Composable
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import dev.bosz.ctrlui.core.contracts.media.ImagePicker

/**
 * Android Photo Picker adapter.
 * The feature receives a platform-neutral ImagePicker contract.
 */
@Composable
fun rememberSystemImagePicker(): ImagePicker {
    val pendingCallback = remember {
        mutableStateOf<((String?) -> Unit)?>(null)
    }

    val launcher = rememberLauncherForActivityResult(
        contract = ActivityResultContracts.PickVisualMedia(),
        onResult = { uri ->
            val callback = pendingCallback.value
            pendingCallback.value = null
            callback?.invoke(uri?.toString())
        }
    )

    return remember(launcher) {
        ImagePicker { onResult ->
            pendingCallback.value = onResult
            launcher.launch(
                PickVisualMediaRequest(
                    ActivityResultContracts.PickVisualMedia.ImageOnly
                )
            )
        }
    }
}
