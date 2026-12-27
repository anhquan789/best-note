# Thiết kế ngắn: yêu cầu xóa tài khoản qua web (chưa viết mã)

> Q366 · 2026-12-28 · Chỉ là bản thiết kế để chủ dự án quyết. **Chưa có mã** cho phần này; `web/public/delete-account.html` hiện chỉ hướng dẫn xóa trong app và nói rõ gửi yêu cầu qua web chưa mở.

## Vì sao cần
Người đã gỡ app hoặc mất thiết bị vẫn phải có cách xóa tài khoản không cần mở app. Google Play yêu cầu app cho tạo tài khoản phải cho xóa trong app **và** nêu một đường dẫn web để yêu cầu xóa tài khoản và dữ liệu (khai ở mục Data safety). Chủ dự án kiểm lại câu chữ chính sách Google Play hiện hành trước khi nộp; trang thông tin hiện tại có thể chưa đủ cho yêu cầu này vì chưa cho gửi yêu cầu.

## Luồng đề xuất (khớp app thật)
1. **Đăng nhập trên web** bằng đúng cách đã đăng ký: Firebase Auth Web SDK, email/mật khẩu, Google, Apple. Không nhập email rồi "tin" (không có xác minh thì ai cũng xóa được tài khoản người khác).
2. **Xác minh gần đây** (đăng nhập lại ngay trước khi xóa), giống bước "Xác minh đây là bạn" trong app.
3. **Kiểm không gian đang làm chủ**: còn không gian chung có thành viên khác thì chặn và nói rõ phải chuyển quyền hoặc xóa trong app (giống `ownerMustTransfer` ở `functions/src/leaveAllWorkspaces.ts`).
4. **Xác nhận** (gõ từ xác nhận), rồi gọi hàm phía máy chủ.
5. **Hàm phía máy chủ** (callable, kiểm `auth.token.auth_time` gần đây): rời mọi không gian chung (tái dùng `leaveAllWorkspaces`), xóa dữ liệu không gian cá nhân theo trình tự của `AccountDeletionService` (cờ `deletionRequestedAt`, xóa theo lô, `deletionDataClearedAt`, xóa thành viên/không gian, `users/{uid}`), thu hồi token Apple nếu có, xóa người dùng Auth. Chạy lại được nếu đứt giữa chừng (mọi bước lặp được).
6. Trang kết quả chỉ nói "đã xóa" **sau khi** hàm trả thành công; lỗi thì nói rõ và cho thử lại. Không mã yêu cầu giả, không hứa số ngày khi chưa chốt.

## Ràng buộc kỹ thuật
- Hiện app xóa dữ liệu đám mây **ở máy khách** (`docs/SYNC-DESIGN.md` §5, viết khi còn ở gói Spark). Project nay đã ở gói Blaze và đã có Cloud Functions, nên hàm phía máy chủ làm được; mỗi lượt xóa tốn thêm lượt đọc và ghi theo số tài liệu.
- Hosting `web/public` hiện chung với trang giữ chỗ `index.html`; `firebase deploy` không kèm `--only` sẽ đưa mọi thứ lên. Luôn dùng `--only` đúng đích.
- Web cần thêm cấu hình Auth cho miền web (miền được phép, nhà cung cấp Google/Apple cho web).

## Việc chủ dự án phải làm trong Console / quyết định
| Việc | Ai | Ghi chú |
|---|---|---|
| Đặt cảnh báo ngân sách trước khi mở hàm xóa cho web | Chủ dự án | Project đã ở gói Blaze |
| Bật Google và Apple cho Web trong Firebase Auth, thêm miền web vào danh sách được phép | Chủ dự án | Apple cần Services ID và khóa `.p8` (không đưa vào kho mã) |
| Chốt số ngày xóa hoàn toàn trên máy chủ và ghi vào Chính sách quyền riêng tư | Chủ dự án | Trang hiện không hứa số ngày |
| Chốt tên miền chính thức (hiện chỉ có `teamnotes.example`, chưa đổi) | Chủ dự án | Đường dẫn Play phải là tên miền thật |
| Khai đường dẫn xóa tài khoản trong Play Console (Data safety) | Chủ dự án | Sau khi trang gửi được yêu cầu thật |
| Có cần xóa dữ liệu thủ công qua email hỗ trợ trong lúc chờ không | Chủ dự án | Email hỗ trợ thật chưa có; không tự đặt |

## Chưa làm
Mã web đăng nhập, hàm Cloud Function và kiểm thử Emulator cho luồng này. Làm sau khi chủ dự án chốt các mục trên.
