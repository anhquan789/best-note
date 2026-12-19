# Dọn Container(width/height) cứng: đợt 7 (Q117)

> Nhánh: `chore/container-size-burndown-7` · Ngày: 2026-12-20 · Q117

## Việc làm
Sáu tệp, mỗi tệp 4 vi phạm: `create_page.dart`, `tags_page.dart`, `sync_conflict_page.dart`, `templates_page.dart`, `folders_page.dart`, `editor_page.dart`. Mọi `Container(width/height: <số>)` đổi sang token có sẵn, **giá trị giữ nguyên** nên không đổi hiển thị: 4→`d4`, 16→`s4`, 20→`d20`, 24→`s6`, 28→`d28`, 36→`d36`, 40→`s10`, 52→`d52`. Không thêm token, không thêm ngoại lệ.

## Trần
Tổng trần giảm **94 → 70** (sáu tệp về 0, bỏ khỏi bảng). Commit `test:` hạ trần (đỏ) đi trước commit `chore:`.

## Ảnh
Không có: nhánh `chore/` không bắt buộc ảnh và giao diện không đổi; golden hiện có không đổi và xanh.

## Kiểm thử
Bộ dò xanh, toàn bộ `flutter test` xanh (xem PR). Chưa kiểm trên máy thật.
