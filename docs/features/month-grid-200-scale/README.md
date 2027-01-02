# Lưới tháng ở cỡ chữ 200%

> Nhánh: `fix/month-grid-200-scale` · Ngày: 2026-12-19 · Q144 (lỗi do Q137 tìm ra)

## Vấn đề
Ở cỡ chữ 200%, tờ ngày bên dưới (cao tối đa 34% màn) ép lưới tháng còn ~17dp mỗi hàng ở hàng cuối, nên ô ngày nhỏ hơn 44dp và bị cắt (ảnh "trước").

## Cách sửa (`calendar_page.dart`)
- Khi hệ số chữ > 1,3: lưới đủ 6 hàng (mỗi hàng ≥ vùng chạm tối thiểu + khoảng hở) và tờ ngày **cùng cuộn một khối**; tờ ngày không còn tự giới hạn chiều cao.
- Nút "+" nổi bị ẩn ở chế độ này vì sẽ đè lên ô ngày; việc thêm sự kiện vẫn có ở hàng tiêu đề và nút "Thêm" của tờ ngày.
- Ở cỡ chữ ≤ 130% bố cục **không đổi** (cùng mã, golden và các test lịch tháng cũ không đổi).
- Chỉ dùng token (`AppTokens.touch`, `touchMin`) và hằng cục bộ đã có (`_cellGap`); không thêm màu/kích thước cứng.

## Ảnh
`screenshots/month-200-before-*.png` (trước) và `month-200-after-*.png` (sau), 200%, sáng/tối, tiếng Việt.

## Kiểm thử
- Bỏ `skip` (`knownMonth200`) trong `test/a11y/reading_order_new_screens_test.dart`: 12 ca Lịch tháng (vi/en/ja × sáng/tối × 100%/200%) xanh. Commit `test:` đỏ đi trước commit sửa.
- Chưa kiểm trên máy thật; chưa có kiểm riêng cho cỡ chữ 130–200% ngoài hai mốc 100%/200%.
