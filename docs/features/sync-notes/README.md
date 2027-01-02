# Đẩy ghi chú lên Firestore (cổng + Rules CAS)

> Nhánh: `feat/sync-notes` · Ngày: 2026-12-17 · PR: (xem PR) · Q158 = lát 3 của `docs/SYNC-DESIGN.md` §1.2–§1.5, §6

## Mục tiêu
`FirestoreRemoteGateway` đẩy được thao tác **ghi chú** của outbox lên `workspaces/p_<uid>/notes/{id}` an toàn khi nhiều máy, và Security Rules chặn ghi đè sai. **Chưa nối vào app** (`remoteGatewayProvider` vẫn "chưa kết nối" tới lát 8) và **không có giao diện mới**: ảnh là kết quả thật của bộ test Emulator.

## Cách hoạt động
- **Giao dịch** (`DocStore.runTransaction`): đọc tài liệu rồi ghi nguyên tử.
- **So sánh-và-đặt:** `update`/`delete` chỉ áp dụng khi `revision` máy chủ == `baseRevision`; sai (lùi hoặc vượt) → `PushConflict` kèm JSON bản máy chủ **có `revision`** (không lộ `opIds`, `updatedBy`…). Revision mới = `baseRevision + op.bumps` (thao tác gộp ở #466), ghi `lastBumps` để Rules kiểm bước nhảy.
- **Idempotent:** `opIds` giữ 20 mã gần nhất; gửi trùng → `PushOk` cùng revision, không ghi lại.
- **Thùng rác** = `trashedAt` (+`deletedBy`), khôi phục = `null`. **Xóa hẳn** = tombstone `purged=true`, xóa tiêu đề/khối/thẻ, giữ tài liệu cho máy ngoại tuyến lâu; sửa sau tombstone → `PushRejected('note_purged')`.
- **Định dạng:** `format: 'blocksV1'` (để R4 chuyển Yjs). Payload `create` đã gộp có thể mang cả nội dung lẫn thuộc tính; bộ đọc trường dùng chung cho `create`/`update`.
- **Ghi chú khóa không bao giờ lên máy chủ:** cổng nhận hàm `isSyncExcluded(entity, id)`; nếu true thì thao tác được coi là đã áp dụng (hàng đợi không kẹt) nhưng không ghi gì. Cờ thật do lát 8 cung cấp.
- **Giới hạn:** payload quá 900 KB → `PushRejected('note_too_large')`; lý do từ chối chỉ là mã kỹ thuật (`note_not_found`, `note_purged`, `bad_payload:<trường>`), không chứa nội dung.
- **Rules** (`firebase/firestore.rules`, khối `noteSync` trong `permissions.json` là nguồn chung): tạo → `revision == lastBumps`; sửa → `revision == cũ + lastBumps`, `1 ≤ lastBumps ≤ 100`, `opIds ≤ 20`, `updatedAt == request.time`, `updatedBy == uid`, trường chỉ trong danh sách, không sửa tài liệu đã `purged`. Xóa cứng giữ quyền theo ma trận.

## Ảnh chụp
![Kết quả test (sáng)](screenshots/notes-sync-contract-light.png)
![Kết quả test (tối)](screenshots/notes-sync-contract-dark.png)

## Kiểm thử
- Dart: `app/test/data/firebase/note_gateway_contract.dart` (18 ca) chạy cho bản trong bộ nhớ và Emulator; `doc_store_contract.dart` thêm 4 ca giao dịch. Emulator: 40 test đạt (lệnh trong `firebase/README.md`).
- Rules: `firebase/rules-tests/notes-cas.test.mjs` (tấn công: trùng/lùi/nhảy sai `revision`, `lastBumps` 0/âm/vượt trần, `opIds` > 20, `updatedAt` giả, người ghi giả, trường lạ, viewer/người ngoài, sửa tombstone, ghi đè cả tài liệu) + ma trận vai trò dùng thân hợp lệ từ `noteSync.matrixBodies`. Tổng 486 test Rules đạt.

## Ghi chú / việc còn lại
- **Chưa kiểm:** Firestore thật (`teamnotes-dev`; **CHỜ CHỦ DỰ ÁN** deploy Rules như #463, nay gồm cả Rules ghi chú); plugin `cloud_firestore` cho `DocStore` (truy vấn null dùng `isNull: true`; giao dịch dùng `runTransaction`); cờ khóa thật; kéo về (lát 5).
- Rules ghi chú siết chặt hơn trước: client cũ ghi `{title}` trần sẽ bị từ chối (chưa có client nào ghi thật).
- Xóa cứng tài liệu vẫn cho `canWrite` (theo ma trận) để không đổi quyền xóa; cổng luôn dùng tombstone.
- Chưa có: sự kiện/việc/thẻ/mẫu (lát 4), kéo về và hợp nhất (lát 5–6).
