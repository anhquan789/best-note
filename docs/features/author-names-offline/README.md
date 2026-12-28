# Tên người viết ở không gian chung khi không có mạng (Q385)

> Nhánh `fix/author-names-offline` (cắt từ #793) · 2026-12-28 · Chữ mới: không có (dùng lại "Chưa đặt tên", "Thành viên cũ"). Chưa kèm ảnh chụp màn: chỉ đổi cách lấy tên ở dòng tác giả của bình luận, lịch sử phiên bản, thùng rác.

## Lỗi
Ở không gian chung, mở app lúc không có mạng thì danh sách thành viên không đọc được, nên bình luận, lịch sử phiên bản và thùng rác đoán mọi người khác là "Thành viên cũ"; danh sách ghi chú (#793) thì để trống. Tên chỉ có khi máy chủ trả lời.

## Sửa
- **Nhớ tên trên máy** (`PeersCache`, SharedPreferences): mỗi tài khoản, mỗi không gian một danh sách; chỉ mã, tên, chữ cái đầu, màu, vai. **Không lưu email.** Cập nhật mỗi khi biết danh sách mới. Xóa khi rời không gian, khi bị gỡ hoặc không gian bị xóa (`lostWorkspaceIds`).
- **Một nguồn cho mọi màn** (`workspacePeersProvider` + `authorDirectoryProvider`): danh sách ghi chú, bình luận, lịch sử, thùng rác. Có danh sách sống từ màn Thành viên thì dùng và nhớ lại, không đọc máy chủ thêm; không có mạng thì dùng danh sách đã nhớ.
- **Không đoán đã rời**: danh sách nhớ lại có thể cũ, nên người vắng mặt chỉ bị coi là đã rời khi máy chủ vừa trả lời trong phiên này; chưa chắc thì để trống. Thành viên chưa đặt tên hiện "Chưa đặt tên" (như màn Thành viên) thay vì trống.
- Không đọc máy chủ thêm ở mỗi lần ghi (giữ cách của #793).
- Xóa tài khoản thì quên luôn mọi danh sách đã nhớ của tài khoản đó. Chưa biết ai đã xử lý một luồng bình luận thì chỉ hiện "Đã xử lý".

## Bài kiểm
`app/test/data/providers/peers_remembered_test.dart` (đỏ trước): mở không mạng vẫn có tên; mỗi không gian và tài khoản riêng; không có `@` trong dữ liệu nhớ; xóa khi bị gỡ; nguồn chung và cờ "chắc chắn".

## Chưa kiểm
- Xóa khi tự rời (`leaveCurrent`) được viết nhưng chưa có bài đơn vị riêng; bài hành trình không gian chung (#794) kiểm bước rời ở mức màn.
