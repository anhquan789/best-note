# Ảnh/tệp đính kèm vẫn tìm thấy sau khi iOS đổi thư mục app

> Nhánh: `fix/attachment-path-after-update` · Ngày: 2026-12-27 · PR: Q346 (xếp chồng trên #745, merge sau #745)

## Vấn đề
`note_attachments.local_path` lưu đường dẫn **tuyệt đối**. iOS đổi thư mục chứa app sau khi cập nhật hoặc khôi phục máy, nên ảnh biến mất dù tệp vẫn nằm trong kho.

## Cách sửa
- `resolveAttachmentPath(localPath, storeDir)` (`app/lib/data/storage/attachment_files.dart`, một hàm dùng chung): đường dẫn còn đúng thì dùng, không thì tìm theo **tên tệp** (có mã duy nhất) trong kho hiện tại; không thấy thì trả nguyên.
- `AttachmentImage` (lưới và trình xem) dùng `attachmentFilePathProvider` thay vì mở thẳng đường dẫn.
- Gỡ/dọn tệp (`deleteUnreferencedFiles`) cũng đổi đường dẫn cũ sang tệp thật trong kho trước khi xóa; vẫn bỏ qua tệp mà cơ sở dữ liệu nào trên máy còn dùng (so theo tên).
- Dữ liệu cũ không cần người dùng làm gì, không đổi schema, không thêm tính năng đính kèm.

## Kiểm thử
- `app/test/attachments/attachment_path_after_update_test.dart` (tệp thật): hàm tìm theo tên; ảnh vẫn hiện với đường dẫn cũ; gỡ xóa đúng tệp; tệp đang dùng ở DB khác không bị xóa nhầm.

## Ghi chú
- Không đổi giao diện nên không có ảnh chụp.
