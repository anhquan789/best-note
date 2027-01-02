# Xuất ghi chú và khóa từng ghi chú

> Nhánh: `feat/note-export-lock` · Ngày: 2026-12-04 · PR: xem PR

## Mục tiêu
WP-05 lát 1: xuất một ghi chú ra tệp Markdown/Văn bản ngay trên máy (`SCR-NOTE-EXPORT`) và khóa riêng từng ghi chú bằng xác thực của thiết bị (`SCR-NOTE-LOCK`), ghi chú khóa không lộ nội dung ở danh sách, tìm kiếm, màn hình đa nhiệm và các đường tắt.

## Cách hoạt động
- **Xuất** (chip "Xuất" trong trình soạn thảo → `/notes/edit/:id/export`): chọn Markdown hoặc Văn bản (PDF bị khóa kèm giải thích, chưa có bộ tạo PDF), "Tạo tệp" → tên tệp từ tiêu đề bỏ dấu (`hop-ke-hoach-quy-4.md`), dung lượng, xem trước, "Chia sẻ" qua `NoteFileSink`. Tạo ngay trên máy, dùng được khi ngoại tuyến. Xuất Markdown rồi đọc lại bằng `markdownToNote` giữ nguyên tiêu đề, thẻ, kiểu khối, chữ, việc đã xong và bảng (test vòng tròn).
- **Khóa** (chip "Khóa" → `/notes/edit/:id/lock`): bật/tắt (tắt phải xác nhận), "Ẩn xem trước ở danh sách" (cũng ẩn khỏi tìm kiếm, tiêu đề vẫn hiện), "Khóa lại sau" Ngay/1 phút/5 phút. Cấu hình lưu trên máy này (`pref.noteLocks`). Bật khi đang xem thì không bị khóa văng ngay.
- **Chặn**: ghi chú khóa chưa mở chỉ hiện màn hình khóa (`NoteLockGate`: không dựng nội dung nên trình đọc màn hình cũng không thấy); mở bằng `AppLockService` (sinh trắc học/mã thiết bị), chỉ thành công mới mở, hủy/lỗi/không hỗ trợ giữ khóa, sai 3 lần chờ 30 giây. App vào nền thì che nội dung ngay (đa nhiệm không lộ); "Ngay" khóa lại khi vào nền và mỗi lần mở lại ghi chú. Mọi màn con của ghi chú (xuất, tìm, phiên bản, liên kết…) bị đưa về màn khóa nếu chưa mở (redirect ở router).
- **Danh sách/tìm kiếm**: `notesProvider` đánh dấu ghi chú khóa (`NoteItem.locked`) và xóa `preview` khi ẩn xem trước, nên danh sách hiện "Ghi chú đã khóa" và tìm kiếm không khớp nội dung (chỉ khớp tiêu đề).

## Quyết định
- PDF: chưa có bộ tạo PDF nên `exportNote` trả null cho PDF và giao diện khóa lựa chọn; chia sẻ tệp ở bản release báo "chưa khả dụng" (null `NoteFileSink`, TODO nối `share_plus`). Bình luận/tệp đính kèm chưa đưa vào tệp xuất (chưa có tính năng bình luận).
- Khóa ghi chú ở bản release chưa có xác thực thật (`AppLockService` null) nên không bật được (tránh tự khóa chết người dùng); cùng TODO `local_auth` với khóa ứng dụng.
- Cấu hình khóa lưu cục bộ theo máy (chưa đồng bộ theo tài khoản): đổi máy là mất cài đặt; TODO(sync).
- Prototype có "Quên mã mở bằng đăng nhập lại" và màn xem trước khóa: chưa làm.

## Giới hạn bảo mật (đọc kỹ)
- Khóa chỉ chặn **ở giao diện** bằng xác thực của thiết bị. Nội dung **không được mã hóa** trong cơ sở dữ liệu hay tệp trên máy; **tiêu đề vẫn hiện** ở danh sách. Ai có máy đã mở khóa, hoặc máy đã root/jailbreak, vẫn đọc được DB. Đừng hiểu đây là mã hóa.

## Rà các đường lộ nội dung (sau review)
Quy tắc chung: ghi chú khóa + "Ẩn xem trước" (`NoteLockSettings.hidesContent`) thì nội dung bị che khỏi mọi nơi dưới đây.
- **Tìm ghi chú họp** (`meetingNotesProvider`): thân để rỗng → chỉ khớp tiêu đề, không có đoạn trích. Đã sửa, có test.
- **Liên kết ngược** (`noteLinkIndexProvider`): nội dung ghi chú khóa không đưa vào nguồn nên không sinh đoạn trích "Được nhắc ở". Đã sửa, có test.
- **Danh sách/ghim** (`notesProvider` → `pinned_page`): `preview` rỗng khi khóa + ẩn xem trước; có test xác nhận ba trường hợp (ẩn, tắt ẩn, không khóa).
- **Việc từ ghi chú khóa** (`SCR-MEET-TODO`, `tasksProvider`) và **nội dung thông báo nhắc việc**: tên việc là dữ liệu của việc (có lịch, người giao), vẫn hiện. Đây là **quyết định có chủ ý**: khóa che ghi chú, không che việc đã giao; ai muốn kín thì không đặt việc trong ghi chú khóa. Ghi vào mục Quyết định.

## Ảnh chụp
Sáng/tối đủ cặp trong `screenshots/`: `editor-chips`, `export`, `export-done`, `lock-off`, `lock-on`, `lock-screen`, `list-locked`.

| Lối vào | Xuất | Đã tạo tệp | Khóa tắt |
|---|---|---|---|
| ![](screenshots/editor-chips-light.png) | ![](screenshots/export-light.png) | ![](screenshots/export-done-light.png) | ![](screenshots/lock-off-light.png) |
| ![](screenshots/editor-chips-dark.png) | ![](screenshots/export-dark.png) | ![](screenshots/export-done-dark.png) | ![](screenshots/lock-off-dark.png) |

| Khóa bật | Màn hình khóa | Danh sách |
|---|---|---|
| ![](screenshots/lock-on-light.png) | ![](screenshots/lock-screen-light.png) | ![](screenshots/list-locked-light.png) |
| ![](screenshots/lock-on-dark.png) | ![](screenshots/lock-screen-dark.png) | ![](screenshots/list-locked-dark.png) |

## Kiểm thử
- `test/note_export_lock/note_export_test.dart` (tên tệp, văn bản, Markdown, vòng tròn, PDF), `note_lock_test.dart` (cấu hình, phiên mở khóa, thử sai, đồng hồ lùi), `note_lock_providers_test.dart` (lưu bền, danh sách, tìm kiếm không lộ nội dung, phiên), `note_export_lock_pages_test.dart` (xuất, cài đặt khóa, màn hình khóa, che khi vào nền, danh sách), `note_lock_router_test.dart` (đường tắt bị chặn).
- Ca biên: tiêu đề rỗng/ký tự cấm/tiếng Nhật/quá dài, dữ liệu cấu hình hỏng, hủy/lỗi plugin, đồng hồ chỉnh lùi, release không có dịch vụ, chữ lớn 200%.

## Ghi chú / việc còn lại
- PDF thật, chia sẻ tệp thật, xác thực thật, đồng bộ cấu hình khóa theo tài khoản, "quên mã", ẩn chip liên kết/tìm trong ghi chú khóa ở các màn khác ngoài danh sách (vẫn được chặn bằng redirect).
