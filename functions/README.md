# Cloud Functions của best-note

TypeScript, Node 22, vùng `asia-east1` (khớp Firestore). Hiện có `createWorkspace`, `setMemberRole`, `removeMember`, `leaveWorkspace` (lát F2), `createInvite`, `previewInvite`, `acceptInvite`, `revokeInvite` (lát F3, `src/invites.test.ts`), `transferOwnership`, `scheduleDeleteWorkspace`, `undoDeleteWorkspace` và hàm lịch `purgeWorkspace` (lát F4, `src/ownership_delete.test.ts`; hàm lịch khi deploy cần Cloud Scheduler), `syncMemberProfile` và hàm lịch `purgeAudit` dọn nhật ký quá 90 ngày (Q185, `src/member_profile.test.ts`, `src/purge_audit.test.ts`), hàm lịch `emptyTrash` xóa hẳn ghi chú nằm trong thùng rác quá 30 ngày ở không gian chung (Q265, `src/empty_trash.test.ts`; cần Cloud Scheduler), `leaveAllWorkspaces` rời mọi không gian chung trước khi xóa tài khoản (Q186, `src/leave_all.test.ts`), `updateWorkspaceInfo` đổi tên/màu không gian (Q190, `src/workspace_info.test.ts`), `purgeNoteChildren` chạy khi ghi ghi chú: xóa hẳn thì dọn bình luận và phiên bản bên dưới (Q201, `src/purge_note_children.test.ts`; trigger Firestore, lần deploy đầu cần bật Eventarc); các hàm R3 còn lại xem `docs/R3-DESIGN.md` mục 5. Giới hạn theo gói và tần suất nằm ở một chỗ: `src/limits.ts`. Token mời = `<mã không gian>.<256 bit ngẫu nhiên>`, chỉ lưu SHA-256 của phần bí mật; mọi lý do hỏng của preview/accept cho cùng một lỗi `not-found`. **Chưa deploy**; deploy là việc của chủ dự án (`firebase/BLAZE-SETUP.md`).

## Lệnh
```bash
cd functions
npm ci
npm run lint     # kiểm kiểu, không sinh tệp
npm run build    # biên dịch ra lib/
npm test         # biên dịch rồi chạy test; test cần Emulator sẽ tự bỏ qua nếu không có Emulator
```

## Chạy test trên Emulator (Functions + Firestore + Security Rules)
Cần Node 22+ và Java 11+ (Emulator là tệp Java; `firebase-tools` 14 chạy được với Java 18, bản 15 sẽ đòi JDK 21). Project `demo-*` nên **không gọi mạng, không cần Blaze, không chạm `best-note-cfce7`**. Dùng chung `firebase-tools` của `firebase/rules-tests`:

```bash
cd firebase/rules-tests && npm ci && cd ../../functions && npm ci
cd ../firebase/rules-tests
npx firebase emulators:exec --config ../../firebase.json --only firestore --project demo-best-note-functions "cd ../../functions && npm test"
```

`npm test` chạy các tệp test **lần lượt** (`--test-concurrency=1`): mọi tệp dùng chung một Emulator và `clearFirestore()` xóa sạch dữ liệu, nên chạy song song sẽ phá lẫn nhau.

Chạy `npm test` mà không có `FIRESTORE_EMULATOR_HOST` thì các test Emulator hiện "skipped" (không phải lỗi). CI: job `functions` (lint, build, test; test Emulator bị bỏ qua) và `functions-emulator` (chạy thật trên Emulator).

## Viết test cho một hàm mới
Tệp `src/<tên>.test.ts` (biên dịch thành `lib/<tên>.test.js`, được `npm test` nhặt tự động). Tiện ích ở `src/testing/emulator.ts` (chỉ cho test, không export từ `index.ts`):

| Tiện ích | Việc làm |
|---|---|
| `skipReason()` | trả lý do bỏ qua khi không có Emulator; truyền vào `describe(..., { skip })` |
| `setupEmulator()` | khởi tạo Admin SDK trỏ vào Emulator |
| `callAs(fn, uid, data)` | gọi callable như người dùng `uid` (`undefined` = chưa đăng nhập), không qua mạng |
| `rulesEnv()` | môi trường `@firebase/rules-unit-testing` nạp `firebase/firestore.rules` thật, để kiểm máy khách thấy/ghi được gì sau khi Function chạy |
| `clearFirestore()` | xóa sạch dữ liệu Emulator (gọi trong `beforeEach`) |
| `seedWorkspace(id, {uid: vai})`, `membersOf`, `membershipsOf`, `auditOf`, `ownedCountOf`, `workspaceDoc` | dựng sẵn không gian chung và đọc lại kết quả bằng Admin SDK |
| `workspaceOf(id, memberUid?)` | đọc tài liệu bằng Admin SDK (bỏ qua Rules) để kiểm thứ Function đã ghi |

Mẫu: `src/workspace_core.test.ts` (ma trận vai × hàm với "nhà tiên tri" độc lập, test đồng thời, nhật ký) và `src/workspace.test.ts` (`createWorkspace`: chưa đăng nhập, tên rỗng/81/emoji UTF-16, tạo owner, Rules chặn máy khách tự đổi quyền).
