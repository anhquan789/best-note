# Câu báo không bị bảng đang mở che (Q324)

- Đang mở bảng kéo lên hoặc hộp thoại: mọi câu của `WorkspaceNoticeHost` hiện ở đầu màn, trên lớp phủ (cùng cách với `sheet_message.dart`).
- Không có gì đang mở: vẫn là `SnackBar` như cũ.
- Câu nói thay đổi chưa gửi đã mất: đứng tới khi người dùng tắt (có nút đóng). `SnackBar` bị màn khác tắt thì hiện lại.

| Bảng đang mở | Không có bảng |
|---|---|
| ![sáng](screenshots/sheet-light.png) | ![sáng](screenshots/page-light.png) |
| ![tối](screenshots/sheet-dark.png) | ![tối](screenshots/page-dark.png) |

Ảnh dựng từ widget test, bảng để trống. Chưa thử trên máy thật.
