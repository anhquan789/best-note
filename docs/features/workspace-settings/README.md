# Không gian làm việc: cài đặt, vai trò, chi tiết thành viên, chuyển nhanh

> Nhánh: `feat/workspace-settings` · Ngày: 2026-12-05 · Gói WP-13 lát 1 (Q30) · PR: sẽ ghi sau khi mở

## Mục tiêu
Chủ sở hữu/quản trị viên quản lý không gian; mọi người xem được ai làm được gì và chuyển nhanh giữa các không gian.
Màn: `SCR-WS-SETTINGS`, `SCR-WS-ROLES`, `SCR-WS-MEMBER-DETAIL`, `SCR-WS-SWITCHER`.

## Cách hoạt động
- **Logic thuần** `app/lib/data/workspace/workspace_policy.dart`:
  - `permRows`/`permCell`: ma trận Có / Có điều kiện / Không. Mỗi dòng có `capability` đều được test đối chiếu với `firebase/permissions.json` (nguồn duy nhất, không lặp lại); chuyển quyền và xóa không gian là việc chỉ chủ sở hữu (không có trong JSON, chỉ Cloud Functions làm).
  - `canEditWorkspaceInfo` (owner/admin), `canTransferOwnership`/`canDeleteWorkspace` (owner), `hasNoOwner`, `canRemoveMember` (không xóa chủ sở hữu kể cả chủ cuối, không tự xóa mình, admin chỉ xóa editor/commenter/viewer).
  - Chuyển nhanh: `WorkspaceSummary`, `switcherState`, `switchable`, `removedFrom`, `totalUnreadElsewhere`.
  - Đổi vai trò dùng lại `canAssign`/`canChangeRole` đã có: không đặt hay hạ chủ sở hữu, không tự đổi vai trò mình.
- **Dữ liệu**: `WorkspaceAdminRepository` (bản giả cho debug/test; release trả "chưa khả dụng"), `workspacesProvider` (đổi tên/màu: kiểm quyền, mạng, tên rỗng/quá 60 ký tự; lỗi lưu giữ tên cũ; chuyển không gian không vào được nơi bị gỡ), `MembersRepository.remove` (bản giả + Drift ghi outbox xóa), `MembersNotifier.remove` (hoàn lại khi lỗi).
- **UI** (`features/workspace_admin/`, phần dùng chung ở `core/widgets/`):
  - Cài đặt không gian `/settings/workspace` (mở từ Cài đặt › Không gian làm việc): tên + màu, lối vào Thành viên / Vai trò và quyền, khu Quyền sở hữu (chuyển quyền, xóa: chỉ owner, "sẽ có ở bước sau"), lỗi "không có chủ sở hữu".
  - Vai trò và quyền `/settings/members/roles` (từ biểu tượng khiên ở Thành viên): chọn vai trò, mỗi dòng Có/Có điều kiện/Không, chạm dòng có điều kiện để xem điều kiện.
  - Chi tiết thành viên `/settings/members/:id` (chạm một dòng ở Thành viên): đổi vai trò (bảng chọn + hoàn tác), xóa có xác nhận; cần mạng.
  - Chuyển nhanh: chạm tên không gian ở thanh trên màn Ghi chú hoặc ở Cài đặt không gian; số chưa đọc, trạng thái một không gian, nơi đã bị gỡ, ngoại tuyến vẫn chuyển được.
- Dời `member_widgets`, `role_sheet`, `members_strings` và khung `SubpageScaffold` lên `core/widgets` để tránh import chéo giữa các feature.

## Ảnh chụp (iPhone 17 Pro, bản debug với dữ liệu giả, vai trò Chủ sở hữu)
| | Sáng | Tối |
|---|---|---|
| Cài đặt không gian | ![](screenshots/settings-light.png) | ![](screenshots/settings-dark.png) |
| Vai trò và quyền (chọn Quản trị viên) | ![](screenshots/roles-light.png) | ![](screenshots/roles-dark.png) |
| Chi tiết thành viên | ![](screenshots/member-light.png) | ![](screenshots/member-dark.png) |
| Chuyển nhanh | ![](screenshots/switcher-light.png) | ![](screenshots/switcher-dark.png) |

## Kiểm thử
- `test/workspace/workspace_policy_test.dart` (đỏ trước): ma trận khớp `permissions.json`, vai trò cao đủ quyền vai trò thấp, quyền thao tác, xóa thành viên, chuyển nhanh.
- `test/workspace/members_remove_test.dart`, `workspace_admin_test.dart`: xóa thành viên (bản giả, Drift + outbox, hoàn lại), đổi tên/màu, chuyển không gian, release "chưa khả dụng".
- `test/workspace/ws_admin_pages_test.dart`: bốn màn (quyền theo vai trò, ngoại tuyến, xác nhận xóa, hoàn tác đổi vai trò, chữ 200%); `test/notes/notes_page_test.dart`: mở chuyển nhanh từ thanh Ghi chú.

## Ghi chú / việc còn lại
- Chưa làm: liên kết mời (`SCR-WS-INVITE-LINKS`), chuyển quyền, rời, xóa không gian (`SCR-WS-LEAVE/DELETE/TRANSFER-CONFIRM`), `SCR-SET-WSADMIN`: các hàng đã có nhưng báo "sẽ có ở bước sau".
- Bản thật chờ Firebase; vai trò và tên đổi qua bản giả. Chuỗi tiếng Việt cứng (chờ i18n).
