# Nền Firebase: .firebaserc đúng project và chạy test Rules bằng Emulator

> Nhánh: `feat/firebase-rules-emulator` · Ngày: 2026-12-15 · PR: LOGIC-FIRST L0 (`docs/tickets/LOGIC-FIRST.md`) · không đổi hành vi app

## Thay đổi
- `firebase/.firebaserc`: `default`, `dev`, `staging` → `teamnotes-dev`; bỏ `prod` (chưa có project, không trỏ tên `bestnote-*` cũ).
- `firebase/README.md` (mới): lệnh chạy test Rules bằng Emulator, lệnh chạy Emulator để thử app, danh sách việc chỉ chủ dự án làm (deploy, Blaze, Console).
- `tool/tests/firebase_config_test.py` (vào `tool/tests/run_all.sh`): kiểm `.firebaserc`, README có đủ lệnh, không có tệp dịch vụ/bí mật bị commit.

## Đã kiểm
`cd firebase/rules-tests && npm test` trên máy này: 422 test, 0 lỗi, không gọi mạng (project `demo-best-note`). CI đã có job `rules` chạy đúng lệnh này nên không cần thêm job.

## Chưa kiểm / ghi chú
- Chưa deploy rules lên `teamnotes-dev` (ngoài quyền agent). **CHỜ CHỦ DỰ ÁN**: chạy `firebase deploy --only firestore:rules --project teamnotes-dev` khi muốn bật rules thật.
- Test Storage rules chưa có (TODO cũ của CI).
- Java 18 chạy được nhưng `firebase-tools` 15 sẽ đòi JDK 21 (CI cần nâng khi nâng `firebase-tools`).
