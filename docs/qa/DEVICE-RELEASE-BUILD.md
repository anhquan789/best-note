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
| Bấm thông báo của việc | Đạt (đợt 3) | Mở màn Ngày và thấy việc |

## Đợt 3: thử lại sau khi sửa

31/12/2026, APK release flavor `staging` (`main_prod`) build từ `staging` có #830, #832, #833 (và nhánh #834, không đổi phần được thử), Android Emulator Pixel 7a chỉ đọc.

| Bước | Kết quả | Ghi chú |
|---|---|---|
| Ghi chú vừa tạo: mở Tệp đính kèm, Ảnh, "Việc có hạn" (#832) | Đạt | Đúng ghi chú, không còn "Not found" |
| Đặt nhắc khi thông báo tắt, bật quyền **trong app** (#833) | Đạt | Có báo thức ngay, không mở lại app |
| Thu quyền, đổi giờ, cấp quyền **bên ngoài app** rồi quay lại (#833) | Đạt | Lúc còn ở nền vẫn là báo thức cũ; quay lại thì đổi sang giờ mới |
| Nhắc việc khi app đã bị hệ điều hành đóng | Đạt | Giờ đích 00:47, thấy lúc 00:48:22 |
| Bấm thông báo nhắc việc (#830) | Đạt | Màn Ngày, việc hiện ở giờ hạn |
| Log máy | Xem một phần | Giữa đợt, lọc `E flutter`, `PlatformException`, `FATAL` không thấy gì; đợt này không lọc lỗi thiếu lớp hay tài nguyên (hai đợt trước không thấy) |

Không cần thêm quy tắc giữ mã R8 cho các luồng trên.

## Lỗi và điểm cần xem

- **Cần quyết định (chưa sửa):** giờ yên lặng mặc định 22:00–07:00. Màn Thông báo ghi "không tiếng, không rung, thông báo vẫn vào danh sách", nhưng nhắc rơi vào khoảng đó bị dời tới 07:00, hoặc bị **bỏ hẳn** nếu 07:00 đã sau giờ hạn (`quiet_hours_plan.dart`). Ví dụ lúc 00:44 đặt việc hạn 01:02, nhắc trước 15 phút: app hiện "remind 15 minutes before" nhưng không có báo thức nào, cũng không báo gì.
- **Lỗi (đã sửa, PR #831):** mức nhắc hiện tiếng Việt khi app chạy tiếng Anh.
- **Lỗi (đã sửa, PR #832):** trong ghi chú vừa tạo, chip Tệp đính kèm, Ảnh, "Việc có hạn" mở ra trang "Not found: /notes/edit//…" (mã ghi chú rỗng). Rời rồi mở lại thì dùng được. Không riêng bản release.
- **Lỗi (đã sửa, PR #833):** bật quyền thông báo ngay trong app không đặt lịch cho các nhắc đã có; ra nền rồi vào lại cũng không. Tắt hẳn rồi mở lại mới có báo thức. Không riêng bản release.
- Ô tiêu đề ghi chú mới không tự nhận con trỏ dù màn ghi "Cursor starts in the title". Chưa so với bản debug.
- Chế độ "chỉ máy này": tệp đính kèm ghi "đang chờ có mạng để tải lên" dù không có tài khoản nào để tải. Chưa so với bản debug.

## Chưa thử

- Liên kết mời: bản thử trộn Dart `prod` với scheme `staging` nên app bỏ qua liên kết.
- Màn chỉ dành cho debug: chưa rà đủ từng màn.
- iOS: Simulator không chạy được bản release lẫn profile (Flutter từ chối build), nên tiêu chí "bản profile cho iOS" cần máy thật.
- Đăng nhập, đồng bộ, Firebase thật; khóa ký thật; máy thật.
