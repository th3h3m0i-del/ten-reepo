# Workspace Editor Scaffold

- Scope: tái cấu trúc Workspace theo thiết kế đã duyệt.
- Image Preview: viewport giới hạn, fit-center, giữ tỷ lệ ảnh.
- Node Workspace: danh sách Node và vùng Editor đọc dữ liệu hiện có.
- Output: dành vùng JSON, PNG, Metadata; hành động chưa triển khai bị disabled.
- AndroidImageWorkspace: đồng bộ phép chiếu ảnh, Bounds và hit-test trong viewport; zoom/pan clamp theo kích thước ảnh hiển thị.
- Không triển khai CRUD, chỉnh thuộc tính/Bounds hoặc export thực tế trong tranche này.
- Không sửa Navigation, Core, Provider hoặc dependency.
- Build debug qua ctrlui-build.sh; visual acceptance vẫn cần kiểm tra trên thiết bị.
