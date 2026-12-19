# Giảm số cứng khoảng cách/bo góc ở `core/widgets` (đợt 1)

> Nhánh: `chore/core-widgets-spacing-burndown` · Ngày: 2026-12-12 · PR: Q110 · Gói: WP-19 (nối Q107 #359) · Không đổi hình dạng nhìn thấy.

## Mục tiêu
Bánh cóc `app/test/core/core_no_magic_spacing_ratchet_test.dart` ghi 208 chỗ `SizedBox`/`EdgeInsets`/`Radius.circular` số cứng ngoài `lib/features`, trái CLAUDE.md. Đợt này dọn ba tệp nhiều vi phạm nhất rồi hạ trần.

## Thay đổi
- **Trần tổng 208 → 118** (−90): `core/widgets/member_widgets.dart` 40 → 0, `core/widgets/logout_sheet.dart` 29 → 0, `core/widgets/role_sheet.dart` 21 → 0. Còn lại 10 tệp (`share_note_sheet.dart` 51, `assign_task_sheet.dart` 18, `app_widgets.dart` 13, `sheet_parts.dart` 12, `skeleton.dart` 7, `app_lock_gate.dart` 5, `state_block.dart` 5, `app_shell.dart` 4, `load_phase.dart` 2, `app_error_block.dart` 1).
- Mỗi số cứng được thay bằng token **cùng giá trị** nên giao diện không đổi: 4/6/8/10/12/16/20/24/32 → `s1`/`s1h`/`s2`/`s2h`/`s3`/`s4`/`s5`/`s6`/`s8`; bo góc 2/8/12/16/999 → `rGrab`/`rSm`/`rMd`/`rLg`/`rPill`; các cỡ lẻ (7, 14, 18, 22, 26…) → `d7`, `d14`… có sẵn; `AppTokens.rLg - 1` (bo trong của khung viền 1) → `AppTokens.rLg - AppTokens.dPx`.
- Thêm hai token còn thiếu, ở **cả** `app/lib/core/theme/tokens.dart` và `design/prototype/assets/css/tokens.css` (không đổi theo sáng/tối nên chỉ khai một chỗ): `d34` (34, ô tròn thanh tiến độ ở `logout_sheet.dart`) và `d42` (42, độ cao đường nối giữa các bước).
- Không thêm ngoại lệ mới; tổng trần giảm và test kiểm tổng cố định ở 118.

## Ảnh chụp
Ba widget bị đổi (danh sách thành viên gồm `SectionHeader`/`RoleBar`/`MemberRow`/`MembersSkeleton`, bảng đổi vai trò, bảng đăng xuất) được dựng bằng widget test ở 402×874, sáng và tối, trên **bản staging trước khi sửa** và **bản sau khi sửa**: cả 6 ảnh **trùng nhau từng byte** (so bằng `cmp`), nên ảnh "trước" y hệt ảnh "sau" dưới đây.

| Màn | Sáng | Tối |
|---|---|---|
| Thành viên | ![](screenshots/members-sau-light.png) | ![](screenshots/members-sau-dark.png) |
| Đổi vai trò | ![](screenshots/role-sau-light.png) | ![](screenshots/role-sau-dark.png) |
| Đăng xuất | ![](screenshots/logout-sau-light.png) | ![](screenshots/logout-sau-dark.png) |

## Kiểm thử
- `app/test/core/core_no_magic_spacing_ratchet_test.dart` (trần mới, đỏ trước khi sửa mã).
- `flutter test` toàn bộ, `flutter test test/golden` không đổi.

## Ghi chú / việc còn lại
Đợt sau: `share_note_sheet.dart` (51), rồi `assign_task_sheet.dart` (18) và `app_widgets.dart` (13).
