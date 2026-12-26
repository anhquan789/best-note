# Dọn Container(width/height) cứng: đợt 5 (Q117)

> Nhánh: `chore/container-size-burndown-5` · Ngày: 2026-12-20 · Q117

## Việc làm
Ba tệp nhiều vi phạm nhất còn lại: `appearance_page.dart` (6), `calendar_page.dart` (6), `calendar_day_page.dart` (6). Mọi `Container(width/height: <số>)` đổi sang token có sẵn, **giá trị giữ nguyên** nên không đổi hiển thị: 72→`d72`, 56→`touchLg`, 6→`d6`, 40→`s10`, 28→`d28`, 4→`d4`, 36→`d36`, 32→`s8`, 10→`d10`. Không thêm token, không thêm ngoại lệ.

## Trần
Tổng trần giảm **127 → 109** (ba tệp về 0, bỏ khỏi bảng). Commit `test:` hạ trần (đỏ) đi trước commit `chore:`.

## Ảnh
Không có: nhánh `chore/` không bắt buộc ảnh và giao diện không đổi; golden hiện có của lịch tháng/ngày và giao diện không đổi và xanh.

## Kiểm thử
Bộ dò xanh, toàn bộ `flutter test` xanh (xem PR). Chưa kiểm trên máy thật.
