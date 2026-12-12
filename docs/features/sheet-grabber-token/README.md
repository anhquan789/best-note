# Widget `SheetGrabber` bằng token và bộ dò `Container(width/height)` cứng

> Nhánh: `chore/sheet-grabber-token` · Ngày: 2026-12-13 · PR: Q114 · Gói: WP-19 (đề xuất của dev ở #371, nối Q110) · Không đổi kích thước và màu hiển thị.

## Mục tiêu
Bánh cóc Q107/Q110 chỉ bắt `SizedBox`/`EdgeInsets`/`Radius.circular` nên bỏ sót thanh kéo `Container(width: 40, height: 4, ...)` của bảng dưới. Gom thanh kéo vào một widget dùng token và mở rộng bộ dò sang `Container`.

## Thay đổi
- **`SheetGrabber`** (`app/lib/core/widgets/sheet_parts.dart`): `Container` rộng/cao theo token mới `AppTokens.grabberW = 40`, `grabberH = 4`, màu `surface3`, bo `rGrab`; tham số `topMargin` cho chỗ cần chừa phía trên (`calendar_page.dart`). Token thêm ở cả `tokens.dart` và `design/prototype/assets/css/tokens.css` (`--grabber-w`, `--grabber-h`; không đổi theo sáng/tối).
- **Thay 14 chỗ** viết tay ở 11 tệp (`sheet_parts`, `role_sheet`, `share_note_sheet`, `logout_sheet`, `repeat_sheet`, `calendar_page`, `quick_event_sheet`, `day_tasks` x2, `tags_page`, `templates_page` x2, `folders_page` x2) bằng `SheetGrabber`. Không còn `Container(width: 40, height: 4` ở `app/lib` (test cấm).
- **Bộ dò mới** `magicContainerSizes` trong `app/test/core/container_size_ratchet_test.dart`: bắt `width:`/`height:` số cứng của `Container(` (kể cả số thập phân và số riêng trong biểu thức; bỏ qua token, biến, số 0, hệ số nhân/chia, `AnimatedContainer`, `SizedBox`). Có test bộ dò trên mã mẫu đúng và sai.
- **Trần theo tệp**: còn **251 tham số cứng ở 53 tệp** (kể cả `lib/features`; lớn nhất `join_page` 11, `calendar_page` 10, `calendar_date_page` 10, `hour_grid` 10, `logout_sheet` 10). Tệp mới phải sạch; vượt trần hay ít hơn trần đều đỏ, nên trần chỉ giảm. Trước khi thay thanh kéo là 279 (14 thanh kéo x 2 tham số = 28).
- Ghi chú: mẫu prototype `.sheet .grab` là 40x5, bo 3; app đang dùng 40x4, bo 2. Giữ giá trị của app để không đổi hiển thị; nếu muốn khớp prototype thì chỉ cần đổi `grabberH`/`rGrab` một chỗ.

## Ảnh chụp
Dựng bằng widget test ở 402x874, sáng và tối, trên bản staging **trước** và **sau** khi sửa cho bảng đổi vai trò, bảng đăng xuất, bảng chọn giờ (dùng `SheetFrame`) và bảng chia sẻ: cả 7 ảnh **trùng nhau từng byte** (`cmp`).

| Màn | Sáng | Tối |
|---|---|---|
| Đổi vai trò | ![](screenshots/role-sau-light.png) | ![](screenshots/role-sau-dark.png) |
| Đăng xuất | ![](screenshots/logout-sau-light.png) | ![](screenshots/logout-sau-dark.png) |
| Chọn giờ | ![](screenshots/time-sau-light.png) | ![](screenshots/time-sau-dark.png) |

## Kiểm thử
- `app/test/core/container_size_ratchet_test.dart` (5 ca; đỏ trước khi sửa mã: còn thanh kéo viết tay và trần các tệp đổi). `flutter test` toàn bộ (10.501 test, gồm golden) xanh.
- Chèn thử `Container(width: 40, height: 4)` vào một tệp trong `lib` làm test đỏ (cả ca cấm thanh kéo lẫn ca trần).

## Ghi chú / việc còn lại
251 tham số `Container(width|height)` cứng còn lại (đa số là ô tròn, vạch màu, avatar) có thể dọn dần như Q110; nhiều chỗ hợp với `AppTokens.d*`/`s*` có sẵn nên làm được bằng cùng cách thay token.
