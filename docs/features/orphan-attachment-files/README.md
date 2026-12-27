# Dọn tệp đính kèm mồ côi trên máy

> Nhánh: `fix/orphan-attachment-files` · Ngày: 2026-12-27 · PR: Q232

## Mục tiêu
Ghi chú bị xóa hẳn trước #597 có thể để lại tệp trong kho `attachments/` mà không bản ghi nào trỏ tới (tốn chỗ). Dọn một lần khi mở app.

## Cách hoạt động
- `OrphanAttachmentSweeper` (`app/lib/data/storage/orphan_attachment_sweeper.dart`), hẹn bởi `scheduleOrphanSweep` ~45 giây sau khi mở app (không làm chậm khung đầu; chỉ khi dùng dữ liệu thật trên đĩa).
- Xóa tệp trực tiếp trong kho khi **tất cả** đúng: không bản ghi nào trong MỌI tệp `best_note*.sqlite` trên máy (mọi tài khoản; không gian là khung nhìn trên cùng tệp) trỏ tới; tệp cũ ≥ 24 giờ.
- Đọc cơ sở dữ liệu bằng kết nối CHỈ ĐỌC của SQLite, không qua drift (drift ghi lại `user_version` lúc mở).
- Tệp vừa chọn được đặt giờ sửa là lúc chọn, vì iOS chép cả giờ cũ của ảnh gốc.
- So theo **tên tệp** (có mã duy nhất), không theo đường dẫn tuyệt đối, vì thư mục app có thể đổi chỗ sau cập nhật (iOS).
- Tệp đang chờ tải lên hoặc lỗi vẫn có bản ghi nên được giữ; tệp vừa chọn (<24 giờ) giữ.
- An toàn: lỗi đọc bất kỳ DB nào, hoặc có DB hỏng đang được giữ lại (`*.damaged-*`) → **không xóa gì** và lần mở sau thử lại. Thư mục con và tệp ngoài kho không đụng tới.
- Xong thì ghi cờ `pref.attachments.orphanSweepDone`, không chạy lại.

## Kiểm thử
- `app/test/storage/orphan_attachment_sweeper_test.dart`: nhiều tài khoản/không gian, đường dẫn kho cũ, 23/25 giờ, chờ tải/lỗi, DB lỗi, DB hỏng giữ lại, thư mục con, lịch chạy (không chạy ngay, một lần, thử lại).

## Ghi chú
- Không có giao diện nên không có ảnh chụp.
