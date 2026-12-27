# Đối chiếu lời trên luồng xóa tài khoản / đăng xuất với mã (Q339)

Quy ước: ĐÚNG = khớp mã; SAI = đã sửa trong PR này. Hành vi xóa/giữ KHÔNG đổi (chủ dự án quyết). Chuỗi mới ghi "chờ duyệt".

Sự thật trong mã: xóa tài khoản chạy `AccountDeleter.run` (`app/lib/data/sync/account_deletion.dart:84-91`, ghi chú dòng 70 "Dữ liệu trên máy KHÔNG bị đụng"); chỉ Apple bị thu hồi (`firebase_auth_repository.dart:263-278`, `_hasApple`); `signOut` chỉ xóa phiên (`guards.dart:95-102`); `pubspec.yaml` không có firebase_messaging; không có mã ngắt Lịch Google khi xóa. Bản không có máy chủ (`accountDeleterProvider == null`) chỉ `go('/delete/done')` rồi `signOut` (`delete_confirm_page.dart:107-111`).

| Câu | Ở đâu | Kết luận | Bằng chứng |
|---|---|---|---|
| `authDelInfo1` hồ sơ, ảnh, email bị xóa | Màn thông tin | ĐÚNG | `AccountDeletionService.run` xóa `users/{uid}`, `p_{uid}`; `deleteAccount` |
| `authDelInfo2` rời mọi không gian; chủ phải chuyển/xóa | Màn thông tin | ĐÚNG | `functions/src/leaveAllWorkspaces.ts` |
| `authDelInfo3` nội dung ở lại, tên "Thành viên cũ" | Màn thông tin | ĐÚNG | cùng hàm (chỉ gỡ thành viên); `note_text_l10n.dart:44` |
| `authDelInfo4` Google/Apple bị thu hồi; Lịch Google ngắt | Màn thông tin | SAI (sửa) | chỉ Apple thu hồi; không có mã ngắt Lịch Google |
| `authDelInfo5` "dữ liệu trên máy bị xóa", "ngừng nhận thông báo đẩy" | Màn thông tin | SAI (sửa) | mâu thuẫn `authDelDoneCloud3` và mã giữ dữ liệu; không có FCM |
| `authDelDoneCloud1-3` | Màn xong (tài khoản thật) | ĐÚNG | `AccountDeleter.run` |
| `authDelDone1` "đã bị xóa khỏi thiết bị này" | Màn xong (bản không máy chủ) | SAI (sửa) | chỉ `signOut` |
| `authDelDone2` thu hồi Google | Màn xong (bản không máy chủ) | SAI (sửa) | không thu hồi gì |
| `authDelDone3`, `authDelDone4` | Màn xong (bản không máy chủ) | Bỏ (review) | trái với `authDelDone1` ở cùng màn: bản thử chưa xóa gì |
| `logoutDone/Clean/Dirty/Local/Off/Ack/KeepOut` | Đăng xuất | ĐÚNG | `signOut` không xóa DB |
| Prototype `auth-logout.html` "Dữ liệu trên máy sẽ được xóa" | design | SAI (sửa) | như trên |
| Prototype `auth-delete-info.html` (mục 4, 5), `auth-delete-done.html` dòng 1 | design | SAI (sửa) | như trên |

## Câu hỏi mở cho chủ dự án
1. Xóa tài khoản có nên xóa luôn dữ liệu trên máy? Hiện giữ; PR chỉ làm lời khớp mã.
2. (Đã xử lý khi review) `authDelDone3/4` đã bỏ khỏi bản thử. Tiêu đề "Tài khoản đã được xóa" của bản thử vẫn dùng chung với bản thật.
3. Có muốn thu hồi Google và ngắt Lịch Google khi xóa không (hiện không làm)?
4. `docs/MIGRATION-DESIGN.md` câu hỏi 6 (đăng xuất có xóa dữ liệu máy không): mã giữ, lời đăng xuất đã đúng; prototype đã sửa theo.

## Sửa thêm khi review
- Bỏ ghi chú nội bộ "(Nội dung chờ duyệt.)" khỏi chữ người dùng đọc (vi, en, ja, prototype).
- `authDelInfo4Title`: không còn nói "bị thu hồi" chung cho mọi cách đăng nhập, vì chỉ Apple có thu hồi.
- Prototype đăng xuất: các câu nói thay đổi chưa gửi "sẽ mất" đã đổi theo app (được giữ trên máy).
