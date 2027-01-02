# "Mở gần đây" theo ghi chú đã mở (Q253)

**Lỗi:** dải "Mở gần đây" ở màn Ghim và Gần đây chỉ lấy 5 ghi chú đầu danh sách, không liên quan tới việc đã mở.

**Sửa:**
- Mở ghi chú nào (từ đâu cũng được) thì mã ghi chú đó lên đầu dải; hiện tối đa 5 thẻ.
- Chỉ lưu mã, chỉ trên máy, riêng từng tài khoản và không gian. Đăng xuất (gồm sau khi xóa tài khoản) thì xóa, như lịch sử tìm kiếm.
- Ghi chú đã xóa hoặc mất quyền không còn trong danh sách nên không hiện.
- Chưa mở gì thì ẩn dải; không có thẻ nào thì ẩn luôn dòng gợi ý ghim.

**Hệ quả:** người chưa mở ghi chú nào và chưa ghim gì thì không ghim được từ màn này (vẫn ghim được ở menu của danh sách Ghi chú).

**Kiểm:** `app/test/notes/recently_opened_test.dart`.

| Sáng | Tối |
| --- | --- |
| ![](screenshots/mo-gan-day-sang.png) | ![](screenshots/mo-gan-day-toi.png) |
