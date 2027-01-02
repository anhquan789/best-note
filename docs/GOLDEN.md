# Golden test (ảnh chuẩn)

Nguồn sự thật là ảnh sinh trên **CI** (ubuntu, Flutter 3.47.9, giống job `app`). Ảnh sinh trên macOS lệch hàng chục phần trăm điểm ảnh (phông chữ khử răng cưa khác nhau), nên không dùng để so.

## Quy tắc so sánh (`app/test/support/golden_comparator.dart`)
- Golden mới hoặc đã sinh lại trên CI: lệch tối đa **0,5%** điểm ảnh (`goldenTolerance`).
- Golden cũ chưa sinh lại: nằm trong `app/test/support/golden_legacy.json`, mỗi ảnh một ngưỡng riêng (%) đo thật trên CI + biên nhỏ. Lệch quá ngưỡng riêng thì test đỏ.
- **Bánh cóc**: danh sách chỉ co lại. CI (job `golden-legacy`, `tool/golden_legacy_guard.py`) cấm thêm ảnh mới vào danh sách và cấm nới ngưỡng. Ảnh trong danh sách mà đã khớp ngặt thì test báo "xóa khỏi golden_legacy.json".
- Ghi chú: chạy cục bộ trên macOS, golden cũ sẽ đỏ; lấy kết quả CI làm chuẩn.

## Sinh lại golden một màn hình
1. GitHub → Actions → `golden-regen` → Run workflow, nhập đúng tệp test cần sinh lại (không có tùy chọn sinh toàn bộ).
2. Tải artifact `golden-regen`; **mở xem từng ảnh**: phân biệt khử răng cưa với giao diện đã đổi thật. Không cập nhật hàng loạt khi chưa xem.
3. Chép ảnh đã duyệt vào đúng đường dẫn trong PR, xóa khóa tương ứng khỏi `golden_legacy.json`.
4. Ảnh thuộc `docs/features/<tên>/screenshots/` lấy từ chính ảnh CI đó.

## Khi test golden mới đỏ
Không nới ngưỡng. Xem ảnh `failures/*_maskedDiff.png` (artifact/log CI), sửa giao diện hoặc sinh lại ảnh theo quy trình trên.
