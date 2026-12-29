package dev.bosz.ctrlui.platform.android.vision

import android.content.Context
import android.net.Uri
import com.google.android.gms.tasks.Tasks
import com.google.mlkit.vision.common.InputImage
import com.google.mlkit.vision.text.TextRecognition
import com.google.mlkit.vision.text.latin.TextRecognizerOptions
import dev.bosz.ctrlui.core.contracts.build.VisionAnalysisResult
import dev.bosz.ctrlui.core.contracts.build.VisionAnalyzer
import dev.bosz.ctrlui.core.contracts.build.VisionObservation
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext

class MlKitVisionAnalyzer(
    private val context: Context
) : VisionAnalyzer {

    override suspend fun analyze(uri: String): VisionAnalysisResult =
        withContext(Dispatchers.IO) {
            require(uri.isNotBlank()) { "Image URI must not be blank" }

            val image = InputImage.fromFilePath(context, Uri.parse(uri))
            val recognizer = TextRecognition.getClient(
                TextRecognizerOptions.DEFAULT_OPTIONS
            )

            try {
                val text = Tasks.await(recognizer.process(image))
                val observations = text.textBlocks.flatMap { block ->
                    block.lines.mapNotNull { line ->
                        val bounds = line.boundingBox ?: return@mapNotNull null

                        VisionObservation(
                            text = line.text,
                            leftPx = bounds.left,
                            topPx = bounds.top,
                            widthPx = bounds.width(),
                            heightPx = bounds.height()
                        )
                    }
                }

                VisionAnalysisResult(
                    sourceWidthPx = image.width,
                    sourceHeightPx = image.height,
                    observations = observations
                )
            } finally {
                recognizer.close()
            }
        }
}
