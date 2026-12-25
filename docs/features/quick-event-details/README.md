# Tạo nhanh sự kiện: các nút làm thật, và Nhân bản (Q259)

**Lỗi:** chạm giờ, múi giờ, "Thêm chi tiết" ở tạo nhanh và "Nhân bản" sự kiện chỉ báo "sẽ có ở bước sau".

**Sửa:**
- Chạm giờ / múi giờ mở bảng chọn có sẵn rồi áp vào sự kiện. Đổi múi giờ giữ nguyên thời điểm (như màn sửa).
- "Thêm chi tiết" mang tiêu đề, ngày, giờ, lặp, múi giờ sang màn sửa ở chế độ tạo mới (`/calendar/new`). Chưa bấm Lưu thì không có sự kiện nào; mở thẳng địa chỉ thì về Lịch.
- "Nhân bản" tạo sự kiện mới cùng tiêu đề, giờ, địa điểm, người tham gia, lời nhắc, màu; không kéo theo ghi chú liên kết; sự kiện lặp chỉ lấy lần đang xem, không lặp.

**Chữ mới, chờ chủ dự án duyệt:** `calDuplicated` (vi "Đã nhân bản sự kiện", en "Event duplicated", ja "予定を複製しました").

**Kiểm:** `app/test/calendar/quick_event_details_test.dart`.

| Sáng | Tối |
| --- | --- |
| ![](screenshots/them-chi-tiet-sang.png) | ![](screenshots/them-chi-tiet-toi.png) |
