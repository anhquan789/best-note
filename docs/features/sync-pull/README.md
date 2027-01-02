# Kéo dữ liệu về theo con trỏ (pull)

> Nhánh: `feat/sync-pull` · Ngày: 2026-12-17 · PR: (xem PR) · Q159 = lát 5 của `docs/SYNC-DESIGN.md` §3.1

## Mục tiêu
Máy thứ hai (hoặc máy mới) nhận được dữ liệu máy kia đã đẩy: kéo `folders` rồi `notes` từ `workspaces/p_<uid>` về Drift theo con trỏ, an toàn khi mất mạng và không bao giờ ghi đè việc đang chờ gửi. **Chưa nối vào app** và **không có giao diện mới**: ảnh là kết quả thật của bộ test.

## Cách hoạt động
- **Con trỏ:** bảng Drift mới `sync_cursors(entity, updated_at_us, doc_id)` (lược đồ **v13**, có bước `from12To13`, file `drift_schema_v13.json`, test migration). `(updatedAt, mã tài liệu)` của tài liệu cuối đã áp dụng; micro giây để không lệch giờ máy chủ.
- **Phân trang:** `DocStore.pageByUpdated` (sắp `(updatedAt, mã)`, sau hẳn con trỏ, 200/trang). **Mỗi trang một giao dịch Drift gồm cả việc lưu con trỏ**: giao diện không thấy nửa trang; mất mạng giữa trang → `RemoteUnavailable`, lần sau tiếp tục ngay sau trang cuối đã xong (không đọc lại).
- **Áp dụng một tài liệu:** bản ghi cục bộ **còn bất kỳ thao tác nào trong outbox** (chờ/xung đột/bị từ chối) → giữ nguyên, để đẩy lên và để CAS quyết (xung đột đi đường gộp có sẵn). Còn lại → ghi đè bằng bản từ xa; `revision` lấy từ xa; `purged` (tombstone) → xóa hẳn bản cục bộ; cùng `revision` → bỏ qua (tiếng vọng của chính mình vô hại). Ghim giữ riêng từng máy. Ghi chú loại khỏi đồng bộ (khóa) không bao giờ bị ghi đè. Thư mục/thẻ chưa có ở máy này không làm hỏng khóa ngoài (về "không thư mục", bỏ thẻ lạ). Tài liệu hỏng được bỏ qua và đếm, không làm hỏng cả trang.
- **Thứ tự:** thư mục trước ghi chú. Thẻ, sự kiện, việc kéo ở lát sau.
- **Quyết định Rules (làm trước theo Q159):** ghi chú **chỉ được xóa cứng khi đã là tombstone** (`purged`); ghi chú còn sống không xóa cứng được nữa (trước đó editor xóa cứng được, làm hỏng việc máy khác nhận ra "đã xóa"). Tombstone vẫn dọn được (phục vụ dọn sau 90 ngày ở máy khách). Ô `notes.delete` của ma trận thành `none` (ma trận kiểm trên tài liệu còn sống); test ở `notes-cas.test.mjs`.
- **Lỗi tìm ra khi viết ca kéo về:** `create` đã gộp với thao tác thùng rác (Q155) bị mặc định `trashedAt: null` ghi đè → đã sửa và có test ở hợp đồng cổng.
- **Trình lắng nghe thời gian thực** (`snapshots()` trên `where updatedAt > cursor`) là lớp plugin cắm vào cùng đường áp dụng; làm cùng lớp `cloud_firestore` ở lát nối app (chưa có ở đây).

## Ảnh chụp
![Kết quả test (sáng)](screenshots/pull-tests-light.png)
![Kết quả test (tối)](screenshots/pull-tests-dark.png)

## Kiểm thử
- `app/test/data/sync/pull_engine_test.dart` (19 ca: kéo lần đầu, thùng rác, lần hai rỗng, theo con trỏ, phân trang, mất mạng giữa trang, tài liệu hỏng, không ghi đè việc chờ/xung đột, tombstone, thư mục xóa, tiếng vọng, ghim, khóa, khóa ngoài, hội tụ hai DB, 5.000 ghi chú) và `emulator_pull_test.dart` (hai `AppDatabase` + Emulator hội tụ, phân trang 2/trang, xung đột thật).
- `migration_v13_test.dart`, hợp đồng `DocStore.pageByUpdated` (bộ nhớ + Emulator), `notes-cas.test.mjs` (xóa cứng chỉ tombstone).
- **Đo:** kéo lần đầu 5.000 ghi chú = **25 trang, ≈2,5 s** trên bộ nhớ (máy dev, gồm giao dịch Drift mỗi trang); ngân sách trong test 30 s cho CI chậm. Đo trên Emulator/mạng thật **chưa làm**.

## Ghi chú / việc còn lại
- **Chưa kiểm:** Firestore thật (**CHỜ CHỦ DỰ ÁN** deploy Rules, nay thêm quy tắc xóa tombstone); lớp plugin `cloud_firestore` (truy vấn `orderBy(updatedAt).orderBy(documentId).startAfter`); trình lắng nghe; hiện tiến độ ở màn trạng thái; chạy trên thiết bị.
- Đổi tài khoản trên cùng máy: DB đã tách theo `uid` (lát 0) nên con trỏ cũng riêng; `SyncCursorsDao.clear()` sẵn cho "đặt lại đồng bộ".
