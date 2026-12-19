# Đẩy sự kiện, việc, thẻ, mẫu, liên kết sự kiện–ghi chú

> Nhánh: `feat/sync-calendar-tasks` · Ngày: 2026-12-17 · PR: (xem PR) · Q160 = lát 4 của `docs/SYNC-DESIGN.md` §1.2

## Mục tiêu
`FirestoreRemoteGateway` đẩy thêm năm loại thực thể của outbox, kèm Security Rules cho bốn bộ sưu tập mới. **Chưa nối vào app**, **không có giao diện mới**: ảnh là kết quả thật của bộ test.

## Cách hoạt động
- **Có revision (sự kiện, việc):** cùng đường với ghi chú (`_revisioned`): giao dịch, so sánh-và-đặt theo `revision`, đặt `revision = base + bumps`, `lastBumps`, `opIds` (20 mã), tombstone `purged` (xóa tiêu đề/địa điểm/người tham dự…), `PushConflict` kèm bản máy chủ **có `revision`** và không lộ trường nội bộ, `*_not_found`/`*_purged`/`*_too_large`. Trường lưu đúng như payload (ngày thuần `yyyy-MM-dd`, thời điểm ISO UTC, `rrule`, `exdates`…); khóa lạ bị bỏ, `title` sai kiểu → `bad_payload:title`.
- **Không revision (thẻ, mẫu, liên kết):** người ghi sau thắng bằng `set(merge)` (tự idempotent), tem `updatedAt` (giờ máy chủ) + `updatedBy`; xóa = tombstone (`purged`), thẻ gộp ghi `mergedInto`; tạo lại cùng id sống lại; đổi tên mẫu không mất khối; khôi phục mẫu mang `index`.
- **Mã tài liệu liên kết:** khóa "sự kiện|mili giây UTC" (hoặc `|series`) mã hóa phần trăm (`encodeEventNoteDocId`): không có `/`, `.`, `__` đầu, và hai khóa khác nhau không bao giờ trùng.
- **Rules** (`firestore.rules`; `permissions.json` → `docSync` là nguồn chung): `events`/`tasks` CAS như ghi chú; `tags`/`templates`/`eventNotes` yêu cầu tem `updatedAt == request.time`, `updatedBy == uid`, danh sách trường cố định; **xóa cứng chỉ khi đã `purged`** (dọn tombstone) cho cả năm bộ sưu tập; bộ sưu tập lạ vẫn bị chặn; `folders` giữ quy tắc cũ. Ma trận: ô `delete` của `events`, `tasks` đổi `canEdit` → `none` (như ghi chú), thêm ba bộ sưu tập mới.

## Ảnh chụp
![Kết quả test (sáng)](screenshots/entities-tests-light.png)
![Kết quả test (tối)](screenshots/entities-tests-dark.png)

## Kiểm thử
- Dart: `app/test/data/firebase/entity_gateway_contract.dart` chạy cho bộ nhớ và Emulator (sự kiện và việc 11 ca mỗi loại; thẻ, mẫu, liên kết mỗi loại vài ca). Emulator: **75 test đạt**.
- Rules: `firebase/rules-tests/docs-rules.test.mjs` (tấn công revision/bumps/opIds/updatedAt/người ghi/trường lạ/tombstone/xóa cứng/vai trò cho từng bộ sưu tập) + ma trận mở rộng. Tổng **661 test Rules đạt**.
- Lỗi của kho test tìm thấy khi chạy Emulator: mã tài liệu chứa `%` và `|` phải mã hóa riêng trong URL (đã sửa ở `emulator_doc_store.dart`, chỉ là code test).

## Ghi chú / việc còn lại
- **Chưa kiểm:** Firestore thật (**CHỜ CHỦ DỰ ÁN** deploy Rules: nay thêm bốn bộ sưu tập); plugin `cloud_firestore`; kéo về cho các thực thể này (PullEngine mới chỉ có thư mục và ghi chú).
- Chưa có gộp ba bên cho sự kiện/việc (không có `baseDoc`): xung đột đi đường hiện có; thiết kế đề xuất gộp theo trường ở lát xung đột.
- Rules sự kiện/việc siết chặt hơn trước (trước đó mọi thân đều được ghi); chưa có client nào ghi thật.
