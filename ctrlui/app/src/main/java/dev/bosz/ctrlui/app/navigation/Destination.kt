package dev.bosz.ctrlui.app.navigation

enum class Destination(
    val route: String,
    val title: String,
    val description: String
) {
    HOME(
        "home",
        "Trung tâm",
        "Không gian điều hướng chính của CtrlUi."
    ),
    BUILD(
        "build",
        "Xây dựng",
        "Phân tích và mô hình hóa một màn hình thành dữ liệu Node."
    ),
    FLOW(
        "flow",
        "Luồng",
        "Liên kết nhiều màn hình thành một quy trình liên tục."
    ),
    TEMPLATE(
        "template",
        "Mẫu",
        "Quản lý dữ liệu quy trình có thể tái sử dụng."
    ),
    SIMULATOR(
        "simulator",
        "Mô phỏng",
        "Kiểm thử quy trình trong môi trường ngoại tuyến."
    ),
    LIVE_TYPE(
        "live-type",
        "Mở Live",
        "Chọn loại phiên trước khi đi tiếp."
    ),
    LIVE_BUILD_SETUP(
        "live-build-setup",
        "Xây dựng Live",
        "Lối vào phiên Xây dựng trực tiếp."
    ),
    LIVE_FLOW_SETUP(
        "live-flow-setup",
        "Luồng Live",
        "Lối vào phiên Luồng trực tiếp."
    ),
    SETTINGS(
        "settings",
        "Cài đặt",
        "Thiết lập ứng dụng CtrlUi."
    );

    companion object {
        fun fromRoute(route: String): Destination =
            entries.firstOrNull { it.route == route } ?: HOME
    }
}
