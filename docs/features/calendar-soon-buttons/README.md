# Nút ở các màn Lịch mở màn thật (Q258)

**Lỗi:** nút Tìm, "⋯" và "Chi tiết" (băng ngoại tuyến) ở nhiều màn Lịch chỉ báo "sẽ có ở bước sau" dù màn đích đã có.

**Sửa:**
- Tìm mở `/calendar/search`: màn tìm kiếm, sẵn tab Sự kiện, quay lại về đúng màn Lịch.
- "⋯" ở ngày, tuần, tháng, danh sách mở cùng một bảng. Mục "Widget lịch" bị ẩn vì chưa có màn.
- "Chi tiết" mở `/calendar/offline`.
- Bỏ các chuỗi `calSearchSoon`, `calMoreSoon`, `calOfflineDetailsSoon`, `calWidget`.

**Kiểm:** `app/test/calendar/calendar_buttons_test.dart`. Màn một ngày (`/calendar/date/...`) giữ bảng "⋯" riêng của nó (đổi góc nhìn).

| Sáng | Tối |
| --- | --- |
| ![](screenshots/bang-them-sang.png) | ![](screenshots/bang-them-toi.png) |
