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
| Nhắc **việc** (đặt trong "Việc có hạn" của ghi chú), app đã đóng | Đạt | Giờ đích 20:45, thấy lúc 20:49:42 (báo thức không chính xác) |
| Bấm thông báo của việc | **Chưa kiểm trên mã hiện tại** | APK này build trước Q404, nên mở `/calendar/day` như hành vi cũ |
| Log lỗi thiếu lớp/tài nguyên | Không thấy | Lọc `ClassNotFound`, `NoClassDef`, `Resources.NotFound`, `FATAL EXCEPTION`, `E flutter`, `PlatformException`, `MissingPlugin` |

Không cần thêm quy tắc giữ mã R8 cho các luồng trên.

## Lỗi và điểm cần xem

- **Lỗi (đã sửa, PR #831):** mức nhắc hiện tiếng Việt khi app chạy tiếng Anh.
- **Lỗi:** trong ghi chú vừa tạo, chip Tệp đính kèm, Ảnh, "Việc có hạn" mở ra trang "Not found: /notes/edit//…" (mã ghi chú rỗng). Rời rồi mở lại thì dùng được. Không riêng bản release.
- **Lỗi:** bật quyền thông báo ngay trong app không đặt lịch cho các nhắc đã có; ra nền rồi vào lại cũng không. Tắt hẳn rồi mở lại mới có báo thức. Không riêng bản release.
- Ô tiêu đề ghi chú mới không tự nhận con trỏ dù màn ghi "Cursor starts in the title". Chưa so với bản debug.
- Chế độ "chỉ máy này": tệp đính kèm ghi "đang chờ có mạng để tải lên" dù không có tài khoản nào để tải. Chưa so với bản debug.

## Chưa thử

- Bấm thông báo của việc trên APK có Q404.
- Liên kết mời: bản thử trộn Dart `prod` với scheme `staging` nên app bỏ qua liên kết.
- Màn chỉ dành cho debug: chưa rà đủ từng màn.
- iOS: Simulator không chạy được bản release lẫn profile (Flutter từ chối build), nên tiêu chí "bản profile cho iOS" cần máy thật.
- Đăng nhập, đồng bộ, Firebase thật; khóa ký thật; máy thật.
