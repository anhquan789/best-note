# Thẻ hồ sơ ở đầu Cài đặt

> Nhánh: `feat/settings-profile-card` · Ngày: 2026-12-13 · PR: Q123 · Gói: WP-19 · Màn: `SCR-SET-HOME` (prototype `screens/09-settings-plans/set-home.html`), mục Should #18 của `docs/features/parity-audit-1/README.md`

## Mục tiêu
Đầu màn Cài đặt có thẻ hồ sơ như prototype thay vì dải "Đồng bộ" đơn lẻ: người dùng thấy ngay mình là ai, đang ở không gian nào, gói gì, đồng bộ ra sao, và bấm từng hàng đi tới màn tương ứng.

## Cách hoạt động
Thẻ (`features/settings/settings_profile_card.dart`, khóa `prof-card`) nằm sau hàng "Cài đặt nhanh", chỉ hiện khi đã đăng nhập, gồm:
- **Hồ sơ** (`prof-me`): avatar (`prof-avatar`, dùng `MemberAvatar`), tên, email và **nhãn vai trò** (`RoleChip`: "Chủ sở hữu", "Người chỉnh sửa"…). Bấm mở `/settings/profile`.
- **Không gian làm việc** (`prof-workspace`): tên không gian đang chọn; bấm hàng hoặc nút chuyển (`prof-switch`) mở bảng chọn không gian (`showWorkspaceSwitcher`, như ở danh sách ghi chú).
- **Gói** (`prof-plan`): tên gói hiện tại ("Miễn phí"); bấm mở `/settings/plan`.
- **Đồng bộ** (`prof-sync`): "Đã đồng bộ 14:32" hoặc "Ngoại tuyến · 3 chờ"; bấm mở `/notes/sync` (trước đây dải này chỉ báo "sẽ có ở bước sau", nay thay bằng hàng này nên **không còn dải Đồng bộ riêng** để khỏi trùng).
- **Dữ liệu có sẵn, không nguồn mới**: tên/email lấy từ danh sách thành viên theo `meIdProvider`, vai trò từ `currentRoleProvider`, không gian từ `currentWorkspaceProvider`, gói từ `planProvider` (mặc định Miễn phí khi chưa tải), trạng thái đồng bộ từ `offlineProvider`.
- Nhóm **"Tài khoản"** trong danh sách "Mọi cài đặt" **giữ nguyên** (vẫn có Hồ sơ, Tài khoản và đăng nhập, Khóa ứng dụng, Thiết bị).
- Mỗi hàng có `Semantics` đọc được ("Gói: Miễn phí", "Quân Phạm, quan@example.com, Chủ sở hữu"); dùng token (`d36`, `d52`, `touchLg`…), chuỗi ARB mới vi/en/ja: `settingsProfileWorkspace`, `settingsProfilePlan`, `settingsProfileSwitch`.
- Prototype còn thẻ "Sức khỏe cài đặt 1/5" và nhãn "Đề xuất sau 1.0"; mục này ghi "sau 1.0" nên chưa làm.

## Ảnh chụp
Dựng bằng widget test ở 402×874 (chưa dùng simulator iPhone 17 Pro; dải chéo góc trên là biểu ngữ debug của khung test). Ảnh prototype xem `docs/features/parity-audit-1/screenshots/proto-settings-*.jpg`.

| | Sáng | Tối |
|---|---|---|
| Trước (dải Đồng bộ) | ![](screenshots/truoc-light.png) | ![](screenshots/truoc-dark.png) |
| Sau (thẻ hồ sơ) | ![](screenshots/sau-light.png) | ![](screenshots/sau-dark.png) |

## Kiểm thử
- `app/test/settings/settings_profile_card_test.dart` (13 ca): vai Chủ sở hữu hiện đủ avatar, tên, email, nhãn vai trò, không gian, gói, đồng bộ; vai Người chỉnh sửa; mỗi hàng mở đúng màn (hồ sơ, gói, đồng bộ, bảng chọn không gian qua hàng và nút chuyển); ngoại tuyến; chưa đăng nhập không có thẻ và nhóm "Tài khoản" còn nguyên; Semantics; en/ja; sáng/tối và chữ 200% không tràn.
- `settings_test.dart`: sau khi dựng trang chờ thêm một giây để các bộ hẹn giờ của bản giả (thành viên, gói) chạy xong (đây là thay đổi test cũ duy nhất, lý do: thẻ đọc hai nguồn có độ trễ).

## Ghi chú / việc còn lại
Hàng Hồ sơ chưa có ảnh đại diện thật (dùng chữ cái đầu như phần còn lại của app); thẻ "Sức khỏe cài đặt" chờ sau 1.0.
