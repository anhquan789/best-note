# Q79: lọc việc từ cuộc họp theo người được giao

> Nhánh: `feat/wire-tasks-by-assignee` · Ngày: 2026-12-11 · Gói: WP-10 · Màn: `SCR-MEET-TODO` (prototype `06-calendar-notes/meet-todo.html`, chỉ có Tất cả / Của tôi; mở rộng theo backlog Q79)

## Thay đổi
- Hàng lọc ở "Việc từ cuộc họp" có thêm **một nút cho từng đồng đội đang có việc** (không kể mình, mình đã có "Của tôi"), nhãn `Tên (số việc đang mở)`. Số đếm dùng `tasksAssignedTo` (gỡ dòng allowlist).
- Chỉ một lựa chọn tại một lúc: Tất cả / Của tôi / một người. Bấm lại nút người đang chọn thì bỏ chọn, trả đủ việc. Tiến độ "x/y việc xong" tính lại theo người đang chọn, như "Của tôi".
- Người đang chọn không còn việc đang mở: trạng thái rỗng nêu tên ("Tên không có việc nào đang mở") kèm gợi ý bật "Hiện việc đã xong".
- ARB mới (vi/en/ja): `meetTasksPersonChip`, `meetTasksPersonEmpty`, `meetTasksPersonEmptyText`.
- Nút có Semantics `button` + `selected`, nhãn gồm tên và số việc; hàng nút xuống dòng (`Wrap`) nên không tràn ở 200%.

## Kiểm thử (`test/calendar/meeting_tasks_by_person_test.dart`, viết trước)
Có nút đúng người (không có mình, không có người không việc) kèm số; chọn người chỉ còn việc người đó và tiến độ tính lại, bấm lại trả đủ; "Tất cả" bỏ chọn người; chỉ một lựa chọn tại một lúc; người chỉ có việc đã xong thì rỗng có chữ, bật "Hiện việc đã xong" thì thấy việc; Semantics; 200% + nền tối không tràn. Test cũ của trang vẫn xanh.

## Ảnh chụp
iPhone 17 Pro:
| | Sáng | Tối |
|---|---|---|
| Chọn Linh Trần | ![vi](screenshots/person-vi-light.png) (vi) · ![ja](screenshots/person-ja-light.png) (ja) | |
| Người không còn việc mở (trạng thái rỗng) | | ![vi](screenshots/empty-vi-dark.png) (vi) · ![ja](screenshots/empty-ja-dark.png) (ja) |

## Giới hạn
Nút người chỉ gồm đồng đội có ít nhất một việc từ họp (kể cả đã xong); không tìm kiếm tên. Nhiều đồng đội thì hàng nút dài ra theo từng dòng (chưa cuộn ngang). Bản mẫu HTML chưa có nút người nên đây là mở rộng theo backlog.
