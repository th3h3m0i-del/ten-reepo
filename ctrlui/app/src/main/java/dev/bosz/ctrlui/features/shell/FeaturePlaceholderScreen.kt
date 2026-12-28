package dev.bosz.ctrlui.features.shell

import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import dev.bosz.ctrlui.app.navigation.Destination

@Composable
fun FeaturePlaceholderScreen(
    destination: Destination,
    onBack: () -> Unit
) {
    val isLiveSetup = destination == Destination.LIVE_BUILD_SETUP ||
        destination == Destination.LIVE_FLOW_SETUP

    Column(
        modifier = Modifier
            .fillMaxSize()
            .padding(22.dp)
            .verticalScroll(rememberScrollState())
    ) {
        TextButton(onClick = onBack) {
            Text("← Quay lại", color = Color(0xFFA1AAB8))
        }

        Spacer(Modifier.height(18.dp))

        Text(
            text = destination.title.uppercase(),
            color = Color(0xFF22C55E),
            fontSize = 10.sp,
            fontWeight = FontWeight.SemiBold,
            letterSpacing = 1.5.sp
        )
        Spacer(Modifier.height(8.dp))
        Text(
            text = destination.title,
            color = Color(0xFFF8FAFC),
            fontSize = 28.sp,
            fontWeight = FontWeight.Bold
        )
        Spacer(Modifier.height(8.dp))
        Text(
            text = destination.description,
            color = Color(0xFFA1AAB8),
            fontSize = 14.sp
        )

        Spacer(Modifier.height(16.dp))

        Card(
            shape = RoundedCornerShape(18.dp),
            colors = CardDefaults.cardColors(
                containerColor = Color(0xFF111720)
            )
        ) {
            Column(modifier = Modifier.padding(18.dp)) {
                Text(
                    text = if (isLiveSetup) {
                        "Chưa khởi chạy phiên thực thi"
                    } else {
                        "Đang chờ thiết kế tính năng"
                    },
                    color = Color(0xFFF8FAFC),
                    fontWeight = FontWeight.SemiBold
                )
                Spacer(Modifier.height(7.dp))
                Text(
                    text = if (isLiveSetup) {
                        "Đây mới là bước chọn loại phiên. Chưa có adapter, chưa có hành động trên ứng dụng đích và chưa có phiên Live nào được tạo."
                    } else {
                        "Màn hình này là điểm điều hướng tạm thời. Nghiệp vụ, dữ liệu và thao tác sẽ được thiết kế rồi triển khai riêng theo từng tính năng."
                    },
                    color = Color(0xFFA1AAB8),
                    fontSize = 13.sp
                )
            }
        }
    }
}
