package dev.bosz.ctrlui.features.build

import dev.bosz.ctrlui.core.application.build.TemplateOption
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class BuildSourceReducerTest {

    @Test
    fun pickerCancellationDoesNotCreateOrReplaceSelection() {
        val initial = BuildSourceUiState()
        val opened = reduceBuildSourceState(initial, BuildSourceEvent.ImagePickerOpened)
        val cancelled = reduceBuildSourceState(opened, BuildSourceEvent.ImagePickerCancelled)

        assertNull(cancelled.selection)
        assertFalse(cancelled.isImagePickerOpen)
        assertFalse(cancelled.canContinue)
    }

    @Test
    fun pickerCancellationPreservesPreviouslyValidSelection() {
        val selected = BuildSourceSelection.Image(
            uri = "content://images/valid",
            mimeType = "image/png"
        )
        val initial = BuildSourceUiState(selection = selected)
        val opened = reduceBuildSourceState(initial, BuildSourceEvent.ImagePickerOpened)
        val cancelled = reduceBuildSourceState(opened, BuildSourceEvent.ImagePickerCancelled)

        assertEquals(selected, cancelled.selection)
        assertFalse(cancelled.isImagePickerOpen)
        assertTrue(cancelled.canContinue)
    }

    @Test
    fun invalidReplacementImagePreservesPreviouslyValidSelection() {
        val selected = BuildSourceSelection.Image(
            uri = "content://images/valid",
            mimeType = "image/png"
        )
        val initial = BuildSourceUiState(selection = selected)
        val validating = reduceBuildSourceState(
            initial,
            BuildSourceEvent.ImagePicked("request-broken", "content://images/broken")
        )
        val rejected = reduceBuildSourceState(
            validating,
            BuildSourceEvent.ImageRejected("request-broken", "Không đọc được ảnh.")
        )

        assertEquals(selected, rejected.selection)
        assertFalse(rejected.isValidatingImage)
        assertEquals("Không đọc được ảnh.", rejected.errorMessage)
        assertTrue(rejected.canContinue)
    }

    @Test
    fun validatedImageBecomesTheActiveSource() {
        val state = reduceBuildSourceState(
            BuildSourceUiState(),
            BuildSourceEvent.ImagePicked("request-one", "content://images/one")
        )
        val ready = reduceBuildSourceState(
            state,
            BuildSourceEvent.ImageValidated("request-one", "content://images/one", "image/jpeg")
        )

        assertEquals(
            BuildSourceSelection.Image("content://images/one", "image/jpeg"),
            ready.selection
        )
        assertTrue(ready.canContinue)
    }

    @Test
    fun emptyCatalogIsDifferentFromUnconfiguredCatalog() {
        val empty = reduceBuildSourceState(
            BuildSourceUiState(),
            BuildSourceEvent.TemplatesLoaded(emptyList())
        )
        val unavailable = reduceBuildSourceState(
            BuildSourceUiState(),
            BuildSourceEvent.TemplatesUnavailable
        )

        assertEquals(TemplateLoadState.Empty, empty.templateLoadState)
        assertEquals(TemplateLoadState.Unavailable, unavailable.templateLoadState)
    }

    @Test
    fun selectingTemplateReplacesImageSource() {
        val option = TemplateOption("template-1", "Mẫu đăng nhập")
        val imageState = BuildSourceUiState(
            selection = BuildSourceSelection.Image("content://images/one", "image/png")
        )
        val selected = reduceBuildSourceState(
            imageState,
            BuildSourceEvent.TemplateSelected(option)
        )

        assertEquals(BuildSourceSelection.Template(option), selected.selection)
        assertTrue(selected.canContinue)
    }

    @Test
    fun continueRequiresValidInputAndOnlyOpensPreparation() {
        val empty = reduceBuildSourceState(
            BuildSourceUiState(),
            BuildSourceEvent.ContinueToPreparation
        )
        assertFalse(empty.isPreparing)

        val ready = reduceBuildSourceState(
            BuildSourceUiState(
                selection = BuildSourceSelection.Image("content://images/one", "image/png")
            ),
            BuildSourceEvent.ContinueToPreparation
        )

        assertTrue(ready.isPreparing)
        assertTrue(ready.canContinue.not())

        val returned = reduceBuildSourceState(ready, BuildSourceEvent.BackToSource)
        assertFalse(returned.isPreparing)
        assertTrue(returned.canContinue)
    }

    @Test
    fun staleImageValidationCannotReplaceTemplateSelection() {
        val option = TemplateOption("template-1", "Mẫu đăng nhập")
        val pending = reduceBuildSourceState(
            BuildSourceUiState(),
            BuildSourceEvent.ImagePicked("old", "content://images/old")
        )
        val template = reduceBuildSourceState(
            pending,
            BuildSourceEvent.TemplateSelected(option)
        )
        val stale = reduceBuildSourceState(
            template,
            BuildSourceEvent.ImageValidated("old", "content://images/old", "image/png")
        )

        assertEquals(BuildSourceSelection.Template(option), stale.selection)
        assertFalse(stale.isValidatingImage)
    }

    @Test
    fun staleRejectionCannotCancelNewerValidation() {
        val first = reduceBuildSourceState(
            BuildSourceUiState(),
            BuildSourceEvent.ImagePicked("first", "content://images/first")
        )
        val second = reduceBuildSourceState(
            first,
            BuildSourceEvent.ImagePicked("second", "content://images/second")
        )
        val stale = reduceBuildSourceState(
            second,
            BuildSourceEvent.ImageRejected("first", "old failure")
        )

        assertTrue(stale.isValidatingImage)
        assertEquals("second", stale.activeImageValidationId)
        assertNull(stale.errorMessage)
    }

    @Test
    fun clearingSelectionInvalidatesPendingValidation() {
        val pending = reduceBuildSourceState(
            BuildSourceUiState(),
            BuildSourceEvent.ImagePicked("pending", "content://images/pending")
        )
        val cleared = reduceBuildSourceState(pending, BuildSourceEvent.SelectionCleared)
        val stale = reduceBuildSourceState(
            cleared,
            BuildSourceEvent.ImageValidated("pending", "content://images/pending", "image/png")
        )

        assertNull(stale.selection)
        assertFalse(stale.isValidatingImage)
        assertNull(stale.activeImageValidationId)
    }

    @Test
    fun onlyLatestImageValidationCanBecomeSelection() {
        val first = reduceBuildSourceState(
            BuildSourceUiState(),
            BuildSourceEvent.ImagePicked("first", "content://images/first")
        )
        val second = reduceBuildSourceState(
            first,
            BuildSourceEvent.ImagePicked("second", "content://images/second")
        )
        val stale = reduceBuildSourceState(
            second,
            BuildSourceEvent.ImageValidated("first", "content://images/first", "image/png")
        )
        val latest = reduceBuildSourceState(
            stale,
            BuildSourceEvent.ImageValidated("second", "content://images/second", "image/jpeg")
        )

        assertEquals(
            BuildSourceSelection.Image("content://images/second", "image/jpeg"),
            latest.selection
        )
    }
}
