package dev.bosz.ctrlui.features.shell

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.DropdownMenu
import androidx.compose.material3.DropdownMenuItem
import androidx.compose.material3.IconButton
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import dev.bosz.ctrlui.app.navigation.Destination
import dev.bosz.ctrlui.designsystem.components.FeatureActionCard

@Composable
fun AppShellScreen(
    versionName: String,
    onNavigate: (Destination) -> Unit
) {
    var menuExpanded by remember { mutableStateOf(false) }

    Scaffold(
        containerColor = Color(0xFF050608),
        bottomBar = {
            Surface(color = Color(0xFF0A0D12)) {
                Row(
                    modifier = Modifier
                        .fillMaxWidth()
                        .padding(horizontal = 20.dp, vertical = 14.dp),
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Text(
                        text = "●",
                        color = Color(0xFF22C55E),
                        fontSize = 10.sp
                    )
                    Spacer(Modifier.width(8.dp))
                    Text(
                        text = "Tại thiết bị · Ngoại tuyến",
                        color = Color(0xFFA1AAB8),
                        fontSize = 12.sp
                    )
                    Spacer(Modifier.weight(1f))
                    Text(
                        text = versionName,
                        color = Color(0xFF64748B),
                        fontSize = 11.sp
                    )
                }
            }
        }
    ) { innerPadding ->
        Column(
            modifier = Modifier
                .fillMaxSize()
                .padding(innerPadding)
                .verticalScroll(rememberScrollState())
                .padding(horizontal = 20.dp, vertical = 12.dp)
        ) {
            Row(
                modifier = Modifier.fillMaxWidth(),
                verticalAlignment = Alignment.CenterVertically
            ) {
                Column {
                    TextButton(onClick = { menuExpanded = true }) {
                        Text(
                            text = "☰",
                            color = Color(0xFFF8FAFC),
                            fontSize = 23.sp
                        )
                    }
                    DropdownMenu(
                        expanded = menuExpanded,
                        onDismissRequest = { menuExpanded = false }
                    ) {
                        listOf(
                            Destination.BUILD,
                            Destination.FLOW,
                            Destination.TEMPLATE,
                            Destination.SIMULATOR,
                            Destination.LIVE_TYPE,
                            Destination.SETTINGS
                        ).forEach { destination ->
                            DropdownMenuItem(
                                text = { Text(destination.title) },
                                onClick = {
                                    menuExpanded = false
                                    onNavigate(destination)
                                }
                            )
                        }
                    }
                }

                Spacer(Modifier.width(8.dp))

                Column {
                    Text(
                        text = "CTRLUI",
                        color = Color(0xFFF8FAFC),
                        fontSize = 17.sp,
                        fontWeight = FontWeight.Bold,
                        letterSpacing = 2.sp
                    )
                    Text(
                        text = "BỘ ĐIỀU KHIỂN GIAO DIỆN",
                        color = Color(0xFF64748B),
                        fontSize = 9.sp,
                        letterSpacing = 1.sp
                    )
                }

                Spacer(Modifier.weight(1f))

                IconButton(onClick = { onNavigate(Destination.SETTINGS) }) {
                    Text(
                        text = "⚙",
                        color = Color(0xFFA1AAB8),
                        fontSize = 21.sp
                    )
                }
            }

            Spacer(Modifier.height(16.dp))

            Text(
                text = "KHÔNG GIAN LÀM VIỆC",
                color = Color(0xFF22C55E),
                fontSize = 10.sp,
                fontWeight = FontWeight.SemiBold,
                letterSpacing = 1.7.sp
            )
            Spacer(Modifier.height(8.dp))
            Text(
                text = "Chọn điểm bắt đầu",
                color = Color(0xFFF8FAFC),
                fontSize = 29.sp,
                fontWeight = FontWeight.Bold
            )
            Spacer(Modifier.height(7.dp))
            Text(
                text = "Mọi công việc được xử lý và lưu trữ tại thiết bị.",
                color = Color(0xFFA1AAB8),
                fontSize = 13.sp
            )

            Spacer(Modifier.height(14.dp))

            FeatureActionCard(
                title = "Xây dựng",
                description = "Phân tích và mô hình hóa một màn hình.",
                eyebrow = "HÀNH ĐỘNG CHÍNH",
                primary = true,
                compact = true,
                onClick = { onNavigate(Destination.BUILD) }
            )

            Spacer(Modifier.height(8.dp))

            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.spacedBy(12.dp)
            ) {
                FeatureActionCard(
                    title = "Luồng",
                    description = "Liên kết nhiều màn hình.",
                    eyebrow = "QUY TRÌNH",
                    compact = true,
                    modifier = Modifier.weight(1f),
                    onClick = { onNavigate(Destination.FLOW) }
                )
                FeatureActionCard(
                    title = "Mẫu",
                    description = "Dữ liệu có thể tái sử dụng.",
                    eyebrow = "LƯU TRỮ",
                    compact = true,
                    modifier = Modifier.weight(1f),
                    onClick = { onNavigate(Destination.TEMPLATE) }
                )
            }

            Spacer(Modifier.height(8.dp))

            FeatureActionCard(
                title = "Mô phỏng",
                description = "Kiểm thử quy trình trong môi trường ngoại tuyến.",
                eyebrow = "KIỂM THỬ",
                    compact = true,
                onClick = { onNavigate(Destination.SIMULATOR) }
            )

            Spacer(Modifier.height(12.dp))

            FeatureActionCard(
                title = "Mở Live",
                description = "Chọn Xây dựng Live hoặc Luồng Live trước khi tiếp tục.",
                eyebrow = "ĐIỀU KHIỂN TRỰC TIẾP",
                    compact = true,
                onClick = { onNavigate(Destination.LIVE_TYPE) }
            )

            Spacer(Modifier.height(10.dp))
        }
    }
}
