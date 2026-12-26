# Q74: khối "Dung lượng ước tính" ở màn Xuất dữ liệu

> Nhánh: `feat/export-estimated-size` · Ngày: 2026-12-11 · Gói: WP-15 · Màn: `SCR-SET-EXPORT` (prototype `design/prototype/screens/09-settings-plans/set-export.html`, khối "Dung lượng ước tính", hàm `drawEst`)

## Thay đổi
- `ExportPage` có khối **Dung lượng ước tính** đặt giữa phần Định dạng và ghi chú khóa, đúng vị trí trong prototype: hiện "~ X,X MB" (hoặc KB/B) theo lựa chọn Ghi chú/Sự kiện và định dạng; **"Chưa chọn gì"** khi không chọn mục nào (nút Tạo tệp xuất vốn đã bị vô hiệu ở trường hợp này, kèm dòng nhắc có sẵn).
- Số lấy từ `estimateArchiveBytes(buildArchive(...))` qua provider mới `workspaceExportSizeProvider` (đọc DB trên máy như khi xuất thật, ghi chú khóa ẩn xem trước bị che; chưa nén nên là cận trên) và `formatBytes(lang:)` của Q64 nên dấu thập phân theo ngôn ngữ (vi "1,9 MB", en/ja "1.9 MB"). Tính lại khi đổi lựa chọn hoặc định dạng; khi chưa xong hiện "…", lỗi hiện "—" (không chặn việc xuất).
- ARB `exportEstimateLabel`, `exportEstimateNone` (vi/en/ja); bố cục dùng token và `SmCard`.
- Gỡ `estimateArchiveBytes` khỏi `tool/dead_code_allow.txt` (hết là mã chỉ-test; `dead_code_scan --check --require-wp` xanh).

## Kiểm thử (`test/settings_prefs/export_estimate_test.dart`, viết trước)
Ước tính giả có công thức rõ: đổi lựa chọn thì số đổi (1,9 → 1,4 MB), đổi định dạng "Cả hai" thì gấp đôi, không chọn gì thì "Chưa chọn gì" và bấm nút không chạy xuất, đúng chữ và dấu thập phân ở vi/en/ja, không tràn ở chữ 200% (vi và ja, sáng/tối). Các test màn Xuất cũ chạy nguyên văn.

## Ảnh chụp
Màn Xuất dữ liệu trên iPhone 17 Pro với DB trống của bản thử (nên hiện "~ 304 B": phần cố định của gói rỗng):
| | Sáng | Tối |
|---|---|---|
| vi | ![vi sáng](screenshots/export-vi-light.png) | ![vi tối](screenshots/export-vi-dark.png) |
| ja | ![ja sáng](screenshots/export-ja-light.png) | ![ja tối](screenshots/export-ja-dark.png) |

## Giới hạn
Ước tính là kích thước các tệp trong gói trước khi nén zip (`zipStore` hiện lưu không nén nên gần bằng kích thước thật). Bình luận và tệp đính kèm chưa nằm trong bản xuất nên chưa có trong ước tính (prototype có thêm hai mục đó).
