# Cổng đồng bộ Firestore: hợp đồng chung, thư mục, không gian cá nhân

> Nhánh: `feat/sync-gateway-contract` · Ngày: 2026-12-16 · PR: (xem PR) · Lát 1 của `docs/SYNC-DESIGN.md` §6 (phương án B đã chốt)

## Mục tiêu
Dựng nền để đồng bộ nhiều máy mà **chưa bật gì cho người dùng**: một cổng `FirestoreRemoteGateway` đẩy thao tác của outbox lên `workspaces/p_<uid>`, kiểm bằng cùng một bộ test trên bản trong bộ nhớ và trên Firestore Emulator thật. Lát này chỉ đẩy **thư mục**.

## Cách hoạt động
- `DocStore` (`lib/data/firebase/doc_store.dart`): cổng tối thiểu tới kho kiểu Firestore (`get`, `where`, `commit` nhiều ghi nguyên tử, dấu `serverTimestamp`). Cổng đồng bộ chỉ nói chuyện qua đây.
- `FirestoreRemoteGateway`: `folder` create/update → `set(merge)` (tự idempotent, người ghi sau thắng); `folders/order` → `sortIndex` cho thư mục đang có; `folder` delete → tombstone `purged=true` và, **cùng một lần ghi**, ghi chú trong thư mục ra khỏi thư mục (hoặc vào thùng rác nếu `notesToTrash`) với `revision+1`; gửi lại lệnh xóa không tăng revision lần hai. Thực thể khác (`note`, `event`…) trả `PushRejected` có lý do, vì chưa tới lát của chúng; cổng chưa nối vào app nên chưa thao tác thật nào bị từ chối.
- Lỗi: mất mạng → `RemoteUnavailable` (thử lại); Rules từ chối → `PushRejected`; payload hỏng → `PushRejected`.
- `ensurePersonalWorkspace(name)`: tạo `workspaces/p_<uid>` + `members/<uid>` (owner) trong một lần ghi, đã có thì không làm gì. Cần Rules của lát 2 mới chạy được trên Firestore thật.
- Kho Emulator (`test/support/emulator_doc_store.dart`) nói REST thuần Dart nên chạy được trong `flutter test`; test gắn tag `emulator` tự bỏ qua khi không có `FIRESTORE_EMULATOR_HOST`. CI có job `emulator`.
- Không có giao diện mới; ảnh là kết quả thật của lệnh test Emulator. Không đổi outbox, không nối cổng vào `remoteGatewayProvider` (vẫn "chưa kết nối"), không thêm phụ thuộc `cloud_firestore`.

## Ảnh chụp
![Kết quả hợp đồng trên Emulator (sáng)](screenshots/emulator-contract-light.png)
![Kết quả hợp đồng trên Emulator (tối)](screenshots/emulator-contract-dark.png)

## Kiểm thử
- `app/test/data/firebase/` : `doc_store_contract.dart` + `in_memory_doc_store_test.dart`, `firestore_remote_gateway_contract.dart` + `firestore_remote_gateway_test.dart` (bộ nhớ, ánh xạ lỗi, so với cổng giả), `emulator_gateway_test.dart` (cùng hợp đồng trên Emulator).
- Chạy tay: `cd firebase/rules-tests && npx firebase emulators:exec --config ../../firebase.json --only firestore --project demo-best-note "cd ../../app && flutter test --tags emulator"` (18 đạt).
- Ca biên: tạo lại thư mục đã xóa; id lạ trong thứ tự; xóa gửi lại; ghi chú của thư mục khác không bị đụng; null tường minh trong `where`.

## Ghi chú / việc còn lại
- **Chưa kiểm:** chạy trên Firestore thật (`teamnotes-dev`); lớp plugin `cloud_firestore` cho `DocStore` (viết ở lát nối vào app; lưu ý truy vấn null phải dùng `isNull: true`); `ensurePersonalWorkspace` trên Emulator chỉ qua cổng bỏ qua Rules (Rules B là lát 2).
- **Lệch so với bảng lát 1 của thiết kế:** Rules + ma trận quyền cho phương án B nằm ở lát 2; `remoteGatewayProvider` chưa đổi (đồng bộ mặc định tắt, lát 8).
- Xóa thư mục đọc-rồi-ghi (không giao dịch): đủ cho một người một máy; lát 3 thay bằng giao dịch + CAS.
