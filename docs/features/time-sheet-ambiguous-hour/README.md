# Bảng chọn giờ báo giờ mơ hồ khi đồng hồ lùi

> Nhánh: `feat/time-sheet-ambiguous-hour` · Ngày: 2026-12-13 · PR: Q116 · Gói: WP-08 · Màn: `SCR-CAL-TIME` (nối Q109 #363, đề xuất của dev ở #375)

## Mục tiêu
Ngày đồng hồ lùi giờ mùa đông (ví dụ New York 1/11/2026, 02:00 lùi về 01:00) thì 01:00 đến 01:59 xảy ra **hai lần**. Bảng chọn giờ nay nói rõ lần nào được lưu, giống cách đã báo giờ nhảy của Q109.

## Cách hoạt động
- `time_sheet.dart` dùng `resolveWall` cho giờ bắt đầu và kết thúc đang chọn; khi kết quả là `WallKind.ambiguous` thì hiện dòng cảnh báo: "Giờ 01:30 xảy ra hai lần vào ngày này (đồng hồ lùi), sẽ lưu theo lần đầu (UTC−4)." Phần trong ngoặc là độ lệch của **lần đầu** (giờ mùa hè), lấy từ `utcOffsetLabel` trên thời điểm `resolveWall` trả về. Dòng này là `liveRegion` (cùng kiểu thông báo giờ nhảy).
- **Không đổi giờ được trả về và không đổi cách lưu**: nút Xong vẫn trả đúng khoảng giờ người dùng chọn; chỉ thêm thông báo. Giờ nhảy (mùa xuân) vẫn chỉ hiện thông báo giờ nhảy của Q109, không hiện thông báo này.
- Không hiện ở ngày thường, ở ngày lùi giờ nhưng chọn giờ ngoài khoảng 01:00 đến 01:59 (ví dụ 02:00), hay ở múi giờ không có giờ mùa hè.
- Chuỗi ARB mới (vi/en/ja): `timeSheetAmbiguous`. Mục `resolveWall` đã xóa khỏi `tool/dead_code_allow.txt` (nay có nơi dùng ở mã sản phẩm).
- Chỉ xem (`canEdit: false`) vẫn như cũ: không đổi được giờ nên không có thông báo mới.

## Ảnh chụp
Dựng bằng widget test ở 402×874 (chưa dùng simulator iPhone 17 Pro), chọn 01:30 ngày 1/11/2026 ở New York.

| Ngôn ngữ | Sáng | Tối |
|---|---|---|
| Tiếng Việt | ![](screenshots/gio-mo-ho-vi-light.png) | ![](screenshots/gio-mo-ho-vi-dark.png) |
| English | ![](screenshots/gio-mo-ho-en-light.png) | ![](screenshots/gio-mo-ho-en-dark.png) |

## Kiểm thử
- `app/test/calendar/time_sheet_test.dart`, nhóm "giờ mơ hồ khi đồng hồ lùi" (11 ca): chọn 01:30 ngày lùi giờ có thông báo (kèm `UTC−4`, `liveRegion`) và giờ trả về không đổi `DayRange(90, 150)`; ngày thường và múi giờ không giờ mùa hè không có thông báo; 01:45 mơ hồ còn 02:00 thì không, cả với giờ kết thúc; ngày nhảy giờ vẫn chỉ báo giờ nhảy; sáng/tối và chữ 200% không tràn; đủ vi/en/ja.
- `dead_code_scan --check --require-wp` xanh sau khi xóa mục `resolveWall`.

## Ghi chú / việc còn lại
Chỉ bảng chọn giờ báo giờ mơ hồ; dòng Bắt đầu/Kết thúc của form sửa sự kiện vẫn hiện đúng giờ đã chọn. Nếu muốn cho người dùng chọn "lần thứ hai" thì cần đổi cách lưu (ngoài phạm vi).
