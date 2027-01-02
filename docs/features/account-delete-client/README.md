# Xóa tài khoản ở máy khách (gói Spark, không Functions)

> Nhánh: `feat/account-delete-client` · Ngày: 2026-12-19 · PR: (xem PR) · Q163 = lát 9 của `docs/SYNC-DESIGN.md` §5, hàng "Xóa tài khoản"

## Mục tiêu
Người dùng đăng nhập thật (Firebase email/mật khẩu) xóa được tài khoản của mình, kể cả dữ liệu đã đồng bộ lên đám mây, **mà không cần Cloud Functions** (Spark, quyết định phương án B). Việc xóa chạy ở máy khách, theo thứ tự cố định, **không nguyên tử** nhưng **tiếp tục được** nếu dừng giữa chừng.

## Thứ tự xóa (`AccountDeletionService`)
1. Ghi cờ `users/{uid}.deletionRequestedAt` (giờ máy chủ), bằng merge nên không mất hồ sơ.
2. Xóa từng tài liệu của `workspaces/p_<uid>` theo lô tối đa 500: `notes`, `events`, `tasks`, `tags`, `templates`, `eventNotes`, `folders` (kể cả **tombstone**).
3. Đánh dấu `users/{uid}.deletionDataClearedAt`. Từ đây lần chạy lại không liệt kê dữ liệu nữa (thành viên có thể đã mất nên Rules sẽ từ chối đọc).
4. Xóa `members/<uid>`, rồi `workspaces/p_<uid>`.
5. Xóa `users/{uid}`.
6. `AccountDeleter` gọi tiếp `deleteAccount()` của Firebase Auth (cần đăng nhập lại gần đây). Chưa từng đồng bộ (không có không gian trên máy chủ) thì các bước dọn dữ liệu được bỏ qua.

Mọi bước lặp lại được: chạy lại `run()` là tiếp tục. Test dừng ở **từng** lô rồi chạy lại cho thấy kết quả sạch (bộ nhớ và Emulator).

## Tiếp tục khi dừng giữa chừng
- Máy lưu **dấu "đang xóa tài khoản"** (`pref.deletePending.<uid mã hóa>`) trước khi bắt đầu; chỉ xóa dấu khi tài khoản đăng nhập đã bị xóa.
- Lúc mở app, `accountDeletionResumeProvider` chạy tiếp **chỉ khi máy này có dấu** (không có dấu thì **không gọi mạng**). Lỗi bị nuốt, dấu giữ nguyên, app mở bình thường.
- Trước khi bắt đầu, `AccountDeleter` **tắt "Đồng bộ lên tài khoản"** của tài khoản này để bộ đẩy không dựng lại tài liệu vừa xóa.

## Rules (`firebase/firestore.rules`, khối `accountDelete` ở `permissions.json`)
Hàm `accountDeleting(wid)`: người dùng đã đăng nhập, `wid == p_<uid của chính mình>`, và `users/<uid>.deletionRequestedAt` **đã đặt (khác null)**. Chỉ khi đó mới cho: đọc không gian (kể cả khi chưa từng có, để biết không còn gì phải dọn), xóa mọi loại tài liệu trong không gian (kể cả ghi chú còn sống), xóa **thành viên của chính mình**, xóa không gian. Không có cờ, người khác (kể cả khi cờ của họ đã đặt), khách: bị từ chối. Test Node `account-delete.test.mjs` (thứ tự hợp lệ, lô 200 lệnh, các ca tấn công và lạm dụng); toàn bộ bộ Rules 673 ca xanh.

## Xác nhận hai bước (màn `SCR-AUTH-DELETE-CONFIRM`)
1. **Xác minh**: nhập mật khẩu (đăng nhập lại bằng `reauthenticateWithPassword`; sai mật khẩu báo lỗi, không lộ gì). Mật khẩu chỉ nằm trong ô nhập, không lưu, không ghi log.
2. **Giữ nút 2 giây** (hoặc gõ "XÓA"). Có thanh tiến trình; lỗi mạng hiện rõ kèm **Thử lại**; máy chủ từ chối (Rules chưa deploy) hiện nguyên nhân riêng; "cần đăng nhập lại gần đây" quay về bước 1.
Phiên cục bộ/bản giả (không có đám mây) giữ luồng cũ, không có ô mật khẩu. Sau khi tài khoản bị xóa, phiên mất nên `/delete/done` được thêm vào các màn công khai của `guardRedirect` (màn kết quả tĩnh).

**Dữ liệu trên máy được giữ nguyên** (cơ sở dữ liệu theo từng tài khoản vẫn ở đó cho tới khi người dùng tự xóa); màn kết quả ghi rõ điều đó.

## Ảnh chụp
![Xác minh bằng mật khẩu (sáng)](screenshots/confirm-verify-light.png)
![Xác minh bằng mật khẩu (tối)](screenshots/confirm-verify-dark.png)
![Mất mạng giữa chừng, có Thử lại (sáng)](screenshots/confirm-error-network-light.png)
![Mất mạng giữa chừng, có Thử lại (tối)](screenshots/confirm-error-network-dark.png)
![Đã xóa (sáng)](screenshots/done-light.png)
![Đã xóa (tối)](screenshots/done-dark.png)

(Ảnh chụp từ màn thật dựng trong test widget, vi, khung 402×874.)

## Kiểm thử
- `test/data/sync/account_deletion_test.dart`: xóa sạch kể cả tombstone, không đụng người khác; **thứ tự**; cờ ghi trước và bằng merge; lô ≤ cỡ lô; **dừng ở từng commit rồi chạy lại**; đã "dọn dữ liệu" thì không liệt kê lại; chưa từng đồng bộ; lỗi quyền/mạng ném nguyên dạng; chạy hai lần.
- `test/data/sync/account_deleter_test.dart`: tắt đồng bộ → dấu → đám mây → tài khoản → bỏ dấu; cần đăng nhập lại thì dấu còn; `resumeIfPending` (không dấu thì không làm gì; lỗi bị nuốt).
- `test/auth/account_delete_auth_test.dart`: đăng nhập lại bằng mật khẩu, xóa Auth, `requires-recent-login` → `sessionExpired`.
- `test/auth/delete_account_flow_test.dart`: màn xác nhận (sai mật khẩu, thành công, mất mạng + thử lại, Rules từ chối, cần đăng nhập lại, phiên cục bộ, guard).
- `test/data/firebase/doc_store_contract.dart` (thêm `list` và `DocWrite.delete`, chạy bản bộ nhớ + Emulator), `account_delete_matrix_test.dart` (khớp `permissions.json`), `test/data/sync/emulator_account_deletion_test.dart` (Emulator: nhiều lô, dừng giữa chừng).
- Rules: `firebase/rules-tests/account-delete.test.mjs`.

## Ghi chú / việc còn lại
- **Chưa kiểm Firebase thật.** Rules **chưa deploy** (chủ dự án tự chạy); chưa deploy thì xóa đám mây bị từ chối và màn hiện đúng nguyên nhân. `PluginDocStore.list` và `commit` có lệnh xóa, `PluginFirebaseAuthGateway.reauthenticate/deleteCurrentUser` chỉ kiểm bằng biên dịch (lớp mỏng, bỏ qua coverage).
- Chỉ Email/Mật khẩu có xác minh lại (Google/Apple chưa có đăng nhập thật; làm ở lát sau).
- Các **bộ sưu tập con** của ghi chú (`updates`, `snapshots`, `comments`) chưa được app ghi nên chưa dọn; Rules đã cho xóa khi đang xóa tài khoản, cần thêm vào danh sách dọn khi soạn chung/bình luận (R4) được nối.
- Xóa phía máy chủ đầy đủ (hạn 30 ngày, ảnh, dữ liệu không gian chia sẻ) cần Blaze (R7); chưa làm.
- Văn bản mô tả ở "Trước khi xóa, bạn nên biết" (`SCR-AUTH-DELETE-INFO`) vẫn là bản mẫu cũ (nhắc Google, không gian giả); cần Tech Lead/chủ dự án quyết định nội dung cuối (pháp lý).
