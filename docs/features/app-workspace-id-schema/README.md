# Lược đồ DB: cột `workspace_id` (Drift v15), chỉ nội bộ

> Nhánh: `feat/app-workspace-id-schema` · Ngày: 2026-12-24 · PR: Q175 · Lát A1 của `docs/R3-DESIGN.md` mục 6.3 (cách a)

## Thay đổi
- **Không đổi giao diện và hành vi.** App vẫn chỉ dùng không gian cá nhân `p_<uid>` (`p_local` khi chưa đăng nhập).
- Migration v14 → v15: thêm `workspace_id` cho `folders`, `tags`, `notes`, `templates`, `events`, `tasks`, `outbox`, `sync_cursors`, `sync_deferred`. Mọi hàng cũ nhận giá trị `AppDatabase.workspaceId` của DB đó. Bảng con (`note_blocks`, `note_tags`, `event_notes`, `note_attachments`) đi theo cha qua khóa ngoài; `members`, `sync_log` không đổi.
- Khóa chính con trỏ kéo là `(workspace_id, entity)`, hàng trì hoãn là `(workspace_id, entity, doc_id)`; tên thẻ duy nhất theo từng không gian (trước là toàn DB). Id bản ghi vẫn là khóa chính toàn DB (UUID), nên một id không thể nằm ở hai không gian; `NotesDao.upsert` ném lỗi thay vì âm thầm ghi đè hàng của không gian khác.
- `AppDatabase(executor, {workspaceId})` (mặc định `p_local`); `appDatabaseProvider` truyền `p_<uid>`. Mọi DAO và các truy vấn trực tiếp ở `PullEngine`, `ConflictResolver`, kho thư mục/mẫu lọc và ghi theo `workspaceId`. Hàng đợi chỉ trả thao tác của không gian đang chọn.
- Chưa lọc: `readLocalStorageUsage` (đếm dung lượng cả máy, cố ý gộp mọi không gian); các truy vấn theo `op_id`/id duy nhất toàn DB.

## Ảnh chụp (màn không đổi)
Danh sách ghi chú sau khi nâng cấp DB thật trong Simulator iPhone 17 Pro (dev, tối): dữ liệu và trạng thái "Synced" còn nguyên. Ảnh sáng lấy từ ảnh golden của repo (bản app vẫn đang ép nền tối nên không chụp được sáng trên Simulator).

| Sáng (golden) | Tối (Simulator, sau nâng cấp) |
|---|---|
| ![](screenshots/notes-list-light-golden.png) | ![](screenshots/notes-list-dark-simulator.png) |

## Kiểm thử
- `test/data/db/migration_v15_test.dart`: dựng DB v14 thật bằng schema sinh từ `drift_schemas`, có dữ liệu ở mọi bảng; sau nâng cấp mọi hàng về `p_<uid>`, không mất hàng, `seq` outbox giữ nguyên, khóa chính/duy nhất mới, DB tạo mới và DB nâng cấp cùng cột.
- `test/data/db/workspace_scope_test.dart`: hai không gian trên một tệp không thấy/không sửa/không xóa dữ liệu của nhau ở mọi DAO.
- Test cũ không đổi kỳ vọng, trừ 4 chỗ bắt buộc (commit `test(fix)`): hai `INSERT` thô cần `workspace_id`, hai tập cột kỳ vọng của bảng con trỏ/trì hoãn.
- Kiểm thật: nâng cấp DB đang dùng trên Simulator lên v15, 2 ghi chú, con trỏ kéo đều thành `p_<uid>`, app vẫn "Synced".
