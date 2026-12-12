# Giảm số cứng khoảng cách/bo góc ở `core/widgets` (đợt 2)

> Nhánh: `chore/core-widgets-spacing-burndown-2` · Ngày: 2026-12-12 · PR: Q110 (đợt 2) · Gói: WP-19 (nối Q107 #359, đợt 1 #364) · Không đổi hình dạng nhìn thấy.

## Mục tiêu
Tiếp tục hạ trần bánh cóc `app/test/core/core_no_magic_spacing_ratchet_test.dart`: dọn tiếp hai tệp nhiều vi phạm nhất còn lại.

## Thay đổi
- **Trần tổng 118 → 49** (−69): `core/widgets/share_note_sheet.dart` 51 → 0, `core/widgets/assign_task_sheet.dart` 18 → 0. Còn lại 8 tệp: `app_widgets.dart` 13, `sheet_parts.dart` 12, `skeleton.dart` 7, `app_lock_gate.dart` 5, `state_block.dart` 5, `app_shell.dart` 4, `load_phase.dart` 2, `app_error_block.dart` 1.
- Mỗi số cứng thay bằng token **cùng giá trị** có sẵn (`s1…s10`, `rGrab…rPill`, `d*`); không cần thêm token mới.
- Không thêm ngoại lệ mới; test kiểm tổng trần cố định ở 49.

## Ảnh chụp
Bảng chia sẻ ghi chú được dựng bằng widget test ở 402×874 trên **bản staging trước khi sửa** và **sau khi sửa** cho 10 trường hợp (chủ sở hữu, bật công khai, chỉ xem, ngoại tuyến, chữ 200%, đang tải, lỗi, không có quyền, thùng rác, bình thường): ảnh trước và sau **trùng nhau từng byte** (`cmp`). Bảng giao việc đã có golden sáng/tối (`test/calendar/goldens/assign_task_*.png`) và các golden đó **không đổi**.

| Trường hợp | Ảnh (sau khi sửa) |
|---|---|
| Chủ sở hữu | ![](screenshots/share-owner.png) |
| Bật công khai | ![](screenshots/share-public.png) |
| Chữ 200% | ![](screenshots/share-x2.png) |

## Kiểm thử
- `app/test/core/core_no_magic_spacing_ratchet_test.dart` (trần mới, đỏ trước khi sửa mã); toàn bộ `flutter test` xanh (10.488 test, gồm golden).

## Ghi chú / việc còn lại
Đợt sau: `app_widgets.dart` (13), `sheet_parts.dart` (12), rồi các tệp còn lại; sau đó bỏ bánh cóc và mở rộng bộ quét gốc ra toàn `lib/`. Theo gợi ý của reviewer ở #364: thanh kéo `Container(width: 40, height: 4)` ở `role_sheet.dart` không bị bánh cóc đếm nhưng cũng là kích thước cứng; sẽ xem xét thêm token thanh kéo khi dọn `sheet_parts.dart`.
