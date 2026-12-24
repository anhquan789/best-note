# Đưa dữ liệu `local` vào tài khoản: lõi `LocalDataMigrator` (lát M1, chỉ nội bộ)

> Nhánh: `feat/local-migration-core` · Ngày: 2026-12-24 · PR: Q176 · Lát M1 của `docs/MIGRATION-DESIGN.md` mục 6 (phương án A, đã chốt)

## Trả lời câu hỏi 6: đăng xuất có xóa DB không?
**Không.** Không có mã nào xóa tệp DB khi đăng xuất hay đổi tài khoản (DB tách theo `uid`, người sau không thấy dữ liệu người trước nhưng tệp vẫn nằm trên đĩa). Chuỗi "Dữ liệu trên máy sẽ được xóa" ở màn đăng xuất là **sai**, không có mất dữ liệu. Đã sửa chuỗi cho khớp ở PR `fix/logout-keeps-local-data` (tách riêng, theo ticket). Hệ quả cho M1: DB `local` luôn còn, nên có gì để đưa.

## Thay đổi (không đổi giao diện)
- `lib/data/migration/local_data_migrator.dart`: `LocalDataMigrator(source, target, uid, outbox, isLocked, store)` với `run()` và `shouldPrompt()`.
  - Đọc DB `local`, ghi vào DB tài khoản qua DAO + `OutboxRecorder` đúng như repository (bản ghi vào Drift **và** hàng đợi; đồng bộ tắt thì chờ trong outbox). Không ghi thẳng Firestore, không đổi Rules.
  - **Giữ mã** (liên kết ghi chú–thư mục–thẻ–sự kiện–việc không phải ánh xạ lại); revision bắt đầu lại từ 1, thao tác tạo có `baseRevision` 0 vì máy chủ chưa có.
  - Đổi tác giả `local` → `uid` ở ghi chú, mẫu, việc (người được giao), người tham gia sự kiện.
  - **Bỏ ghi chú khóa** (ở lại `local`, trả `lockedNoteIds`; liên kết sự kiện–ghi chú và đính kèm của chúng cũng bỏ), **bỏ ghi chú trong thùng rác** (đếm), **bỏ bản hỏng** (`broken`, không chặn lượt).
  - **Theo lô** (`batchSize`, mỗi lô một giao dịch, `onBatch` báo tiến độ); **idempotent**: bản đã có ở tài khoản bỏ qua, không ghi đè; ngắt giữa chừng rồi chạy lại đủ, không trùng.
  - Tệp đính kèm: sao bản ghi + đường dẫn tệp cục bộ, **không xếp thao tác gửi** (chưa có Storage).
  - DB `local` không bị sửa hay xóa.
- `lib/data/migration/local_migration_store.dart`: dấu xử lý (một dấu cho cả máy) lưu trong SharedPreferences: **băm** của uid (không lưu uid thô), trạng thái đang dở/xong, "dáng" của `local` lúc đó (số bản ghi + mốc sửa mới nhất). `shouldPrompt()`: chỉ hỏi khi `local` có dữ liệu và (chưa xử lý, hoặc đã xử lý cho CHÍNH tài khoản này mà có bản ghi mới); đã xử lý cho tài khoản khác thì không hỏi.
- Thêm `crypto` (đã là phụ thuộc gián tiếp, nay khai báo trực tiếp) để băm.

## Khác với ghi chú trong quyết định chủ dự án (cần Tech Lead xác nhận)
Quyết định câu 3 của chủ dự án: ghi chú khóa **sao sang** tài khoản dạng "chỉ ở máy này". Ticket Q176 lại ghi "ghi chú khóa không sang". Tôi làm theo **ticket** (không sang, báo trong kết quả) vì nó an toàn hơn và `FirestoreRemoteGateway` đã loại ghi chú khóa khỏi đồng bộ; việc sao sang cục bộ là một thay đổi nhỏ có thể thêm ở M2/M3 nếu chốt. Tương tự thùng rác: không sang.

## Ảnh chụp (màn không đổi)
Không có giao diện mới ở lát này; ảnh là danh sách ghi chú để chứng minh giao diện không đổi.

| Sáng (golden) | Tối (Simulator) |
|---|---|
| ![](screenshots/notes-list-light-golden.png) | ![](screenshots/notes-list-dark-simulator.png) |

## Kiểm thử
`test/data/migration/local_data_migrator_test.dart` (18 ca): đủ mọi loại giữ mã và liên kết, nguồn nguyên vẹn; mọi bản ghi vào outbox, đính kèm không có thao tác; revision/baseRevision; đổi tác giả; ghi chú khóa và thùng rác; bản hỏng; chạy hai lần; không ghi đè bản đã sửa; ngắt giữa chừng rồi tiếp; lô và tiến độ; DB rỗng; hỏi/không hỏi lại; hai tài khoản lần lượt; uid chỉ lưu dạng băm; kho prefs. Coverage dòng mới 96,8%.
