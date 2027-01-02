# Đa ngôn ngữ cho Gói, Thông báo và Chia sẻ (Q49, lát 1/2)

> Nhánh: `feat/i18n-settings-share` · Ngày: 2026-12-07 · PR: xem PR của nhánh này

Hàng đợi Q49, WP-18 lát 3. **PR này làm phần đầu**: Gói, Thông báo, Chia sẻ/Liên kết và nội dung thông báo hệ thống. **Phần Cài đặt còn lại (khoảng 1.000 chuỗi trong `app/lib/features/settings/**`, gồm tám lớp `*Strings`) làm ở PR sau của cùng Q49** để mỗi PR đủ nhỏ để rà soát; Q49 chưa hoàn tất sau PR này.

Màn hình: SCR-PLAN-CURRENT, SCR-PLAN-UPGRADE, SCR-PLAN-LIMIT, SCR-NOTIF-LIST, SCR-SHARE-NOTE (bảng chia sẻ ghi chú), SCR-SHARE-EVENT, SCR-SHARE-INVITE, SCR-LINK-OPEN, SCR-LINK-PREVIEW.

## Mục tiêu
Chuyển chữ của nhóm này từ các lớp `PlanStrings`, `NotificationsStrings`, `ShareStrings`, `LinkShareStrings` sang ARB vi/en/ja, không đổi hành vi (tiếng Việt giữ nguyên); thông báo hệ thống (nhắc việc, câu bảo vệ trong hộp thông báo) theo ngôn ngữ đang chọn.

## Cách hoạt động
- Thêm khoảng 225 khóa vào `app/lib/l10n/app_{vi,en,ja}.arb` (tiền tố `plan*`, `notif*`, `share*`, `linkShare*`, `inbox*`, `reminder*`, `roleName*`); bốn lớp chuỗi cũ đã xóa, widget dùng `context.l10n.<khóa>`.
- Phần chọn theo giá trị nằm trong `PlansL10n` (`features/plans/plans_l10n.dart`: tên giới hạn, tên gói, "giữ N ngày/năm"); tên vai trò trong `RoleL10n` (`l10n/role_l10n.dart`, dùng được cho các nhóm sau).
- **Thông báo hệ thống** (lớp dữ liệu, không có `BuildContext`): `displayText(item, l10n)`, `reminderLabel(phút, l10n)`, `planAllReminders(..., l10n:)`, `ReminderCoordinator.sync(..., l10n:)` nhận `AppLocalizations?`; không truyền thì tiếng Việt (`viLocalizations()`). `reminderAutoSyncProvider` truyền ngôn ngữ đang chọn và **theo dõi `localeProvider`**, nên đổi ngôn ngữ thì lịch nhắc được lập lại với nội dung mới. Hằng `lockedReminderTitle` bị bỏ, thay bằng khóa `reminderLockedTitle`.
- Số nhiều tiếng Anh dùng ICU `plural` (ví dụ 1 day / 2 days); vi và ja không đổi theo số.
- Trong hộp thoại dùng `ctx.l10n` của chính hộp thoại.
- Phát hiện khi chụp ảnh: màn Thông báo từng hiện câu bảo vệ bằng tiếng Việt khi chọn ja vì `displayText` không nhận ngôn ngữ; đã sửa và có test chặn lại. Tên vai trò ở màn mời cũng đã được dịch.

## Ảnh chụp
Tiếng Nhật (`ja`), iPhone 17 Pro, sáng và tối. Tên không gian, tiêu đề thông báo mẫu là dữ liệu giả của bản dev nên vẫn là tiếng Việt.
![Gói (ja, sáng)](screenshots/plan-ja-light.png)
![Gói (ja, tối)](screenshots/plan-ja-dark.png)
![Mời qua liên kết (ja, sáng)](screenshots/invite-link-ja-light.png)
![Mời qua liên kết (ja, tối)](screenshots/invite-link-ja-dark.png)
![Thông báo (ja, sáng)](screenshots/notifications-ja-light.png)
![Thông báo (ja, tối)](screenshots/notifications-ja-dark.png)

## Kiểm thử
- `features_no_hardcoded_strings_test.dart`: quét thêm `features/plans`, `notifications`, `links` và các tệp chia sẻ dùng chung, `inbox.dart`, `event_reminders.dart`, `reminder_coordinator.dart`; kiểm bốn lớp chuỗi cũ không còn tồn tại.
- `arb_completeness_test.dart` (có sẵn) phủ các khóa mới: đủ vi/en/ja, cùng tham số.
- `system_text_l10n_test.dart`: câu bảo vệ trong hộp thông báo, tiêu đề nhắc việc ghi chú khóa và nhãn thời điểm nhắc đổi theo ngôn ngữ; mặc định vẫn là tiếng Việt.
- `share_plans_ja_test.dart`: hàm chọn chuỗi ba ngôn ngữ; Gói/Thông báo/Mời bằng ja/en; **ja ở 7 màn** (Gói, nâng cấp, chạm giới hạn, Thông báo, mở liên kết mời, mở liên kết sự kiện, mời qua liên kết) và bảng chia sẻ ghi chú **không tràn ở chữ 200%, sáng và tối**.
- Các test cũ (`notifications_page_test`, `share_links_ui_test`, `locked_note_content_test`) cập nhật theo khóa ARB.

## Ghi chú / việc còn lại
- Q49 còn lại: các lớp `Settings*Strings`, `PrefsStrings`, `ReachStrings`, `SecurityStrings`, `EditSimStrings`, `settings_catalog.dart`... (PR sau). Chưa chuyển: Quyền riêng tư, Đồng bộ, màn Soạn thảo và `WorkspaceRole.label/description` ở các màn Thành viên.
- Bản dịch en/ja là bản nháp của dự án, cần người bản ngữ rà lại trước khi phát hành.
