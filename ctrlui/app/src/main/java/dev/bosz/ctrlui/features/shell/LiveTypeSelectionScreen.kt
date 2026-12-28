package dev.bosz.ctrlui.features.shell

import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import dev.bosz.ctrlui.app.navigation.Destination
import dev.bosz.ctrlui.designsystem.components.FeatureActionCard

@Composable
fun LiveTypeSelectionScreen(
    onNavigate: (Destination) -> Unit,
    onBack: () -> Unit
) {
    Column(
        modifier = Modifier
            .fillMaxSize()
            .padding(22.dp)
            .verticalScroll(rememberScrollState()),
        verticalArrangement = Arrangement.Top
    ) {
        TextButton(onClick = onBack) {
            Text("← Quay lại", color = Color(0xFFA1AAB8))
        }

        Spacer(Modifier.height(18.dp))

        Text(
            text = "MỞ LIVE",
            color = Color(0xFF22C55E),
            fontSize = 10.sp,
            fontWeight = FontWeight.SemiBold,
            letterSpacing = 1.5.sp
        )
        Spacer(Modifier.height(8.dp))
        Text(
            text = "Chọn loại phiên",
            color = Color(0xFFF8FAFC),
            fontSize = 28.sp,
            fontWeight = FontWeight.Bold
        )
        Spacer(Modifier.height(8.dp))
        Text(
            text = "Chọn đúng công việc trước khi mở môi trường trực tiếp.",
            color = Color(0xFFA1AAB8),
            fontSize = 13.sp
        )

        Spacer(Modifier.height(16.dp))

        FeatureActionCard(
            title = "Xây dựng Live",
            description = "Phân tích và chỉnh sửa một màn hình trên ứng dụng đích.",
            eyebrow = "MỘT MÀN HÌNH",
            onClick = { onNavigate(Destination.LIVE_BUILD_SETUP) }
        )

        Spacer(Modifier.height(10.dp))

        FeatureActionCard(
            title = "Luồng Live",
            description = "Thu thập và liên kết nhiều màn hình theo quy trình.",
            eyebrow = "NHIỀU MÀN HÌNH",
            onClick = { onNavigate(Destination.LIVE_FLOW_SETUP) }
        )
    }
}
