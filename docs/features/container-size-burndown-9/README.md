# Dọn Container(width/height) cứng: đợt 9, xong Q117

> Nhánh: `chore/container-size-burndown-9` · Ngày: 2026-12-20 · Q117

## Việc làm
18 tệp còn lại (1–2 vi phạm mỗi tệp): `sync_widgets`, `text_size_page`, `settings_page`, `account_page`, `about_page`, `quick_note_page`, `notes_page`, `day_tasks`, `calendar_chrome`, `calendar_week_page`, `calendar_event_edit_page`, `delete_info_page`, `consent_page`, `attachments_page`, `app_lock_gate`, `app_shell`, `pinned_page`, `notes_gallery_page`. Mọi `Container(width/height: <số>)` đổi sang token, **giá trị giữ nguyên** nên không đổi hiển thị.
Thêm **một token** còn thiếu `d54 = 54` (khung ở `delete_info_page.dart`) ở `tokens.dart` và `tokens.css` (`--d54`). Không thêm ngoại lệ.

## Trần
Tổng trần giảm **34 → 0**: bảng trần rỗng, mọi `Container(width/height: <số>)` trong `lib` đều dùng token. Commit `test:` hạ trần (đỏ) đi trước commit `chore:`.

## Ảnh
Không có: nhánh `chore/` không bắt buộc ảnh và giao diện không đổi; golden hiện có không đổi và xanh.

## Kiểm thử
Bộ dò xanh, toàn bộ `flutter test` xanh (xem PR). Chưa kiểm trên máy thật.
