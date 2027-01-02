# Q86: bảng thao tác ghi chú lọc hành động theo vai trò

> Nhánh: `feat/wire-note-actions-by-role` · Ngày: 2026-12-11 · Gói: WP-01 · Màn: `SCR-NOTE-ACTIONS` (bảng ⋯ / giữ lâu ở danh sách Ghi chú), `SCR-NOTE-TRASH` (thùng rác)

## Thay đổi
- Bảng thao tác (`note_actions_sheet.dart`) lấy danh sách hành động từ `availableNoteActions(vai trò, trashed: false)` (gỡ dòng allowlist): hành động không được phép **không hiện** thay vì hiện rồi tắt (bỏ biểu tượng ổ khóa, nhãn "bị khóa" và lớp `NoteActionPermissions` không còn dùng). Người xem / người bình luận chỉ còn **Ghim** kèm một dòng giải thích "chỉ Ghim được; Di chuyển, Gắn thẻ, Nhân đôi, Xóa dành cho Người chỉnh sửa trở lên". "Màu và biểu tượng" cùng quyền với Di chuyển.
- Thùng rác (`trash_page.dart`) quyết định nút Khôi phục / Xóa vĩnh viễn bằng `availableNoteActions(vai trò, trashed: true)`: Khôi phục từ Người chỉnh sửa, Xóa vĩnh viễn từ Quản trị viên (hành vi không đổi, nay có một nguồn quy tắc).
- **Sửa quy tắc**: `availableNoteActions` trước đây chỉ cho ghim từ Người chỉnh sửa, mâu thuẫn với sản phẩm (ghim là riêng của mỗi người, ai cũng dùng được; bảng thao tác, vuốt Q77 và lời giải thích đã hứa vậy). Nay `pin` có ở mọi vai trò; test quy tắc tương ứng được cập nhật.
- ARB: `noteActViewOnlyHint` thay `noteActLockedHint`; bỏ `noteActSemanticsLocked` (không còn nút bị khóa).

## Kiểm thử (viết trước)
- `test/notes/note_actions_sheet_test.dart`: chủ sở hữu / quản trị / editor thấy đủ 6 mục và không có ghi chú "chỉ xem"; commenter / viewer chỉ có Ghim, các mục sửa biến mất, có dòng giải thích, Ghim dùng được; Semantics không còn nhãn "bị khóa".
- `test/notes_logic/note_actions_test.dart`: ma trận vai trò × trạng thái (ghi chú trong thùng rác: khôi phục từ editor, xóa vĩnh viễn từ admin, commenter/viewer không có gì), ghim cho mọi vai trò.
- `test/notes/note_style_entry_test.dart` (người xem không còn dòng Màu và biểu tượng) và `test/trash/trash_page_test.dart` (vẫn xanh) cập nhật/giữ.
- Xóa `test/notes/note_action_permissions_test.dart` cùng lớp `NoteActionPermissions` mà nó kiểm (đã thay bằng ma trận của `availableNoteActions`).

## Ảnh chụp
Bảng thao tác ở ghi chú "Họp ngân sách quý 1", iPhone 17 Pro:
| Trường hợp | Ảnh |
|---|---|
| Chủ sở hữu, vi sáng (đủ 6 mục) | ![](screenshots/actions-owner-vi-light.png) |
| Người xem, vi tối (chỉ Ghim + giải thích) | ![](screenshots/actions-viewer-vi-dark.png) |
| Người xem, ja sáng | ![](screenshots/actions-viewer-ja-light.png) |
| Chủ sở hữu, ja tối | ![](screenshots/actions-owner-ja-dark.png) |

## Giới hạn
Bảng chưa có mục Chia sẻ / Xuất dù `availableNoteActions` có (chúng nằm ở màn khác); trạng thái "ghi chú trong thùng rác" được áp dụng ở trang Thùng rác chứ chưa có bảng thao tác riêng cho ghi chú đã xóa.
