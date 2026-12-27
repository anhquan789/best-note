# Nhập lại bản sao lưu không mất dữ liệu (Q353)

## Mục tiêu
Xuất dạng có JSON rồi nhập lại thì giữ được ghim, ngày sửa của ghi chú, mô tả, biểu tượng và màu của mẫu, thư mục và thẻ không có ghi chú nào.

## Cách hoạt động
- Ghim tối đa 5 như khi ghim tay. Ngày sửa không được muộn hơn giờ nhập; ngày trước 1970 thì lấy giờ nhập.
- Đồng bộ tắt (mặc định): ghim và ngày sửa giữ trọn vẹn.
- Đồng bộ bật: ghim và ngày sửa cũ chỉ ở máy nhập. Máy này vẫn giữ sau khi đồng bộ và kéo lại đầy đủ; máy khác không nhận ghim và thấy ngày nhập.

## Ảnh chụp
Không có màn mới; chỉ thêm một câu ở cuối màn "Xuất dữ liệu".

## Kiểm thử
- `app/test/data/import/import_keeps_test.dart`
- `app/test/data/sync/imported_old_date_test.dart`: tiếng vọng và kéo lại đầy đủ, kéo tăng dần, tự gộp xung đột, hạn thùng rác.

## Chưa làm
Đưa ngày sửa cũ sang máy khác: cần thêm một trường trong tài liệu ghi chú và sửa Rules; chủ dự án phải deploy Rules trước khi app gửi trường đó.
