# Dọn Container(width/height) cứng: đợt 6 (Q117)

> Nhánh: `chore/container-size-burndown-6` · Ngày: 2026-12-20 · Q117

## Việc làm
Ba tệp nhiều vi phạm nhất còn lại: `note_row.dart` (5), `calendar_list_page.dart` (5), `legal_page.dart` (5). Mọi `Container(width/height: <số>)` đổi sang token có sẵn, **giá trị giữ nguyên** nên không đổi hiển thị: 4→`d4`, 8→`s2`, 22→`d22`, 34→`d34`, 40→`s10`, 44→`touchMin`, 52→`d52`, 56→`touchLg`. Không thêm token, không thêm ngoại lệ.

## Trần
Tổng trần giảm **109 → 94** (ba tệp về 0, bỏ khỏi bảng). Commit `test:` hạ trần (đỏ) đi trước commit `chore:`.

## Ảnh
Không có: nhánh `chore/` không bắt buộc ảnh và giao diện không đổi; golden hiện có không đổi và xanh.

## Kiểm thử
Bộ dò xanh, toàn bộ `flutter test` xanh (xem PR). Chưa kiểm trên máy thật.
