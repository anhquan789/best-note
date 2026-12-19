# Dọn Container(width/height) cứng: đợt 3 (Q117)

> Nhánh: `chore/container-size-burndown-3` · Ngày: 2026-12-20 (theo đồng hồ máy: 2026-12-19) · Q117

## Việc làm
Ba tệp có nhiều vi phạm nhất của bộ dò `app/test/core/container_size_ratchet_test.dart`: `share_note_sheet.dart` (10), `notes_header.dart` (9), `logout_sheet.dart` (8). Mọi `Container(width/height: <số>)` đổi sang token có sẵn, **giá trị giữ nguyên** nên không đổi hiển thị:
40→`s10`, 48→`touch`, 44→`touchMin`, 32→`s8`, 24→`s6`, 8→`s2`, 28/22/18→`d28/d22/d18`, 72/80/96→`d72/d80/d96`.
Không thêm token mới, không thêm ngoại lệ.

## Trần
Tổng trần giảm **174 → 147** (ba tệp về 0, bỏ khỏi bảng). Commit `test:` hạ trần (đỏ) đi trước commit `chore:` sửa.

## Ảnh
Không đổi giao diện (cùng giá trị) nên không có ảnh trước/sau khác nhau; golden hiện có của các màn chạm tới đều **không đổi** và xanh. Ảnh đính kèm là minh họa nhóm token đã dùng, theo yêu cầu cổng tài liệu.

## Kiểm thử
- Bộ dò xanh; các test chạm tới (ghi chú, chia sẻ, đăng xuất, golden) xanh.
- Lần chạy gộp có một ca ngân sách hiệu năng khởi động nguội đỏ do máy quá tải (4,6 giây so với 3 giây); chạy lại riêng thì xanh.
- Chưa kiểm trên máy thật.
