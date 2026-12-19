# Màu/biểu tượng ghi chú, Checklist có hạn và nhắc, Liên kết giữa ghi chú

> Nhánh: `feat/note-style-checkdue-backlink` · Ngày: 2026-12-04 · PR: xem PR

## Mục tiêu
WP-04 lát 2: đặt màu và biểu tượng cho ghi chú (`SCR-NOTE-STYLE`), xem/đặt hạn và nhắc cho các việc cần làm trong ghi chú (`SCR-NOTE-CHECKDUE`), liên kết `[[Tên ghi chú]]` giữa các ghi chú kèm mục "Được nhắc ở" (`SCR-NOTE-BACKLINK`).

## Cách hoạt động
- **Màu và biểu tượng**: bảng thao tác ghi chú có dòng "Màu và biểu tượng" → `/notes/style/:id` (8 màu theo token, 12 biểu tượng, xem trước, Đặt lại / Áp dụng). Lưu bền ở `notes.color_index` + `notes.icon` (Drift v10), `setStyle` tăng revision và xếp outbox `update` `{colorIndex, icon}`; giá trị lạ về mặc định. Danh sách hiện ô biểu tượng khi ghi chú đã chọn biểu tượng; nhân đôi giữ màu/biểu tượng. Người xem mở được nhưng bị khóa.
- **Checklist có hạn và nhắc**: chip "Việc có hạn · N" trong trình soạn thảo → `/notes/edit/:id/checkdue`: mỗi việc cần làm có chip hạn tô theo trạng thái (hôm nay, quá hạn, chưa đặt, đã xong), tóm tắt, chạm để đặt hạn/giờ/người nhận/mức nhắc (sheet giao việc có thêm "Nhắc việc": không / đúng hạn / 15 phút / 1 giờ). Mức nhắc lưu ở `tasks.remind_minutes` (v10) và đi trong payload việc. Lời nhắc dùng chung bộ lập lịch và cổng quyền với nhắc sự kiện (`planAllReminders`): **chưa cấp quyền thông báo thì không lập lịch gì**, màn hiện thẻ giải thích + nút "Bật thông báo"; bản release chưa có bộ lập lịch thật thì báo "chưa khả dụng". Việc chỉ có ngày nhắc lúc 09:00.
- **Liên kết**: chip "Liên kết" → `/notes/edit/:id/links`: liên kết trong ghi chú (liên kết tới ghi chú đã xóa/đổi tên hiện "không còn", gạch ngang, không mở), nút "Thêm liên kết" (chọn ghi chú, chèn `[[Tiêu đề]]` vào cuối và lưu ngay), mục "Được nhắc ở N" kèm đoạn trích tô sáng. So khớp không phân biệt hoa/thường và dấu, ô bảng cũng tính.
- Trạng thái: mặc định, rỗng, đang tải, lỗi, chỉ xem; chữ lớn 200% không tràn.

## Quyết định
- Liên kết là văn bản `[[Tiêu đề]]` tra theo tiêu đề (chưa lưu id) nên đổi tên ghi chú đích làm liên kết thành "không còn"; chip liên kết ngay trong thân văn bản chưa làm (hiện dạng chữ).
- Không có "Bỏ hạn": kho việc hiện chưa có thao tác xóa; chỉ bỏ nhắc.
- Việc chỉ nằm trong cửa sổ ±2 tháng quanh hôm nay được tải nên việc hạn xa hơn hiện "chưa đặt hạn" (cùng giới hạn với trình soạn thảo).
- Bản dev dùng bộ lập lịch giả; chưa có thông báo hệ điều hành thật (TODO nối `flutter_local_notifications`).

## Ảnh chụp
Sáng/tối đủ cặp trong `screenshots/`: `list-icons`, `style-entry`, `style`, `style-changed`, `editor-chips`, `checkdue`, `checkdue-sheet`, `links`, `links-empty`.

| Danh sách | Bảng thao tác | Màu và biểu tượng | Đã đổi |
|---|---|---|---|
| ![](screenshots/list-icons-light.png) | ![](screenshots/style-entry-light.png) | ![](screenshots/style-light.png) | ![](screenshots/style-changed-light.png) |
| ![](screenshots/list-icons-dark.png) | ![](screenshots/style-entry-dark.png) | ![](screenshots/style-dark.png) | ![](screenshots/style-changed-dark.png) |

| Chip trong ghi chú | Checklist có hạn | Sheet nhắc | Liên kết | Liên kết rỗng |
|---|---|---|---|---|
| ![](screenshots/editor-chips-light.png) | ![](screenshots/checkdue-light.png) | ![](screenshots/checkdue-sheet-light.png) | ![](screenshots/links-light.png) | ![](screenshots/links-empty-light.png) |
| ![](screenshots/editor-chips-dark.png) | ![](screenshots/checkdue-dark.png) | ![](screenshots/checkdue-sheet-dark.png) | ![](screenshots/links-dark.png) | ![](screenshots/links-empty-dark.png) |

## Kiểm thử
- Logic: `test/core/note_style_test.dart`, `note_links_test.dart`, `test/data/task_reminders_test.dart`.
- Lưu bền/outbox/migration: `test/data/contract/note_style_test.dart`, `test/data/db/note_style_remind_db_test.dart` (v9 → v10), `test/data/providers/note_link_index_test.dart`, `test/tasks/task_remind_notifier_test.dart`, `test/reminders/task_reminder_coordinator_test.dart`.
- Giao diện: `test/notes/note_style_page_test.dart`, `note_style_entry_test.dart`, `test/editor/note_checkdue_page_test.dart`, `note_links_page_test.dart`, `editor_append_link_test.dart`.
- Ca biên: giá trị lạ, ghi chú trong thùng rác, liên kết tới ghi chú đã xóa, không nhắc khi chưa cấp quyền (3 trạng thái), người xem, ghi chú rỗng việc, lỗi tải.

## Ghi chú / việc còn lại
- Chip liên kết trong thân văn bản, liên kết theo id, "Bỏ hạn", icon ở lưới/widget/ghim.
