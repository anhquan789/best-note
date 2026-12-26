# Dọn Container(width/height) cứng: đợt 8 (Q117)

> Nhánh: `chore/container-size-burndown-8` · Ngày: 2026-12-20 · Q117

## Việc làm
Chín tệp, mỗi tệp 4 vi phạm: `timezone_sheet.dart`, `scope_chooser.dart`, `repeat_sheet.dart`, `invitees_sheet.dart`, `color_sheet.dart`, `calendar_event_page.dart`, `delete_owner_page.dart`, `delete_done_page.dart`, `role_sheet.dart`. Mọi `Container(width/height: <số>)` đổi sang token có sẵn, **giá trị giữ nguyên** nên không đổi hiển thị: 6→`d6`, 8→`s2`, 10→`d10`, 20→`d20`, 22→`d22`, 24→`s6`, 28→`d28`, 40→`s10`, 52→`d52`, 84→`d84`. Không thêm token, không thêm ngoại lệ.
Theo ghi chú review của #494: hai `Border.all(width: 1.5)` ở `templates_page.dart` đổi sang `AppTokens.d1p5` (cùng giá trị).

## Trần
Tổng trần giảm **70 → 34** (chín tệp về 0, bỏ khỏi bảng). Commit `test:` hạ trần (đỏ) đi trước commit `chore:`.

## Ảnh
Không có: nhánh `chore/` không bắt buộc ảnh và giao diện không đổi; golden hiện có không đổi và xanh.

## Kiểm thử
Bộ dò xanh, toàn bộ `flutter test` xanh (xem PR). Chưa kiểm trên máy thật.
