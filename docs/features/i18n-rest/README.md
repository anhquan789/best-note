# Đa ngôn ngữ phần còn lại, đợt 1: quản trị không gian, thành viên, sheet giao việc (Q56)

> Nhánh: `feat/i18n-rest` · Ngày: 2026-12-08 · PR: xem PR của nhánh này

Hàng đợi Q56, WP-18 lát 4. Q56 rất lớn (khoảng 1.300 chuỗi trong features, 270 trong `core/widgets`, cộng tầng `data/`), nên làm theo từng đợt, mỗi đợt một PR. **PR này là đợt 1; Q56 chưa hoàn tất.**

Màn hình: SCR-MEMBERS (Thành viên), SCR-WS-SETTINGS, SCR-WS-ROLES, SCR-WS-MEMBER-DETAIL, bộ chuyển không gian, sheet đổi vai trò, sheet giao việc (DAY-ASSIGN), các sheet dùng chung.

## Mục tiêu
Chuyển chữ của `WsAdminStrings`, `MembersStrings`, `SheetStrings` (khoảng 140 khóa) sang ARB vi/en/ja, không đổi hành vi (tiếng Việt giữ nguyên).

## Cách hoạt động
- Thêm 138 khóa vào `app/lib/l10n/app_{vi,en,ja}.arb` (`wsAdmin*`, `membersPage*`, `sheet*`); ba lớp cũ đã xóa, widget dùng `context.l10n.<khóa>`.
- Phần chọn/ghép theo giá trị nằm trong `AdminL10n` (`app/lib/l10n/admin_l10n.dart`): lý do lỗi của 13 trạng thái `WorkspaceAdminError`, "N chưa đọc" (từ 100 hiện "99+"), "Gửi 5 phút trước/hôm qua"... Số nhiều tiếng Anh dùng ICU `plural`.
- Kiểm trong ảnh: các chữ thuộc đợt này đã là tiếng Nhật.

## Ảnh chụp
Tiếng Nhật (`ja`), iPhone 17 Pro, sáng và tối. **Tên và mô tả vai trò (Chủ sở hữu, Quản trị viên, Người chỉnh sửa…) còn tiếng Việt vì nằm ở `WorkspaceRole.label/description` (tầng `core/models`), thuộc đợt sau của Q56** ("nhãn vai trò" trong hàng đợi); tên người, email là dữ liệu mẫu.
![Thành viên (ja, sáng)](screenshots/members-ja-light.png)
![Thành viên (ja, tối)](screenshots/members-ja-dark.png)
![Cài đặt không gian (ja, sáng)](screenshots/workspace-ja-light.png)
![Cài đặt không gian (ja, tối)](screenshots/workspace-ja-dark.png)

## Kiểm thử
- `features_no_hardcoded_strings_test.dart`: quét thêm các tệp đã chuyển (`role_sheet`, `workspace_switcher_sheet`, `member_widgets`, `sheet_parts`, `assign_task_sheet`, `members_page`, `ws_roles_page`, `ws_settings_page`, `ws_member_detail_page`) và kiểm ba lớp cũ không còn.
- `admin_ja_test.dart`: hàm chọn/ghép (thời gian gửi, chưa đọc, 13 lỗi quản trị đều có chữ ở ba ngôn ngữ), Thành viên bằng ja, **ja ở 3 màn (Thành viên, Vai trò, Cài đặt không gian) không tràn ở chữ 200% và giao diện tối**.
- `arb_completeness_test` (có sẵn) phủ khóa mới; `ws_admin_pages_test` cập nhật theo ARB.

## Việc còn lại của Q56
`WsDangerStrings` (chuyển quyền/xóa/rời không gian) và `workspace/` (tạo, tham gia); `series_strings`, `notif_flow_strings`, `connectivity_strings`; nhãn vai trò (`WorkspaceRole.label/description`, quyền theo vai trò); `editor` (~400 chuỗi), `auth`, `sync`, `gcal`, `privacy`, `comments`, `attachments`, `tags`, `folders`, `trash`, `search`; tầng `data/` (nhãn lý do lỗi); thanh điều hướng dưới; `repeat_text.dart`. Bản dịch en/ja là bản nháp, cần người bản ngữ rà lại trước khi phát hành.
