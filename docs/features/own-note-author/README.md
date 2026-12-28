# Ghi chú của chính mình không còn hiện "Thành viên cũ"

> Nhánh `fix/own-note-author` · 2026-12-28 · Tìm ra khi viết bài kiểm Q379 (`docs/qa/TRIAL-TO-ACCOUNT.md`). Chữ mới: không có (dùng lại chữ "Bạn" / "You" / "あなた" đã có ở bình luận). Chưa kèm ảnh chụp màn: chỉ đổi dòng tác giả ở mỗi hàng của danh sách ghi chú.

## Lỗi
Ở danh sách ghi chú, dòng tác giả của ghi chú do **chính người dùng** viết hiện ảnh "?" và chữ **"Thành viên cũ"**, kể cả ở bản dùng thử một người. Nguyên nhân: tác giả được tra trong bảng thành viên, mà chính mình chỉ được thêm vào bảng đó khi mở màn Thành viên/Hồ sơ; chưa mở thì không có dòng nào, và hàng bị coi là tác giả đã rời không gian.

## Sửa
- `DriftNotesRepository` nhận `meId` (người đang dùng app). Ghi chú của mình mà bảng thành viên chưa có mình, hoặc có nhưng chưa đặt tên, là `NoteUser.me()`.
- Giao diện hiện "Bạn" theo ngôn ngữ (`commentsMe`) với chữ cái đầu của chữ đó trong ảnh đại diện. Đã đặt tên ở Hồ sơ thì hiện tên như cũ. Tác giả khác không có trong bảng vẫn là "Thành viên cũ".

## Bài kiểm
`app/test/notes/own_note_author_test.dart` (đỏ trước): ghi chú của mình chưa có dòng thành viên; có dòng nhưng tên trống; đã đặt tên; chữ và chữ cái đầu vi/en/ja, không còn "Thành viên cũ" hay "?".
