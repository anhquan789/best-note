# Dọn Container(width/height) cứng: đợt 4 (Q117)

> Nhánh: `chore/container-size-burndown-4` · Ngày: 2026-12-19 · Q117

## Việc làm
Ba tệp nhiều vi phạm nhất còn lại: `member_widgets.dart` (7), `new_note_page.dart` (7), `assign_task_sheet.dart` (6). Mọi `Container(width/height: <số>)` đổi sang token, **giá trị giữ nguyên** nên không đổi hiển thị: 12→`s3`, 40→`s10`, 24→`s6`, 22→`d22`, 10→`d10`.
Thêm **một token** còn thiếu `d110 = 110` (bề rộng khung ở `new_note_page.dart`), đúng giá trị đang dùng, ở cả `tokens.dart` và `tokens.css` (`--d110`). Không thêm ngoại lệ.

## Trần
Tổng trần giảm **147 → 127** (ba tệp về 0, bỏ khỏi bảng). Commit `test:` hạ trần (đỏ) đi trước commit `chore:`.

## Ảnh
Không có: nhánh `chore/` không bắt buộc ảnh và giao diện không đổi (cùng giá trị); golden hiện có của các màn chạm tới không đổi và xanh.

## Kiểm thử
Bộ dò và bộ so token xanh; các test thành viên, ghi chú mới, giao việc (gồm golden) xanh; `tool/tests/run_all.sh` đạt. Chưa kiểm trên máy thật.
