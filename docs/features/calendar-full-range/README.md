# Q299: lịch và việc ở mọi ngày có trong máy

Trước: chỉ đọc từ tháng -2 đến tháng +2, ngoài đó báo "chưa được tải về máy, cần mạng" dù dữ liệu nằm trong DB máy; sự kiện tạo cho sáu tháng sau không xem lại được; việc quá hạn trên hai tháng biến mất.

Sau:

- Khoảng nền ±2 tháng vẫn như cũ (lời nhắc dùng khoảng này). Màn đang mở cần ngày ngoài đó thì nạp thêm đúng khoảng ấy (±2 tháng quanh nó), không nạp cả đời. Vuốt tháng không đọc lại mỗi lần.
- Áp dụng cho tháng, tuần, ngày, lịch ngày, danh sách, ghi chú ngày; bản kéo từ máy khác vẫn tự hiện.
- Sự kiện vừa tạo, vừa sửa hoặc mở thẳng bằng đường dẫn được giữ trong danh sách.
- Việc chưa xong quá hạn lâu vẫn nằm trong nhóm quá hạn.
- Tìm kiếm tìm trong mọi sự kiện của máy.
- Ghi chú của sự kiện ở xa không còn bị báo "sự kiện đã xóa"; dòng thời gian của chuỗi ở xa mở được; tìm ghi chú họp đủ 180 ngày trước.
- "Cần mạng" chỉ còn khi đang bật đồng bộ mà chưa đồng bộ xong lần nào và ngày đó đang trống.
- Kho giả (debug, test) giữ hành vi cũ.

Giới hạn: lời nhắc vẫn lên lịch theo khoảng nền (cộng các sự kiện đang nạp). Chưa đo trên máy thật với dữ liệu lớn.

Chuỗi chờ chủ dự án duyệt (vi/en/ja): `calOfflineAll` (mới), `searchOffline` (đổi).

| Sáng | Tối |
|---|---|
| ![](screenshots/thang-sau-2-nam-sang.png) | ![](screenshots/thang-sau-2-nam-toi.png) |
