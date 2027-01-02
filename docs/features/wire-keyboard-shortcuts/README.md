# Q87: phím tắt bàn phím ngoài / iPad hoạt động thật

> Nhánh: `feat/wire-keyboard-shortcuts` · Ngày: 2026-12-11 · Gói: WP-15 · Màn: `SCR-SET-SHORTCUTS` (bảng phím tắt; prototype `12-settings-more/set-keys.html`)

## Thay đổi
- Mới `AppShortcutsHost` (`core/widgets/app_shortcuts.dart`) bọc cả ứng dụng (`MaterialApp.router builder`, nên mọi tiêu điểm ở dưới nó), dùng `Shortcuts` + `Actions` của Flutter. Phím tắt tra bằng `shortcutFor`/bảng `shortcutDefs` (gỡ dòng allowlist `shortcutFor`):
  | Phím | Hành động |
  |---|---|
  | ⌘N | Ghi chú mới (`/notes/new`) |
  | ⌘⇧N | Ghi chú nhanh (`/notes/quick`) |
  | ⌘F | Tìm kiếm (`/notes/search`) |
  | ⌘, | Cài đặt |
  | ⌘[ | Quay lại |
- Mỗi phím chạy với ⌘ hoặc Ctrl (bàn phím không có ⌘); thừa/thiếu ⇧ thì không khớp (⌘⇧F không có trong bảng nên không làm gì).
- **Không chạy khi đang gõ trong ô nhập** (tiêu điểm nằm trong `EditableText`), để ⌘ + chữ thuộc về ô nhập; không chạy khi thiếu quyền (`canRunShortcut`: ⌘N, ⌘⇧N cần quyền sửa nên Người xem/bình luận không chạy, ⌘F vẫn chạy); không chạy khi chưa đăng nhập / chưa chọn không gian.
- Màn "Phím tắt iPad" vẫn liệt kê đủ bảng `shortcutDefs` theo nhóm (test hiện có `shortcuts_page_test`); các phím lịch (⌘T, ⌘←/→, ⌘1-3, ⌘⇧E) và soạn thảo (⌘B/I/U/Z) có trong bảng nhưng cần màn Lịch / trình soạn thảo đọc chúng nên chưa chạy ở bản này (xem Giới hạn). Không thêm chuỗi ARB.

## Kiểm thử (`test/settings_more2/keyboard_shortcuts_test.dart`, viết trước)
Mô phỏng tổ hợp phím: ⌘N/⌘⇧N/⌘F/⌘, mở đúng màn; ⌘[ quay lại; Ctrl như ⌘; chữ thường không có ⌘ và ⌘⇧F không làm gì; commenter/viewer: ⌘N, ⌘⇧N không chạy, ⌘F chạy; đang gõ trong ô nhập thì không chạy, rời ô nhập thì chạy; chưa đăng nhập thì không chạy; bảng tra: mọi phím có hành động đều tra được bằng `shortcutFor` và khớp `matchShortcut`; và trong ứng dụng thật (`BestNoteApp`) ⌘F mở Tìm kiếm, ⌘N mở Ghi chú mới.

## Ảnh chụp
Màn "Phím tắt iPad" (bảng tra), iPhone 17 Pro:
| | Sáng | Tối |
|---|---|---|
| vi | ![vi sáng](screenshots/shortcuts-vi-light.png) | ![vi tối](screenshots/shortcuts-vi-dark.png) |
| ja | ![ja sáng](screenshots/shortcuts-ja-light.png) | ![ja tối](screenshots/shortcuts-ja-dark.png) |

## Giới hạn
Phím tắt lịch và soạn thảo chưa chạy (cần Lịch/trình soạn thảo đọc `Intent`, để task riêng). Simulator không gửi được phím ⌘ nên ảnh chỉ chụp bảng tra; hành vi phím được kiểm bằng widget test.
