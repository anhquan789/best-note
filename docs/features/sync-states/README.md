# Trạng thái kết nối: ngoại tuyến, cần mạng, khung chờ mở app

> Nhánh: `feat/sync-states` · Ngày: 2026-12-05 · Gói WP-12 (Q29) · PR: sẽ ghi sau khi mở

## Mục tiêu
Người dùng luôn biết app đang ở trạng thái mạng nào và việc mình làm có cần mạng không:
- **SCR-SYNC-OFFLINE** — biểu ngữ kết nối dùng chung (ngoại tuyến cam, "đã có mạng — đang cập nhật" xanh dương) và khối "chưa có dữ liệu, cần mạng".
- **SCR-SYNC-NEEDNET** — bảng "Cần mạng để …" khi một thao tác không làm ngoại tuyến được; thao tác **chưa được thực hiện hay ghi nhận**.
- **SCR-SYNC-LOADING** — khung chờ khi mở app lần đầu (chưa có dữ liệu trên máy); đã có dữ liệu đã lưu thì hiện ngay, mạng cập nhật sau.

Ngoại tuyến vẫn đọc và sửa bình thường; chỉ các thao tác ở nhóm "cần mạng" bị chặn.

## Cách hoạt động
- **Logic thuần** `app/lib/data/sync/connectivity_states.dart`:
  - `offlineActions`: 7 thao tác cần mạng (tạo/xóa không gian, mời thành viên, liên kết mời, tìm trong dữ liệu chưa tải, Lịch Google, xóa tài khoản) và 5 thao tác làm ngay (đọc, sửa, sự kiện, bình luận, khôi phục thùng rác).
  - `gateAction(action, role, offline:)`: **thiếu quyền thì báo quyền trước** (không báo về mạng); đủ quyền mà cần mạng và đang ngoại tuyến thì `needsNetwork`; còn lại `allowed`.
  - `loadPhase(...)`: `firstLaunch` / `cachedUpdating` / `cachedOffline` / `ready` / `error`; `bannerKind(offline:, syncing:)`: `none` / `offline` / `updating`.
- **Thành phần dùng chung** (`app/lib/core/widgets/`): `ConnectivityBanner` (nút "Chi tiết" cao ≥ 44), `showNeedNetworkSheet` ("Đã hiểu" đóng; "Thử lại" đóng rồi chạy lại thao tác), `OfflineNoData`, `AppOpenSkeleton` (khung xương, chờ quá 1,2 giây thì thêm lời giải thích "Lần đầu mở…"). `NotesSkeleton` có thêm tham số `caption` để lần đầu mở không nói "đang hiện dữ liệu đã lưu".
- **Màn Ghi chú** dùng `ConnectivityBanner` thay biểu ngữ riêng cũ (đã xóa `OfflineBanner`), bấm "Chi tiết" mở `/notes/sync`; trạng thái đang tải dùng `AppOpenSkeleton`.
- **Cài đặt › Dữ liệu và ngoại tuyến › Cần mạng hay không?** (`/settings/offline-actions`, tìm được bằng ô tìm cài đặt): chạm từng dòng để xem app báo gì với quyền và trạng thái mạng hiện tại. Dùng cho người dùng và cho kiểm thử bằng mắt.

## Ảnh chụp (iPhone 17 Pro, bản debug với dữ liệu giả)
| | Sáng | Tối |
|---|---|---|
| Ghi chú — ngoại tuyến | ![](screenshots/notes-offline-light.png) | ![](screenshots/notes-offline-dark.png) |
| Ghi chú — đã có mạng, đang cập nhật | ![](screenshots/notes-updating-light.png) | ![](screenshots/notes-updating-dark.png) |
| Cần mạng hay không? | ![](screenshots/help-offline-light.png) | ![](screenshots/help-offline-dark.png) |
| Bảng "Cần mạng để …" | ![](screenshots/neednet-sheet-light.png) | ![](screenshots/neednet-sheet-dark.png) |
| Mở app lần đầu (khung chờ) | ![](screenshots/first-launch-light.png) | ![](screenshots/first-launch-dark.png) |

`OfflineNoData` (khối "chưa có dữ liệu, cần mạng") chưa gắn vào màn nào nên chưa có ảnh chụp trong app; được kiểm bằng test widget.

## Kiểm thử
- `app/test/sync/connectivity_states_test.dart` (viết đỏ trước): danh mục thao tác, `gateAction` (quyền trước mạng), `loadPhase`, `bannerKind`.
- `app/test/sync/connectivity_widgets_test.dart`: biểu ngữ ba kiểu (+ Chi tiết ≥ 44, chữ thay thế), bảng cần mạng (Đã hiểu / Thử lại / không có Thử lại), `OfflineNoData`, `AppOpenSkeleton` (chữ giải thích chỉ hiện sau hạn, hủy an toàn).
- `app/test/settings/offline_actions_page_test.dart`: hai nhóm; ngoại tuyến + cần mạng mở bảng; thiếu quyền chỉ báo quyền; có mạng thì được phép; ngoại tuyến vẫn đọc/sửa được. Dùng `FakeConnectivityService`.
- `app/test/notes/notes_page_test.dart`: biểu ngữ dùng chung + Chi tiết; khung chờ lần đầu và lời giải thích sau hạn.

## Ghi chú / việc còn lại
- Chưa nối bảng "Cần mạng" vào từng thao tác thật (tạo/xóa không gian, mời…): các màn đó thuộc gói khác và sẽ gọi `gateAction` + `showNeedNetworkSheet` khi làm.
- Chưa có màn riêng SYNC-OFFLINE; dùng biểu ngữ dùng chung và `OfflineNoData`.
- Chuỗi tiếng Việt nằm trong `ConnectivityStrings` (chờ i18n).
