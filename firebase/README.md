# Firebase của best-note

Project dùng chung cho flavor dev và staging: **`best-note-cfce7`** (Firestore `(default)` ở asia-east1, gói Blaze; project số `86276681446`, tài khoản Google cá nhân, không thuộc tổ chức Workspace). Đổi project: `python3 tool/set_firebase_project.py <project-id>` rồi `flutterfire configure`. Flavor `prod` **chưa có project** nên không có bí danh `prod` trong `.firebaserc`; khi có thì thêm vào đó.

> Quy tắc hiện tại (ticket LOGIC-FIRST): **không deploy** (`firebase deploy` rules/indexes/functions), không nâng Blaze, không đổi cấu hình Console. Mọi thứ kiểm bằng Emulator và bản giả có test; deploy là việc của chủ dự án.

## Chạy test Security Rules bằng Emulator

Cần Node 22+ và Java 11+ (Emulator Firestore là tệp Java; `firebase-tools` 14 chạy được với Java 18, bản 15 sẽ đòi JDK 21). Lần đầu Emulator tự tải về `~/.cache/firebase/emulators` (CI có cache thư mục này).

```bash
cd firebase/rules-tests
npm ci
npm test
```

`npm test` chạy `firebase emulators:exec --only firestore --project demo-best-note "node --test"`: project `demo-*` nên **không gọi mạng và không chạm `best-note-cfce7`**. Gồm: `firestore.rules.test.mjs` (các kịch bản cụ thể) và `permissions.matrix.test.mjs` (ma trận vai trò × thao tác × bộ sưu tập sinh từ `permissions.json`, cùng file mà test Dart đọc, kèm kiểm đồng bộ ma trận ↔ rules). Gồm cả `personal-workspace.test.mjs` (Rules phương án B: tạo đúng một không gian cá nhân `p_<uid>`, các ca tấn công). `notes-cas.test.mjs` (Rules CAS ghi chú). `docs-rules.test.mjs` (sự kiện, việc, thẻ, mẫu, liên kết). Kết quả hiện tại: 661 test, 0 lỗi.

CI: job `rules` trong `.github/workflows/ci.yml` chạy đúng lệnh trên mỗi PR.

## Test hợp đồng cổng đồng bộ trên Emulator

Test Dart gắn tag `emulator` (cổng `FirestoreRemoteGateway`, kho `DocStore`) chạy trên cùng Emulator; không có `FIRESTORE_EMULATOR_HOST` thì tự bỏ qua:

```bash
cd firebase/rules-tests
npx firebase emulators:exec --config ../../firebase.json --only firestore --project demo-best-note "cd ../../app && flutter test --tags emulator"
```

CI: job `emulator` trong `.github/workflows/ci.yml`.

## Chạy Emulator để thử app (Auth, Firestore, Storage)

```bash
# từ thư mục gốc repo (nơi có firebase.json)
firebase emulators:start --only auth,firestore,storage --project demo-best-note
```

Cổng theo `firebase.json`: Auth 9099, Firestore 8080, Storage 9199, giao diện 4000. App nối Emulator là việc của các lát sau (L2 trở đi).

Test Cloud Functions trên Emulator: `functions/README.md`.

Hướng dẫn từng bước nâng Blaze, đặt cảnh báo ngân sách và deploy Functions cho người không rành kỹ thuật: `firebase/BLAZE-SETUP.md`.

## Việc chỉ chủ dự án làm (agent chỉ đề xuất lệnh)

- Triển khai rules lên `best-note-cfce7`: `firebase deploy --only firestore:rules --project best-note-cfce7` (chưa chạy; rules, kể cả phần không gian cá nhân `p_<uid>`, hiện **chưa** được triển khai; đồng bộ thật chỉ chạy được sau khi chủ dự án chạy lệnh này).
- Nâng Blaze (cần cho Cloud Functions), tạo project prod, đổi nhà cung cấp đăng nhập, hạn chế khóa API.
- Không bao giờ commit `google-services.json`, `GoogleService-Info.plist`, khóa service account hay mật khẩu (kho công khai); `tool/tests/firebase_config_test.py` kiểm điều này.

## Rules R3 (lát R1, Q178): cần chủ dự án deploy lại Rules

Thay đổi so với bản đang chạy: `users/{uid}/memberships` (chính chủ đọc, không ai ghi), `users/{uid}/limits` (đóng hoàn toàn), `workspaces/{wid}/invites` và `workspaces/{wid}/audit` (owner/admin đọc, không ai ghi). `p_<uid>` không đổi. Lệnh (chạy từ thư mục gốc của repo, nơi có `firebase.json`):

```bash
cd "<thư mục gốc repo đã clone>"   # nơi có firebase.json (không phải thư mục firebase/)
firebase deploy --only firestore:rules --project best-note-cfce7
```

## Chặn ghi khi đang chờ xóa (Q182): cần chủ dự án deploy lại Rules và Functions

Không gian chung có `deleteAt` thì mọi vai vẫn đọc được nhưng không ai tạo, sửa, xóa dữ liệu con trong Firestore; hoàn tác thì ghi lại được. `p_<uid>` không đổi. Functions `setMemberRole`, `createInvite` trả `pendingDeletion`; rời, đuổi và thu hồi lời mời vẫn chạy.

Chạy ở cùng thư mục như lệnh của mục Rules R3 ở trên:

```bash
firebase deploy --only firestore:rules --project best-note-cfce7
firebase deploy --only functions --project best-note-cfce7   # cần Blaze, xem BLAZE-SETUP.md
```

## Bình luận, phiên bản và dọn nhánh con (Q201): cần chủ dự án deploy lại Rules và Functions

Rules: chỉ tác giả sửa/xóa mềm lời bình luận của mình (trước đây mọi người không phải viewer sửa được lời người khác); người được sửa tạo và đặt tên phiên bản; ghi chú đã xóa hẳn không nhận thêm bình luận/phiên bản. Function `purgeNoteChildren` dọn các nhánh con khi xóa hẳn ghi chú (trigger Firestore: lần deploy đầu Firebase sẽ xin bật Eventarc).

```bash
firebase deploy --only firestore:rules --project best-note-cfce7
firebase deploy --only functions:purgeNoteChildren --project best-note-cfce7   # cần Blaze, xem BLAZE-SETUP.md
```
