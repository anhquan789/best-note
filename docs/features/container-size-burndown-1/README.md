# Giảm `Container(width/height)` số cứng, đợt 1

> Nhánh: `chore/container-size-burndown` · Ngày: 2026-12-13 · PR: Q117 (đợt 1) · Gói: WP-19 (nối Q114 #377) · Không đổi hiển thị.

## Mục tiêu
Bộ dò `app/test/core/container_size_ratchet_test.dart` ghi trần 251 tham số `Container(width|height: <số>)` cứng ở 53 tệp, trái CLAUDE.md. Đợt này dọn ba tệp nhiều nhất rồi hạ trần.

## Thay đổi
- **Trần tổng 251 → 220** (−31): `features/workspace/join_page.dart` 11 → 0, `features/calendar/calendar_date_page.dart` 10 → 0, `features/calendar/widgets/hour_grid.dart` 10 → 0. Còn 50 tệp.
- Mỗi số cứng thay bằng token **cùng giá trị**: `d4`, `d5`, `d10`, `d20`, `d28`, `d34`, `d36`, `d1p5`, `sHalf` (2) và các token cỡ có sẵn. Ba giá trị chưa có nên thêm ở **cả** `app/lib/core/theme/tokens.dart` và `design/prototype/assets/css/tokens.css` (không đổi theo sáng/tối): `d56` (56, nút tròn lớn), `d64` (64), `d84` (84, vòng avatar ở màn tham gia).
- Không thêm ngoại lệ mới; test cấm thanh kéo và bộ dò cũ vẫn xanh.

## Ảnh chụp
Không đổi hiển thị nên không có ảnh mới. Bằng chứng:
- Với **cả 19 dòng đã sửa**, thay mỗi `AppTokens.x` bằng giá trị của nó trong `tokens.dart` cho lại đúng dòng cũ (kiểm bằng script, 0 lệch).
- Toàn bộ `flutter test` (gồm `test/golden` và golden lịch ngày/tuần, màn tham gia) xanh, golden không đổi.

## Kiểm thử
- `app/test/core/container_size_ratchet_test.dart` (trần mới 220, đỏ trước khi sửa mã); `flutter test` toàn bộ.

## Ghi chú / việc còn lại
Các tệp nhiều nhất còn lại: `calendar_page.dart` 8, `logout_sheet.dart` 8, `welcome_page.dart`/`choose_page.dart`/`intro_page.dart`/`delete_confirm_page.dart` 9 mỗi tệp… Dọn tiếp theo bảng trần trong test.
