# Đồng bộ lên tài khoản: nối vào app (mặc định tắt)

> Nhánh: `feat/sync-status-real` · Ngày: 2026-12-17 · PR: (xem PR) · Q162 = lát 8 của `docs/SYNC-DESIGN.md` §4

## Mục tiêu
Lần đầu **nối đồng bộ Firestore vào app**, nhưng an toàn theo quyết định của chủ dự án: **mặc định TẮT**, hỏi **một lần**, chỉ chạy khi đủ **ba điều kiện**, ghi chú khóa **không bao giờ** rời máy, và dữ liệu không bao giờ mất khi chưa đồng bộ (hàng đợi vẫn tích lũy).

## Ba điều kiện (thiếu bất kỳ cái nào: không có lượt đẩy hay kéo nào)
1. **Đăng nhập thật** bằng Firebase Auth (`FirebaseAuthRepository`): phiên cục bộ, bản giả, chưa đăng nhập đều không đủ.
2. **Đã đồng ý** các điều khoản (`session.consented`).
3. **Đã bật** "Đồng bộ lên tài khoản" (mặc định tắt).

`syncBlockProvider` cho biết lý do chưa chạy (`notRealAccount`, `noConsent`, `disabled`, `noServer`); `syncEligibleProvider` = đủ điều kiện. Điều kiện được kiểm **trong `SyncCoordinator`** (mọi đường vào: ghi cục bộ, có mạng lại, mở lại app, đổi chính sách, và cả nút "Đồng bộ ngay" do người dùng bấm đều không vượt qua được) và trong `remoteGatewayProvider` (chưa đủ thì dùng cổng "chưa kết nối"). Trạng thái mới `SyncMode.disabled`: thao tác vẫn nằm trong hàng đợi, không hẹn giờ thử lại.

## Hỏi một lần
Sau khi vào khung chính (đã đăng nhập thật, đồng ý, chọn không gian), `SyncOptInHost` hiện một tờ giải thích bằng ngôn ngữ thường (vi/en/ja): dữ liệu được lưu thêm trên máy chủ Google Cloud (Firebase, Đài Loan) gắn với tài khoản, ghi chú đang khóa không bao giờ rời máy, tắt được trong Cài đặt. "Bật đồng bộ" bật; "Để sau" hoặc vuốt đóng thì không bật và **không hỏi lại** (ghi nhận lúc hỏi). Nếu đang có hộp thoại khác (gợi ý thiết lập lần đầu) thì chờ nó đóng. Chuỗi này nên được luật sư duyệt trước khi bật cho người dùng thật.

## Giao diện
- **Cài đặt › Đồng bộ**: hàng "Đồng bộ lên tài khoản" ở đầu trang (công tắc; thiếu tài khoản thật/đồng ý thì không có công tắc, chỉ giải thích).
- **Trung tâm đồng bộ**: trạng thái "Chưa bật đồng bộ" (biểu tượng xám), lời giải thích theo lý do, nút "Bật đồng bộ" khi bật được ngay.
- **Khóa ghi chú**: khi khóa đang bật hiện nhãn **"Chỉ ở máy này"** kèm lời giải thích (cổng cũng không bao giờ ghi ghi chú khóa lên máy chủ; kéo về không ghi đè ghi chú khóa).
- Mọi màu, khoảng cách, cỡ chữ theo token; chữ 200% và giao diện tối đã kiểm.

## Khi đủ điều kiện, mỗi lượt đồng bộ
`prepare` (tạo không gian cá nhân `p_<uid>` một lần) → **đẩy** (`SyncEngine` → `FirestoreRemoteGateway`) → **kéo** (`PullEngine`, giãn tối thiểu 1 phút giữa hai lần trừ khi bấm "Đồng bộ ngay", mở lại app hoặc có mạng lại). Lớp `PluginDocStore` (`cloud_firestore`) là lớp mỏng, **chưa được kiểm trên Firestore thật**.

## Ảnh chụp
![Tờ hỏi một lần (sáng)](screenshots/optin-light.png)
![Tờ hỏi một lần (tối)](screenshots/optin-dark.png)
![Cài đặt › Đồng bộ, đang tắt (mặc định) (sáng)](screenshots/settings-off-light.png)
![Cài đặt › Đồng bộ, đang tắt (mặc định) (tối)](screenshots/settings-off-dark.png)
![Cài đặt › Đồng bộ, đã bật (sáng)](screenshots/settings-on-light.png)
![Cài đặt › Đồng bộ, đã bật (tối)](screenshots/settings-on-dark.png)
![Trung tâm đồng bộ khi chưa bật (sáng)](screenshots/status-off-light.png)
![Trung tâm đồng bộ khi chưa bật (tối)](screenshots/status-off-dark.png)

(Ảnh chụp từ màn thật dựng trong test widget, vi, khung 402×874. Nhãn "Chỉ ở máy này" ở màn khóa ghi chú được kiểm bằng test, chưa có ảnh riêng.)

## Kiểm thử
- `test/data/sync/sync_gate_test.dart`: mặc định tắt; ba điều kiện (5 trường hợp thiếu: không có lượt gọi nào kể cả bấm tay; hàng đợi giữ nguyên); đủ điều kiện thì đẩy lên `p_<uid>` + tạo không gian + kéo về; bật sau khi đã có thao tác chờ; tắt giữa chừng; đăng xuất; ghi chú khóa không rò (kể cả sửa) và không bị ghi đè; kéo về giãn.
- `test/sync/sync_account_ui_test.dart`: hỏi một lần (bật/để sau/không hỏi lại/không hỏi khi chưa phải lúc), công tắc Cài đặt (bốn lý do), trung tâm đồng bộ, vi/en/ja, chữ 200%, tối. `test/note_export_lock/...`: nhãn "Chỉ ở máy này".
- Các test nối dây đồng bộ cũ nay ghi đè `syncEligibleProvider=true` (có ghi chú trong commit `test(fix)`).

## Ghi chú / việc còn lại
- **Lựa chọn theo từng tài khoản** (sửa theo review #477): khóa lưu `pref.syncEnabled.<uid>` / `pref.syncAsked.<uid>` (mã tài khoản mã hóa an toàn bằng `encodeUidForKey`, dùng chung với tên tệp DB). Người đăng nhập sau trên cùng máy không thừa hưởng lựa chọn của người trước: với họ đồng bộ vẫn tắt, tờ hỏi hiện riêng, không có lượt đẩy/kéo nào; người trước đăng nhập lại vẫn thấy lựa chọn cũ.
- **Rules chưa deploy hiện rõ, không im lặng:** máy chủ từ chối (`permission-denied`) làm trạng thái đồng bộ ở "Lỗi" kèm lời giải thích riêng ("Máy chủ chưa cho phép đồng bộ (cấu hình phía máy chủ chưa sẵn sàng)…", vi/en/ja), phân biệt với lỗi mạng; thao tác vẫn an toàn trong hàng đợi.
- **Chưa kiểm:** Firebase thật. **Rules chưa deploy** (chủ dự án tự chạy; agent không deploy) nên bật đồng bộ trên bản thật hiện sẽ bị Rules từ chối (`permission_denied`) cho tới khi deploy. `PluginDocStore` (đặc biệt truy vấn `orderBy(updatedAt).orderBy(documentId).startAfter`, giao dịch, ánh xạ lỗi) chỉ kiểm bằng biên dịch: **bản dựng iOS simulator (flavor staging) với `cloud_firestore` thành công**; Android chưa dựng được ở máy này (thiếu SDK android-37, đã ghi từ trước).
- Kéo về mới có thư mục và ghi chú (sự kiện, việc, thẻ, mẫu chưa kéo về). Màn nhật ký đồng bộ, xóa dữ liệu đám mây khi tắt đồng bộ (lát 9) và App Check chưa làm.
- Tắt đồng bộ chỉ ngừng đẩy/kéo; dữ liệu đã lên máy chủ giữ nguyên (xóa đám mây là lát 9).
