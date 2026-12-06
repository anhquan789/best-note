# Chế độ thư viện và Thư mục thông minh

> Nhánh: `feat/notes-views` · Ngày: 2026-12-05 · PR: xem PR của nhánh này

Mã màn hình: `SCR-NOTE-GALLERY` (Chế độ thư viện), `SCR-NOTE-SMART` (Thư mục thông minh, tạo, kết quả).

## Mục tiêu
Xem ghi chú dạng lưới thẻ, nhóm theo thời gian sửa, và gom ghi chú theo điều kiện (thư mục thông minh) mà không chuyển ghi chú đi đâu.

## Cách hoạt động
- Lối vào: nút lưới ở đầu danh sách Ghi chú mở `/notes/gallery`; menu "Thêm" → "Thư mục thông minh" mở `/notes/smart`; bấm một thư mục mở `/notes/smart/:id`.
- Thư viện: lưới 2 cột, nhóm Hôm nay / 7 ngày qua / Cũ hơn; sắp theo Ngày sửa hoặc Tên (nhớ lựa chọn trên máy); ghi chú ghim có biểu tượng ghim.
- Thư mục thông minh: điều kiện Thẻ, Đã ghim, Có checklist, Sửa trong 7 hoặc 30 ngày, khoảng ngày; chọn khớp tất cả hoặc một trong; mặc định có "Việc cần làm" và "Mới sửa tuần này"; tối đa 20 thư mục, tên tối đa 40 ký tự; chỉ người có quyền sửa mới tạo/xóa.
- Ghi chú bị khóa và ẩn nội dung: thẻ chỉ hiện "Ghi chú đã khóa", không bị tính vào điều kiện lấy từ nội dung (checklist).
- Trạng thái: mặc định, đang tải, rỗng, lỗi (có Thử lại), thư mục không còn tồn tại, chỉ xem.
- Dữ liệu: `NoteItem` có thêm `updatedAtUtc`, `hasChecklist` (lấy từ bảng ghi chú, không thêm bảng); thư mục thông minh lưu cục bộ (shared_preferences), không đi qua outbox.

## Ảnh chụp
![Thư viện (sáng)](screenshots/gallery-light.png)
![Thư viện (tối)](screenshots/gallery-dark.png)
![Thư mục thông minh (sáng)](screenshots/smart-light.png)
![Thư mục thông minh (tối)](screenshots/smart-dark.png)

## Kiểm thử
- `app/test/notes_logic/note_views_test.dart`, `app/test/notes/note_views_providers_test.dart`, `app/test/notes/note_views_pages_test.dart`, `app/test/notes/note_views_entry_test.dart`.
- Ca biên đã phủ: điều kiện theo ngày theo múi giờ người xem, thư mục không điều kiện, ghi chú khóa, giới hạn và tên, quyền chỉ xem, JSON hỏng, chữ 200% và giao diện tối không tràn.

## Ghi chú / việc còn lại
- Chưa có "Ngày tạo" (dữ liệu chưa có mốc tạo), ảnh bìa thẻ và điều kiện "có đính kèm" (chưa có tệp đính kèm).
- Thư mục thông minh mới lưu theo máy; đồng bộ theo không gian làm việc là việc sau.
