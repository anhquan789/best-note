# Nhãn giờ tự đổi khi qua nửa đêm (Q248)

**Lỗi:** app để mở qua nửa đêm (hoặc mở lại từ nền) thì nhãn theo ngày đứng yên: ghi chú vẫn ghi "08:00" thay vì "Hôm qua",
bình luận, việc của cuộc họp, thùng rác, thông báo chỉ đọc đồng hồ một lần lúc dựng.

**Sửa:**
- `DayWatcher` ở gốc app kiểm mỗi đầu phút và khi mở lại từ nền; `dayProvider` chỉ báo đổi khi sang ngày mới (giờ máy hoặc múi giờ người xem).
- Kho ghi chú không còn lưu sẵn nhãn: nhãn tính lúc vẽ từ `updatedAtUtc` (`NoteTimeLabel`), chỉ phần nhãn dựng lại, không tải lại danh sách.
- Cùng cách cho bình luận, việc từ họp (và tìm trong ghi chú họp), thùng rác, thông báo, hạn việc trong ghi chú, thiết bị, trạng thái đồng bộ.

**Chưa đổi:** lời mời đang chờ ở Thành viên, trang Ngôn ngữ, Cài đặt đồng bộ vẫn đọc đồng hồ một lần.

**Kiểm:** `app/test/core/day_rollover_test.dart` (đồng hồ giả qua nửa đêm và quay lại từ nền).

| | Trước nửa đêm | Sau nửa đêm |
| --- | --- | --- |
| Sáng | ![](screenshots/truoc-nua-dem-sang.png) | ![](screenshots/sau-nua-dem-sang.png) |
| Tối | ![](screenshots/truoc-nua-dem-toi.png) | ![](screenshots/sau-nua-dem-toi.png) |
