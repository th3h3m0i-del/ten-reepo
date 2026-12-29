#!/data/data/com.termux/files/usr/bin/bash
set -Eeuo pipefail

GIT_ROOT="$HOME/ten-reepo"
SOURCE_ROOT="$GIT_ROOT/ctrlui"
SESSION_ID="${CTRLUI_SESSION_ID:?}"
BACKUP_ROOT="$HOME/None/backup/ctrlui/$SESSION_ID"
HISTORY_ROOT="$SOURCE_ROOT/artifacts/command-history"
HISTORY_ID="$SESSION_ID"

backup_if_modified() {
    local relative="$1"
    if ! git -C "$GIT_ROOT" diff --quiet HEAD -- "$relative"; then
        mkdir -p "$BACKUP_ROOT/$(dirname "$relative")"
        cp -p "$GIT_ROOT/$relative" "$BACKUP_ROOT/$relative"
    fi
}

atomic_write() {
    local target="$1"
    local directory
    local temporary

    directory="$(dirname "$target")"
    mkdir -p "$directory"
    temporary="$(mktemp "$directory/.ctrlui-write.XXXXXX")"
    cat > "$temporary"

    if [ -f "$target" ]; then
        chmod --reference="$target" "$temporary" 2>/dev/null || true
    else
        chmod 0644 "$temporary"
    fi

    mv -f "$temporary" "$target"
}

for relative in \
    ctrlui/core/application/build.gradle.kts \
    ctrlui/platform/android/build.gradle.kts \
    ctrlui/app/src/main/java/dev/bosz/ctrlui/app/AppGraph.kt \
    ctrlui/Progress.md
do
    backup_if_modified "$relative"
done

# Vision provider contract.
atomic_write "$SOURCE_ROOT/core/contracts/src/main/java/dev/bosz/ctrlui/core/contracts/build/VisionAnalyzer.kt" <<'KOTLIN_VISION_CONTRACT'
package dev.bosz.ctrlui.core.contracts.build

data class VisionObservation(
    val text: String,
    val leftPx: Int,
    val topPx: Int,
    val widthPx: Int,
    val heightPx: Int
)

data class VisionAnalysisResult(
    val sourceWidthPx: Int,
    val sourceHeightPx: Int,
    val observations: List<VisionObservation>
)

fun interface VisionAnalyzer {
    suspend fun analyze(uri: String): VisionAnalysisResult
}
KOTLIN_VISION_CONTRACT

# Application mapping and use case.
atomic_write "$SOURCE_ROOT/core/application/src/main/java/dev/bosz/ctrlui/core/application/build/AnalyzeStaticImageUseCase.kt" <<'KOTLIN_ANALYZE'
package dev.bosz.ctrlui.core.application.build

import dev.bosz.ctrlui.core.contracts.build.VisionAnalyzer
import dev.bosz.ctrlui.core.contracts.build.VisionAnalysisResult
import dev.bosz.ctrlui.core.model.AnalysisSource
import dev.bosz.ctrlui.core.model.Bounds
import dev.bosz.ctrlui.core.model.Node
import dev.bosz.ctrlui.core.model.NodeId
import dev.bosz.ctrlui.core.model.NodeProvenance
import dev.bosz.ctrlui.core.model.ObservationId
import dev.bosz.ctrlui.core.model.Screen
import dev.bosz.ctrlui.core.model.ScreenId
import java.util.UUID

object VisionObservationMapper {
    fun toScreen(result: VisionAnalysisResult): Screen {
        require(result.sourceWidthPx > 0) { "Source width must be positive" }
        require(result.sourceHeightPx > 0) { "Source height must be positive" }

        val nodes = result.observations.mapNotNull { observation ->
            val left = observation.leftPx.coerceIn(0, result.sourceWidthPx)
            val top = observation.topPx.coerceIn(0, result.sourceHeightPx)
            val right = (observation.leftPx.toLong() + observation.widthPx)
                .coerceIn(0L, result.sourceWidthPx.toLong()).toInt()
            val bottom = (observation.topPx.toLong() + observation.heightPx)
                .coerceIn(0L, result.sourceHeightPx.toLong()).toInt()

            val width = right - left
            val height = bottom - top

            if (width <= 0 || height <= 0 || observation.text.isBlank()) {
                return@mapNotNull null
            }

            val observationId = ObservationId(UUID.randomUUID().toString())

            Node(
                id = NodeId(UUID.randomUUID().toString()),
                bounds = Bounds(
                    leftPx = left,
                    topPx = top,
                    widthPx = width,
                    heightPx = height
                ),
                attributes = mapOf(
                    "text" to observation.text,
                    "elementType" to "OCR_TEXT"
                ),
                provenance = listOf(
                    NodeProvenance(
                        source = AnalysisSource.VISION,
                        providerId = "google_mlkit_text_recognition_latin",
                        observationId = observationId
                    )
                )
            )
        }

        return Screen(
            id = ScreenId(UUID.randomUUID().toString()),
            sourceWidthPx = result.sourceWidthPx,
            sourceHeightPx = result.sourceHeightPx,
            nodes = nodes
        )
    }
}

class AnalyzeStaticImageUseCase(
    private val analyzer: VisionAnalyzer
) {
    suspend fun execute(uri: String): Screen {
        require(uri.isNotBlank()) { "Image URI must not be blank" }
        return VisionObservationMapper.toScreen(analyzer.analyze(uri))
    }
}
KOTLIN_ANALYZE

# Application mapper unit tests.
atomic_write "$SOURCE_ROOT/core/application/src/test/java/dev/bosz/ctrlui/core/application/build/VisionObservationMapperTest.kt" <<'KOTLIN_TEST'
package dev.bosz.ctrlui.core.application.build

import dev.bosz.ctrlui.core.contracts.build.VisionAnalysisResult
import dev.bosz.ctrlui.core.contracts.build.VisionObservation
import dev.bosz.ctrlui.core.model.AnalysisSource
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class VisionObservationMapperTest {

    @Test
    fun mapsObservationToCanonicalScreenAndNode() {
        val screen = VisionObservationMapper.toScreen(
            VisionAnalysisResult(
                sourceWidthPx = 1080,
                sourceHeightPx = 1920,
                observations = listOf(
                    VisionObservation(
                        text = "Continue",
                        leftPx = 100,
                        topPx = 200,
                        widthPx = 300,
                        heightPx = 80
                    )
                )
            )
        )

        assertEquals(1080, screen.sourceWidthPx)
        assertEquals(1920, screen.sourceHeightPx)
        assertEquals(1, screen.nodes.size)

        val node = screen.nodes.single()
        assertEquals(100, node.bounds.leftPx)
        assertEquals(200, node.bounds.topPx)
        assertEquals(300, node.bounds.widthPx)
        assertEquals(80, node.bounds.heightPx)
        assertEquals("Continue", node.attributes["text"])
        assertEquals("OCR_TEXT", node.attributes["elementType"])
        assertEquals(AnalysisSource.VISION, node.provenance.single().source)
        assertEquals(
            "google_mlkit_text_recognition_latin",
            node.provenance.single().providerId
        )
    }

    @Test
    fun clipsObservationBoundsToSourceImage() {
        val screen = VisionObservationMapper.toScreen(
            VisionAnalysisResult(
                sourceWidthPx = 100,
                sourceHeightPx = 100,
                observations = listOf(
                    VisionObservation(
                        text = "Edge",
                        leftPx = 90,
                        topPx = 90,
                        widthPx = 30,
                        heightPx = 30
                    )
                )
            )
        )

        val bounds = screen.nodes.single().bounds
        assertEquals(90, bounds.leftPx)
        assertEquals(90, bounds.topPx)
        assertEquals(10, bounds.widthPx)
        assertEquals(10, bounds.heightPx)
    }

    @Test
    fun ignoresBlankAndOutOfImageObservations() {
        val screen = VisionObservationMapper.toScreen(
            VisionAnalysisResult(
                sourceWidthPx = 100,
                sourceHeightPx = 100,
                observations = listOf(
                    VisionObservation("", 1, 1, 10, 10),
                    VisionObservation("Outside", 120, 120, 10, 10)
                )
            )
        )

        assertTrue(screen.nodes.isEmpty())
    }

    @Test
    fun createsEmptyScreenWhenNoTextIsDetected() {
        val screen = VisionObservationMapper.toScreen(
            VisionAnalysisResult(
                sourceWidthPx = 320,
                sourceHeightPx = 640,
                observations = emptyList()
            )
        )

        assertEquals(320, screen.sourceWidthPx)
        assertEquals(640, screen.sourceHeightPx)
        assertTrue(screen.nodes.isEmpty())
    }
}
KOTLIN_TEST

# Android ML Kit adapter.
atomic_write "$SOURCE_ROOT/platform/android/src/main/java/dev/bosz/ctrlui/platform/android/vision/MlKitVisionAnalyzer.kt" <<'KOTLIN_MLKIT'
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
KOTLIN_MLKIT

# Add ML Kit dependency without replacing existing Gradle configuration.
python3 - "$SOURCE_ROOT/platform/android/build.gradle.kts" <<'PY'
import pathlib
import sys

path = pathlib.Path(sys.argv[1])
text = path.read_text()
dependency = '    implementation("com.google.mlkit:text-recognition:16.0.1")'

if dependency not in text:
    anchor = 'dependencies {\n'
    if anchor not in text:
        raise SystemExit("Cannot find dependencies block in platform/android/build.gradle.kts")
    text = text.replace(anchor, anchor + dependency + '\n', 1)

temporary = path.with_name(path.name + ".tmp")
temporary.write_text(text)
temporary.replace(path)
PY

# Wire Vision use case into AppGraph.
atomic_write "$SOURCE_ROOT/app/src/main/java/dev/bosz/ctrlui/app/AppGraph.kt" <<'KOTLIN_APPGRAPH'
package dev.bosz.ctrlui.app

import android.content.Context
import dev.bosz.ctrlui.core.application.build.AnalyzeStaticImageUseCase
import dev.bosz.ctrlui.core.application.build.LoadTemplatesUseCase
import dev.bosz.ctrlui.core.application.build.ValidateImageInputUseCase
import dev.bosz.ctrlui.core.common.AppError
import dev.bosz.ctrlui.core.common.AppResult
import dev.bosz.ctrlui.core.contracts.template.TemplateRepository
import dev.bosz.ctrlui.core.model.Template
import dev.bosz.ctrlui.features.build.BuildSourceSessionStore
import dev.bosz.ctrlui.platform.android.media.AndroidImageInputAdapter
import dev.bosz.ctrlui.platform.android.vision.MlKitVisionAnalyzer

private object UnconfiguredTemplateRepository : TemplateRepository {
    override suspend fun getAll(): AppResult<List<Template>> =
        AppResult.Failure(
            AppError.Unavailable(
                message = "Local Template Repository has not been configured.",
                code = "template_repository_not_configured"
            )
        )
}

data class AppGraph(
    val versionName: String,
    val localOnly: Boolean,
    val loadTemplates: LoadTemplatesUseCase,
    val validateImageInput: ValidateImageInputUseCase,
    val analyzeStaticImage: AnalyzeStaticImageUseCase,
    val buildSourceSessions: BuildSourceSessionStore
) {
    companion object {
        fun create(context: Context): AppGraph = AppGraph(
            versionName = "0.1.0-dev",
            localOnly = true,
            loadTemplates = LoadTemplatesUseCase(UnconfiguredTemplateRepository),
            validateImageInput = ValidateImageInputUseCase(
                AndroidImageInputAdapter(context.contentResolver)
            ),
            analyzeStaticImage = AnalyzeStaticImageUseCase(
                MlKitVisionAnalyzer(context.applicationContext)
            ),
            buildSourceSessions = BuildSourceSessionStore()
        )
    }
}
KOTLIN_APPGRAPH

# Update Progress with the approved implementation tranche.
python3 - "$SOURCE_ROOT/Progress.md" "$SESSION_ID" <<'PY'
import pathlib
import sys

path = pathlib.Path(sys.argv[1])
session = sys.argv[2]
text = path.read_text()

old = """  - Phân tích Vision thực tế.
    - Workspace hiển thị ảnh, Node và Bounds."""
new = """  - Phân tích Vision thực tế.
    - Vision foundation tranche 1 đang triển khai: VisionAnalyzer contract, Application mapping sang canonical Screen/Node/Bounds/Provenance, Android ML Kit bundled adapter và AppGraph wiring.
    - OCR hiện tại nhận diện văn bản Latin và bounding box; chưa đại diện cho mọi loại UI component hoặc pixel segmentation.
    - Workspace hiển thị ảnh, Node và Bounds."""

if old not in text:
    raise SystemExit("Progress anchor not found; no Progress update written.")

text = text.replace(old, new, 1)

entry = f"- Vision foundation implementation: `{session}`.\n"
anchor = "## Hồ sơ liên quan\n\n"
if anchor not in text:
    raise SystemExit("Progress history anchor not found.")

if entry not in text:
    text = text.replace(anchor, anchor + entry + "\n", 1)

temporary = path.with_name(path.name + ".tmp")
temporary.write_text(text)
temporary.replace(path)
PY

# Create command history after the implementation payload is known.
cp "$CTRLUI_SCRIPT_FILE" "$HISTORY_ROOT/$HISTORY_ID.sh"
chmod 0644 "$HISTORY_ROOT/$HISTORY_ID.sh"

cat > "$HISTORY_ROOT/$HISTORY_ID.md.tmp" <<EOF
# $HISTORY_ID

- Status: GENERATED
- Scope: BUILD-STATIC / Vision foundation tranche 1
- Baseline: 02e1bf40a90103a551e01c6d695ea99a39a85f17
- Backup: $BACKUP_ROOT
- Changes: Vision contract, canonical mapper/use case, ML Kit adapter, AppGraph wiring, mapper unit tests, ML Kit dependency, Progress.
- Execution: Setup → Mutate → Report
- Runtime: pending local Gradle regression.
EOF
mv -f "$HISTORY_ROOT/$HISTORY_ID.md.tmp" "$HISTORY_ROOT/$HISTORY_ID.md"

