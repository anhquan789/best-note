# Múi giờ theo máy khi chưa chọn ở Hồ sơ (Q254)

**Lỗi:** chưa chọn múi giờ thì app luôn dùng giờ Việt Nam, máy ở Nhật thấy và tạo sự kiện lệch 2 giờ.

**Sửa:**
- Thứ tự: lựa chọn ở Hồ sơ → múi giờ của máy → `Asia/Ho_Chi_Minh` (khi không đọc được hoặc mã lạ).
- Đọc qua cổng `DeviceTimeZone` (`flutter_timezone`, có bản giả); đọc trước khung đầu tiên và đọc lại khi app quay lại từ nền.
- Dữ liệu múi giờ dùng bản đầy đủ (`latest_all`) để nhận cả mã cũ như `Asia/Calcutta`, `Asia/Saigon`.
- Hồ sơ hiện múi giờ của máy kể cả khi không nằm trong bốn lựa chọn; chọn nó nghĩa là theo máy.
- Giờ sự kiện đã lưu không đổi (chỉ đổi cách hiển thị và giờ của sự kiện tạo mới).

**Lưu ý:** máy đang ở ngoài Việt Nam mà chưa từng chọn múi giờ sẽ thấy giờ hiển thị đổi sang giờ của máy sau khi cập nhật.

**Kiểm:** `app/test/core/device_time_zone_test.dart`. Chưa thử plugin trên máy thật.

| Sáng | Tối |
| --- | --- |
| ![](screenshots/ho-so-sang.png) | ![](screenshots/ho-so-toi.png) |
