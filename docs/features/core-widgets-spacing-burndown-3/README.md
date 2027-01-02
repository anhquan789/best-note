# Giảm số cứng khoảng cách/bo góc ở `core/widgets` và `app_shell` (đợt 3, xong Q110)

> Nhánh: `chore/core-widgets-spacing-burndown-3` · Ngày: 2026-12-13 · PR: Q110 (đợt 3) · Gói: WP-19 (nối Q107 #359, đợt 1 #364, đợt 2 #367) · Không đổi hình dạng nhìn thấy.

## Mục tiêu
Dọn nốt các tệp còn lại của bánh cóc `app/test/core/core_no_magic_spacing_ratchet_test.dart` để mọi tệp ngoài `lib/features` sạch số cứng khoảng cách/bo góc.

## Thay đổi
- **Trần tổng 49 → 0** (−49): `app_widgets.dart` 13, `sheet_parts.dart` 12, `skeleton.dart` 7, `app_lock_gate.dart` 5, `state_block.dart` 5, `core/router/app_shell.dart` 4, `load_phase.dart` 2, `app_error_block.dart` 1 đều về 0. Cả 208 chỗ của Q107 đã xử lý qua ba đợt (208 → 118 → 49 → 0).
- Mỗi số cứng thay bằng token **cùng giá trị**; chỉ thiếu một giá trị nên thêm `d15` (15, khoảng đệm dọc của ô nhập ở `sheet_parts.dart`) ở cả `app/lib/core/theme/tokens.dart` và `design/prototype/assets/css/tokens.css`. `load_phase.dart` thêm import `tokens.dart`.
- Danh sách ngoại lệ `_existing` giờ **rỗng**: bánh cóc trở thành quy tắc cứng "tệp ngoài `lib/features` không được có số cứng" (tổng trần cố định 0). Có thể gộp vào bộ quét gốc ở lần dọn sau.

## Ảnh chụp
Không đổi giao diện nên không có ảnh mới. Bằng chứng không đổi giá trị:
- Với **mọi dòng đã sửa (37 dòng)**, thay mỗi `AppTokens.x` bằng số của nó trong `tokens.dart` cho lại đúng dòng cũ (đã kiểm bằng script; hai dòng báo lệch chỉ do script thay luôn token có sẵn từ trước ở cùng dòng).
- Toàn bộ `flutter test` (gồm `test/golden` và các golden của màn dùng các tệp này) xanh, golden không đổi.

## Kiểm thử
- `app/test/core/core_no_magic_spacing_ratchet_test.dart` (trần mới 0, đỏ trước khi sửa mã); `flutter test` toàn bộ.

## Ghi chú / việc còn lại
- Chưa được quét: kích thước cứng **ngoài** ba kiểu mà bộ dò bắt (`SizedBox`, `EdgeInsets*`, `Radius.circular`), ví dụ `Container(width: 40, height: 4)` của thanh kéo xuất hiện ở khoảng 15 chỗ (`role_sheet`, `share_note_sheet`, `sheet_parts`, nhiều sheet trong `features/`) và `Container(width: 40, height: 40)` của ô tròn. Đề xuất việc riêng: widget dùng chung `SheetGrabber` dùng token, rồi mở rộng bộ dò sang `Container`/`width:`/`height:`. Theo gợi ý của reviewer ở #364.
