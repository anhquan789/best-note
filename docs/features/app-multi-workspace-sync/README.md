# Đồng bộ nhiều không gian chung (lát A2 của R3-DESIGN, không đổi giao diện)

> Nhánh: `feat/app-multi-workspace-sync` · Ngày: 2026-12-24 · PR: Q181 · Phụ thuộc: A1 (#518, `workspace_id`), R1 (#523, Rules `memberships`)

## Thay đổi
- `lib/data/sync/workspace_hub.dart`: `WorkspaceSyncHub.syncAll()` chạy trong mỗi lượt đồng bộ của bộ điều phối (sau lượt `p_<uid>` hiện có).
  - Danh sách không gian chung = `users/{uid}/memberships` (chỉ chính chủ đọc, Functions ghi). `p_<uid>` bị bỏ qua: do luồng cũ lo.
  - Mỗi không gian có **khung nhìn DB** riêng `AppDatabase.view(base, wid)`: cùng tệp/kết nối, DAO lọc theo `workspace_id`; outbox và con trỏ tách theo không gian. Đóng khung nhìn không đóng kết nối chung.
  - Mỗi không gian một `FirestoreRemoteGateway(workspaceIdOverride)`, một `SyncEngine` (đẩy) và một `PullEngine` (kéo). Lỗi một không gian được cô lập (không chặn các không gian khác), ghi trong `WorkspaceSyncReport.failed`.
  - **Mất quyền**: xóa dữ liệu không gian đó trên máy (`AppDatabase.purgeWorkspace`: ghi chú và con, thư mục, thẻ, mẫu, sự kiện, việc, outbox chưa gửi, con trỏ, hàng trì hoãn) CHỈ khi đọc được danh sách `memberships` VÀ không gian vắng mặt VÀ máy chủ xác nhận không còn là thành viên (`members/{uid}` không có hoặc bị từ chối). Chỉ mục lỗi thời hoặc lỗi mạng thì **giữ dữ liệu**. `p_*` (kể cả `p_local`, `p_<mã khác>`) không bao giờ bị xóa ở đây.
  - Ghi chú khóa vẫn không bao giờ lên máy chủ (cùng `isSyncExcluded`).
- `FirestoreRemoteGateway` và `PullEngine`: thêm tham số tùy chọn `workspaceIdOverride` (mặc định `p_<uid>`, hành vi cũ không đổi).
- `sync_providers.dart`: `_pullAll` gọi hub sau khi kéo `p_<uid>`; có thay đổi thì báo danh sách làm mới (`localWriteTickProvider`).
- **Chưa có** (lát sau): giao diện chọn không gian, tạo/mời thật (A3, A4). Hiện ứng dụng vẫn chỉ HIỂN THỊ dữ liệu `p_<uid>`; dữ liệu không gian chung được kéo/đẩy ở nền vào khung nhìn riêng.

## Ảnh chụp (màn không đổi)
![](screenshots/notes-list-light-golden.png)

## Kiểm thử
- `test/data/sync/workspace_hub_test.dart` (10 ca, kho trong bộ nhớ): kéo, đẩy, hai máy, ghi chú khóa, mất quyền xóa đúng không gian, chỉ mục lỗi thời không xóa, lỗi mạng không xóa, lỗi một không gian không chặn không gian khác, `p_local`/`p_<mã khác>` an toàn.
- `test/data/sync/workspace_hub_wiring_test.dart`: bộ điều phối thật gọi hub; mất quyền xóa dữ liệu, `p_<uid>` nguyên vẹn, báo làm mới.
- `test/data/firebase/workspace_hub_emulator_test.dart` (Emulator + Rules thật): chủ ghi, biên tập kéo/ghi, người xem kéo nhưng ghi bị từ chối (`rejected`), bị đuổi thì dữ liệu máy biến mất.
