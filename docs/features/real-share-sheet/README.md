# Q261: cổng chia sẻ thật ở bản phát hành

Trước đây `sharePortProvider` luôn null ở bản phát hành, nên nút Gửi ở liên kết mời, liên kết sự kiện và liên kết ghi chú đều bị ẩn.

- Bản phát hành dùng `SharePlusPort` (`data/export/share_plus_port.dart`, lớp mỏng gọi `share_plus`). Debug và test vẫn dùng cổng giả.
- Cả ba màn dùng chung `SendButton`: truyền vị trí của chính nút (`sharePositionOrigin`, iPad cần để không lỗi).
- Đóng bảng chia sẻ: không báo gì.
- Lỗi nền tảng: hiện "Chưa gửi được. Bạn vẫn sao chép được." dưới nút; nút Sao chép vẫn dùng được.

**Chưa thử trên máy thật** (Android, iPhone, iPad). Test chỉ kiểm qua cổng giả; lớp gọi `share_plus` không chạy được trong test.

Chuỗi mới `shareSendFailed` (vi/en/ja) chờ chủ dự án duyệt.

## Ảnh trạng thái gửi lỗi

| Màn | Sáng | Tối |
|---|---|---|
| Liên kết mời | ![](screenshots/loi-moi-sang.png) | ![](screenshots/loi-moi-toi.png) |
| Liên kết sự kiện | ![](screenshots/loi-su-kien-sang.png) | ![](screenshots/loi-su-kien-toi.png) |
| Liên kết ghi chú | ![](screenshots/loi-ghi-chu-sang.png) | ![](screenshots/loi-ghi-chu-toi.png) |
