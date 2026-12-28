package dev.bosz.ctrlui.features.build

import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.net.Uri
import androidx.compose.foundation.Image
import androidx.compose.foundation.layout.size
import androidx.compose.ui.draw.clip
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.graphics.asImageBitmap
import androidx.compose.ui.platform.LocalContext
import androidx.compose.runtime.produceState
import java.io.IOException
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext

import androidx.activity.compose.BackHandler
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Button
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import dev.bosz.ctrlui.core.application.build.ImageInputValidationResult
import dev.bosz.ctrlui.core.application.build.ImageInputValidator
import dev.bosz.ctrlui.core.application.build.TemplateCatalog
import dev.bosz.ctrlui.core.application.build.TemplateCatalogResult
import dev.bosz.ctrlui.core.application.build.TemplateOption
import dev.bosz.ctrlui.platform.android.media.SystemImagePicker
import kotlinx.coroutines.launch
import java.util.UUID

@Composable
fun BuildSourceScreen(
    sessionId: String,
    templateCatalog: TemplateCatalog,
    imageInputValidator: ImageInputValidator,
    sessionStore: BuildSourceSessionStore,
    onBack: () -> Unit
) {
    var state by remember(sessionId) {
        mutableStateOf(sessionStore.get(sessionId))
    }
    val scope = rememberCoroutineScope()

    fun dispatch(event: BuildSourceEvent) {
        state = reduceBuildSourceState(state, event)
        sessionStore.save(sessionId, state)
    }

    BackHandler(enabled = state.isPreparing) {
        dispatch(BuildSourceEvent.BackToSource)
    }

    SystemImagePicker(
        onImagePicked = { uri ->
            if (uri == null) {
                dispatch(BuildSourceEvent.ImagePickerCancelled)
            } else {
                val requestId = UUID.randomUUID().toString()
                dispatch(BuildSourceEvent.ImagePicked(requestId, uri))
                scope.launch {
                    when (val result = imageInputValidator.validate(uri)) {
                        is ImageInputValidationResult.Valid ->
                            dispatch(BuildSourceEvent.ImageValidated(requestId, uri, result.mimeType))
                        is ImageInputValidationResult.Invalid ->
                            dispatch(BuildSourceEvent.ImageRejected(requestId, result.reason))
                    }
                }
            }
        }
    ) { launchPicker ->
        BuildSourceContent(
            state = state,
            onBack = {
                if (state.isPreparing) {
                    dispatch(BuildSourceEvent.BackToSource)
                } else {
                    onBack()
                }
            },
            onChooseImage = {
                dispatch(BuildSourceEvent.ImagePickerOpened)
                launchPicker()
            },
            onOpenTemplates = {
                dispatch(BuildSourceEvent.TemplatesRequested)
                scope.launch {
                    when (val result = templateCatalog.loadAvailable()) {
                        is TemplateCatalogResult.Available ->
                            dispatch(BuildSourceEvent.TemplatesLoaded(result.templates))
                        TemplateCatalogResult.NotConfigured ->
                            dispatch(BuildSourceEvent.TemplatesUnavailable)
                        is TemplateCatalogResult.Failed ->
                            dispatch(BuildSourceEvent.TemplatesFailed(result.reason))
                    }
                }
            },
            onSelectTemplate = { option ->
                dispatch(BuildSourceEvent.TemplateSelected(option))
            },
            onClearSelection = {
                dispatch(BuildSourceEvent.SelectionCleared)
            },
            onContinue = {
                dispatch(BuildSourceEvent.ContinueToPreparation)
            }
        )
    }
}

@Composable
private fun BuildSourceContent(
    state: BuildSourceUiState,
    onBack: () -> Unit,
    onChooseImage: () -> Unit,
    onOpenTemplates: () -> Unit,
    onSelectTemplate: (TemplateOption) -> Unit,
    onClearSelection: () -> Unit,
    onContinue: () -> Unit
) {
    Scaffold(
        containerColor = Color(0xFF050608)
    ) { innerPadding ->
        Column(
            modifier = Modifier
                .fillMaxSize()
                .padding(innerPadding)
                .verticalScroll(rememberScrollState())
                .padding(horizontal = 20.dp, vertical = 14.dp),
            verticalArrangement = Arrangement.Top
        ) {
            TextButton(onClick = onBack) {
                Text("← Quay lại", color = Color(0xFFA1AAB8))
            }

            Spacer(Modifier.height(12.dp))

            Text(
                text = if (state.isPreparing) "BƯỚC TIẾP THEO" else "XÂY DỰNG",
                color = Color(0xFF22C55E),
                fontSize = 10.sp,
                fontWeight = FontWeight.SemiBold,
                letterSpacing = 1.6.sp
            )

            Spacer(Modifier.height(8.dp))

            Text(
                text = if (state.isPreparing) "Chuẩn bị phân tích" else "Chọn nguồn đầu vào",
                color = Color(0xFFF8FAFC),
                fontSize = 27.sp,
                fontWeight = FontWeight.Bold
            )

            Spacer(Modifier.height(8.dp))

            if (state.isPreparing) {
                PreparationContent(
                    selection = state.selection,
                    onBackToSource = onBack
                )
            } else {
                Text(
                    text = "Chọn một ảnh chụp màn hình hoặc một mẫu local để bắt đầu.",
                    color = Color(0xFFA1AAB8),
                    fontSize = 13.sp
                )

                Spacer(Modifier.height(16.dp))

                SourceCard(
                    title = "Ảnh chụp màn hình",
                    description = "Chọn một ảnh từ trình chọn ảnh hệ thống.",
                    actionLabel = "Chọn ảnh",
                    onClick = onChooseImage
                )

                when (val selection = state.selection) {
                    is BuildSourceSelection.Image -> {
                        Spacer(Modifier.height(8.dp))
                        SelectedImagePreview(
                            uri = selection.uri,
                            mimeType = selection.mimeType,
                            onClearSelection = onClearSelection
                        )
                    }
                    else -> Unit
                }

                Spacer(Modifier.height(10.dp))

                SourceCard(
                    title = "Mẫu có sẵn",
                    description = "Chọn dữ liệu Template đã lưu tại thiết bị.",
                    actionLabel = "Mở kho mẫu",
                    onClick = onOpenTemplates
                )

                if (state.isValidatingImage) {
                    Spacer(Modifier.height(14.dp))
                    Row(horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                        CircularProgressIndicator()
                        Text(
                            "Đang kiểm tra khả năng đọc ảnh…",
                            color = Color(0xFFA1AAB8)
                        )
                    }
                }

                when (val templates = state.templateLoadState) {
                    TemplateLoadState.Idle -> Unit
                    TemplateLoadState.Loading -> {
                        Spacer(Modifier.height(12.dp))
                        Row(horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                            CircularProgressIndicator()
                            Text("Đang tải kho mẫu…", color = Color(0xFFA1AAB8))
                        }
                    }
                    TemplateLoadState.Empty -> {
                        Spacer(Modifier.height(12.dp))
                        InfoCard("Kho mẫu chưa có dữ liệu.")
                    }
                    TemplateLoadState.Unavailable -> {
                        Spacer(Modifier.height(12.dp))
                        InfoCard("Kho mẫu chưa được kết nối. Chưa có Repository local để truy xuất.")
                    }
                    is TemplateLoadState.Failed -> {
                        Spacer(Modifier.height(12.dp))
                        InfoCard("Không tải được kho mẫu: ${templates.message}")
                    }
                    is TemplateLoadState.Ready -> {
                        Spacer(Modifier.height(12.dp))
                        Text(
                            "MẪU LOCAL",
                            color = Color(0xFF22C55E),
                            fontSize = 10.sp,
                            fontWeight = FontWeight.SemiBold
                        )
                        Spacer(Modifier.height(8.dp))
                        templates.options.forEach { option ->
                            OutlinedButton(
                                onClick = { onSelectTemplate(option) },
                                modifier = Modifier.fillMaxWidth()
                            ) {
                                Text(option.displayName)
                            }
                            Spacer(Modifier.height(6.dp))
                        }
                    }
                }

                if (state.selection is BuildSourceSelection.Template) {
                    Spacer(Modifier.height(10.dp))
                    InfoCard(
                        "Đã chọn mẫu · " +
                            state.selection.option.displayName
                    )
                    TextButton(onClick = onClearSelection) {
                        Text("Bỏ chọn mẫu")
                    }
                }

                state.errorMessage?.let { message ->
                    Spacer(Modifier.height(8.dp))
                    Text(
                        message,
                        color = MaterialTheme.colorScheme.error,
                        fontSize = 13.sp
                    )
                }

                Spacer(Modifier.height(12.dp))

                Button(
                    onClick = onContinue,
                    enabled = state.canContinue,
                    modifier = Modifier.fillMaxWidth()
                ) {
                    Text("Tiếp tục")
                }
            }
        }
    }
}

@Composable
private fun SourceCard(
    title: String,
    description: String,
    actionLabel: String,
    onClick: () -> Unit
) {
    Card(
        modifier = Modifier.fillMaxWidth(),
        shape = RoundedCornerShape(18.dp),
        colors = CardDefaults.cardColors(containerColor = Color(0xFF111720))
    ) {
        Column(Modifier.padding(17.dp)) {
            Text(
                title,
                color = Color(0xFFF8FAFC),
                fontWeight = FontWeight.SemiBold,
                fontSize = 16.sp
            )
            Spacer(Modifier.height(5.dp))
            Text(
                description,
                color = Color(0xFFA1AAB8),
                fontSize = 12.sp
            )
            Spacer(Modifier.height(12.dp))
            OutlinedButton(
                onClick = onClick,
                modifier = Modifier.fillMaxWidth()
            ) {
                Text(actionLabel)
            }
        }
    }
}

@Composable
private fun InfoCard(message: String) {
    Card(
        modifier = Modifier.fillMaxWidth(),
        shape = RoundedCornerShape(14.dp),
        colors = CardDefaults.cardColors(containerColor = Color(0xFF111720))
    ) {
        Text(
            message,
            modifier = Modifier.padding(14.dp),
            color = Color(0xFFA1AAB8),
            fontSize = 13.sp
        )
    }
}

@Composable
private fun PreparationContent(
    selection: BuildSourceSelection?,
    onBackToSource: () -> Unit
) {
    Spacer(Modifier.height(18.dp))
    InfoCard(
        when (selection) {
            is BuildSourceSelection.Image -> "Đầu vào: ảnh ${selection.mimeType}"
            is BuildSourceSelection.Template -> "Đầu vào: mẫu ${selection.option.displayName}"
            null -> "Chưa có đầu vào hợp lệ."
        }
    )
    Spacer(Modifier.height(14.dp))
    Text(
        "Đầu vào đã qua bước kiểm tra cơ bản. Phân tích chưa được khởi chạy.",
        color = Color(0xFFA1AAB8),
        fontSize = 13.sp
    )
    Spacer(Modifier.height(8.dp))
    Text(
        "Provider phân tích và hợp đồng xử lý sẽ được tích hợp ở bước thiết kế tiếp theo.",
        color = Color(0xFF64748B),
        fontSize = 12.sp
    )
    Spacer(Modifier.height(20.dp))
    OutlinedButton(
        onClick = onBackToSource,
        modifier = Modifier.fillMaxWidth()
    ) {
        Text("Quay lại nguồn")
    }
}


@Composable
private fun SelectedImagePreview(
    uri: String,
    mimeType: String,
    onClearSelection: () -> Unit
) {
    val context = LocalContext.current
    val resolver = context.contentResolver

    val bitmap by produceState<Bitmap?>(initialValue = null, key1 = uri) {
        value = withContext(Dispatchers.IO) {
            try {
                val parsedUri = Uri.parse(uri)
                val bounds = BitmapFactory.Options().apply {
                    inJustDecodeBounds = true
                }

                resolver.openInputStream(parsedUri)?.use {
                    BitmapFactory.decodeStream(it, null, bounds)
                }

                if (bounds.outWidth <= 0 || bounds.outHeight <= 0) {
                    null
                } else {
                    var sample = 1
                    while (
                        bounds.outWidth / sample > 512 ||
                        bounds.outHeight / sample > 512
                    ) {
                        sample *= 2
                    }

                    val options = BitmapFactory.Options().apply {
                        inSampleSize = sample
                        inPreferredConfig = Bitmap.Config.ARGB_8888
                    }

                    resolver.openInputStream(parsedUri)?.use {
                        BitmapFactory.decodeStream(it, null, options)
                    }
                }
            } catch (_: SecurityException) {
                null
            } catch (_: IOException) {
                null
            } catch (_: IllegalArgumentException) {
                null
            }
        }
    }

    Card(
        modifier = Modifier.fillMaxWidth(),
        shape = RoundedCornerShape(16.dp),
        colors = CardDefaults.cardColors(containerColor = Color(0xFF111720))
    ) {
        Row(
            modifier = Modifier
                .fillMaxWidth()
                .padding(10.dp),
            horizontalArrangement = Arrangement.spacedBy(12.dp)
        ) {
            if (bitmap != null) {
                Image(
                    bitmap = bitmap!!.asImageBitmap(),
                    contentDescription = "Ảnh đã chọn",
                    modifier = Modifier
                        .size(88.dp)
                        .clip(RoundedCornerShape(12.dp)),
                    contentScale = ContentScale.Crop
                )
            } else {
                Card(
                    modifier = Modifier.size(88.dp),
                    shape = RoundedCornerShape(12.dp),
                    colors = CardDefaults.cardColors(
                        containerColor = Color(0xFF19212C)
                    )
                ) {
                    Text(
                        "Ảnh",
                        modifier = Modifier.padding(12.dp),
                        color = Color(0xFFA1AAB8),
                        fontSize = 12.sp
                    )
                }
            }

            Column(
                modifier = Modifier.weight(1f),
                verticalArrangement = Arrangement.Center
            ) {
                Text(
                    "ẢNH ĐÃ CHỌN",
                    color = Color(0xFF22C55E),
                    fontSize = 10.sp,
                    fontWeight = FontWeight.SemiBold
                )
                Text(
                    mimeType,
                    color = Color(0xFFA1AAB8),
                    fontSize = 12.sp
                )
                TextButton(onClick = onClearSelection) {
                    Text("Bỏ chọn ảnh")
                }
            }
        }
    }
}

