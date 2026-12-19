# Giảm `Container(width/height)` số cứng, đợt 2

> Nhánh: `chore/container-size-burndown-2` · Ngày: 2026-12-13 · PR: Q117 (đợt 2) · Gói: WP-19 (nối Q114 #377, đợt 1 #383) · Không đổi hiển thị.

## Mục tiêu
Tiếp tục hạ trần bộ dò `app/test/core/container_size_ratchet_test.dart` (đợt 1: 251 → 220).

## Thay đổi
- **Trần tổng 220 → 184** (−36): `features/auth/welcome_page.dart`, `features/auth/choose_page.dart`, `features/auth/intro_page.dart`, `features/auth/delete/delete_confirm_page.dart` mỗi tệp 9 → 0. Còn 46 tệp.
- Mỗi số cứng thay bằng token **cùng giá trị**. Ba giá trị chưa có nên thêm ở **cả** `app/lib/core/theme/tokens.dart` và `design/prototype/assets/css/tokens.css` (không đổi theo sáng/tối): `d100` (100, vòng minh họa ở màn xóa tài khoản), `d206` (206, chiều cao khung minh họa giới thiệu), `d300` (300, bề rộng khung minh họa chào mừng).
- Không thêm ngoại lệ mới.
- Chưa động tới `calendar_page.dart` (8) vì Q120 sắp sửa ô ngày ở tệp đó; `logout_sheet.dart` (8) để đợt sau.

## Ảnh chụp
Không đổi hiển thị nên không có ảnh mới. Bằng chứng:
- Với **mọi dòng đã sửa**, thay mỗi `AppTokens.x` bằng giá trị của nó trong `tokens.dart` cho lại đúng dòng cũ (kiểm bằng script, 0 lệch).
- Toàn bộ `flutter test` xanh, gồm golden của các màn chọn (`choose_*`), giới thiệu (`intro_*`), chào mừng và xóa tài khoản: không golden nào đổi.

## Kiểm thử
- `app/test/core/container_size_ratchet_test.dart` (trần mới 184, đỏ trước khi sửa mã); `flutter test` toàn bộ.

## Ghi chú / việc còn lại
Các tệp nhiều nhất còn lại theo bảng trần trong test (đa số 4 đến 8 tham số mỗi tệp).
