# Gỡ tệp đính kèm thì xóa luôn tệp trong kho

> Nhánh: `fix/removed-attachment-file` · Ngày: 2026-12-27 · PR: Q341

## Mục tiêu
#740 dọn tệp mồ côi một lần; gỡ từng tệp trước đây chỉ xóa bản ghi nên mỗi lần gỡ lại sinh một tệp mồ côi mới. Sửa tận gốc, không thêm tính năng đính kèm.

## Cách hoạt động
- `AttachmentCleanup.dropOne` (mới, dùng lại logic `dropForNote`): trong giao dịch gỡ hàng + xếp outbox; trả đường dẫn cần xóa sau commit, **trừ** khi bản ghi khác còn dùng.
- `DriftAttachmentsRepository.remove`: xóa tệp SAU khi giao dịch xong (giao dịch lỗi → tệp còn); xóa tệp lỗi bị nuốt, việc gỡ vẫn thành công.
- `DriftAttachmentsRepository.add`: ghi bản ghi lỗi hoặc tệp không hợp lệ → dọn bản chép vừa tạo (trừ khi bản ghi khác dùng).
- `AttachmentsNotifier.add` dọn bản chép khi không đủ quyền/lỗi bất kỳ; `discard(path)` cho tệp bị bỏ qua.
- Chọn nhiều ảnh (`NoteImagesPage`): một ảnh hỏng không làm mất ảnh khác; không phải ảnh thì dọn bản chép; hết quyền thì dọn các ảnh còn lại.
- `localFileRemoverProvider` → `deleteLocalFiles` (chỉ xóa tệp, nuốt lỗi).

## Kiểm thử
- `app/test/attachments/removed_attachment_file_test.dart` (tệp thật trong thư mục tạm): gỡ → tệp mất; giao dịch lỗi → còn; dùng chung → giữ rồi xóa khi gỡ nốt; xóa tệp lỗi; thêm lỗi/không hợp lệ → dọn; chọn nhiều ảnh.
- `local_file_picker_test.dart`: vòng chờ I/O tăng 8 → 16 vì dọn tệp là I/O thật.

## Ghi chú
- Không có thay đổi giao diện nên không có ảnh. Không thêm tính năng đính kèm mới (chờ mục 12 của `docs/ATTACHMENTS-DESIGN.md`).

## Sửa khi review
- Tệp mà cơ sở dữ liệu của tài khoản khác trên máy còn trỏ tới thì giữ. Đưa dữ liệu trên máy vào tài khoản sao bản ghi cùng đường dẫn, nên trước đó gỡ ở tài khoản làm mất tệp của bản gốc. Mọi nơi xóa tệp đính kèm (gỡ, xóa hẳn ghi chú, dọn thùng rác, rời không gian) đi qua `localFileRemoverProvider`.
- Không đọc được một cơ sở dữ liệu thì không xóa.
- Rời trang lúc đang chọn tệp: bản chép trong kho được dọn.
