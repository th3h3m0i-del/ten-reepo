package dev.bosz.ctrlui.platform.android.media

import android.content.ContentResolver
import android.net.Uri
import dev.bosz.ctrlui.core.application.build.ImageInputValidationResult
import dev.bosz.ctrlui.core.application.build.ImageInputValidator
import java.io.IOException
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext

class AndroidImageInputAdapter(
    private val contentResolver: ContentResolver
) : ImageInputValidator {

    override suspend fun validate(uri: String): ImageInputValidationResult =
        withContext(Dispatchers.IO) {
            try {
                val parsedUri = Uri.parse(uri)
                val mimeType = contentResolver.getType(parsedUri)

                if (mimeType == null || !mimeType.startsWith("image/", ignoreCase = true)) {
                    return@withContext ImageInputValidationResult.Invalid(
                        "Tệp được chọn không được nhận diện là ảnh."
                    )
                }

                val stream = contentResolver.openInputStream(parsedUri)
                    ?: return@withContext ImageInputValidationResult.Invalid(
                        "Không mở được nội dung ảnh từ nguồn đã chọn."
                    )

                stream.use { input ->
                    if (input.read() < 0) {
                        ImageInputValidationResult.Invalid("Tệp ảnh không có dữ liệu.")
                    } else {
                        ImageInputValidationResult.Valid(mimeType)
                    }
                }
            } catch (_: SecurityException) {
                ImageInputValidationResult.Invalid(
                    "CtrlUi không còn quyền đọc ảnh này. Hãy chọn lại ảnh."
                )
            } catch (_: IOException) {
                ImageInputValidationResult.Invalid(
                    "Không đọc được nội dung ảnh. Hãy chọn lại tệp khác."
                )
            } catch (_: IllegalArgumentException) {
                ImageInputValidationResult.Invalid("Địa chỉ ảnh không hợp lệ.")
            }
        }
}
