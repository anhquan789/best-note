# Không mở được dữ liệu trên máy (Q325)

Lúc mở app (và khi đổi tài khoản) cơ sở dữ liệu được mở, nâng cấp nếu cần rồi soát (`PRAGMA quick_check`). Không đạt thì cả app thay bằng màn báo lỗi có nút "Thử lại"; app không xóa, không ghi đè tệp và không đồng bộ.

| Sáng | Tối |
|---|---|
| ![hỏng](screenshots/corrupt-light.png) | ![hỏng](screenshots/corrupt-dark.png) |
| ![mới hơn](screenshots/newer-light.png) | ![mới hơn](screenshots/newer-dark.png) |

Ảnh dựng từ widget test. Chưa thử trên máy thật.

Trong lúc soát hoặc khi chưa mở được, app không đồng bộ và không tự dọn thùng rác. Một dòng trái ràng buộc (vẫn đọc được) không bị coi là tệp hỏng.
