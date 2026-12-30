# Bản phát hành trên máy ảo (Q405)

Ngày 2026-12-30. Android Emulator (Pixel 7a, Android 13, `-read-only`). APK release, flavor Android `staging`, ký bằng khóa debug sẵn có; 92,8 MB (APK chung mọi kiến trúc). Thử tay qua `adb`, không đăng nhập, không deploy.

## Bản đã chạy

- `-t lib/main_staging.dart`: mở được, log app không có lỗi thiếu lớp hay tài nguyên. Bản này khởi tạo Firebase staging và bắt đăng nhập thật nên **dừng ở màn đăng nhập**.
- `-t lib/main_prod.dart` (vẫn flavor Android `staging`, cùng cách R8 rút gọn): không có cấu hình Firebase, chạy "dùng trên máy này". Mọi dòng dưới đây là bản này.

```sh
flutter build apk --release --flavor staging -t lib/main_prod.dart
```

## Kết quả (Android)

| Việc kiểm | Kết quả | Ghi chú |
|---|---|---|
| Mở lần đầu, tạo không gian, ghi chú, việc, sự kiện | Đạt | |
| Buộc dừng rồi mở lại còn dữ liệu | Đạt | Ghi chú, ghi chú nhập, tệp đính kèm |
| Cấp quyền thông báo, đặt nhắc sự kiện | Đạt | |
| Nhắc hiện sau khi khởi động lại máy, không mở app | Đạt | Giờ đích 19:05:00, thấy lúc 19:05:28 |
| Biểu tượng thông báo | Đạt | Không bị rút mất khi rút gọn tài nguyên |
| Bấm thông báo mở đúng màn | Đạt | Sự kiện → chi tiết sự kiện |
| Xuất và chia sẻ tệp | Đạt | Mở được bảng chia sẻ của hệ điều hành |
| Nhập tệp Markdown | Đạt | |
| Đính kèm tệp | Đạt | |
| Nền tối, tiếng Nhật | Đạt | |
| Log lỗi thiếu lớp/tài nguyên | Không thấy | Lọc `ClassNotFound`, `NoClassDef`, `Resources.NotFound`, `FATAL EXCEPTION`, `E flutter`, `PlatformException`, `MissingPlugin` |

Không cần thêm quy tắc giữ mã R8 cho các luồng trên.

## Lỗi và điểm cần xem

- **Lỗi:** bảng chọn nhắc và tóm tắt nhắc trên form sự kiện hiện tiếng Việt khi app chạy tiếng Anh (`reminderLabel` gọi không truyền ngôn ngữ trong `reminder_sheet.dart`, `calendar_event_edit_page.dart`). Không riêng bản release. Sửa ở PR `fix/` riêng.
- Ô tiêu đề ghi chú mới không tự nhận con trỏ dù màn ghi "Cursor starts in the title". Chưa so với bản debug.
- Chế độ "chỉ máy này": tệp đính kèm ghi "đang chờ có mạng để tải lên" dù không có tài khoản nào để tải. Chưa so với bản debug.

## Chưa thử

- Nhắc **việc** trên bản release (việc tạo nhanh từ màn Ngày không kèm mức nhắc).
- Liên kết mời: bản thử trộn Dart `prod` với scheme `staging` nên app bỏ qua liên kết.
- Màn chỉ dành cho debug: chưa rà đủ từng màn.
- iOS (bản profile).
- Đăng nhập, đồng bộ, Firebase thật; khóa ký thật; máy thật.
