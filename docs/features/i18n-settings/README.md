# Đa ngôn ngữ cho Cài đặt, đợt 1 (Q49, phần 2a)

> Nhánh: `feat/i18n-settings` · Ngày: 2026-12-07 · PR: xem PR của nhánh này

Hàng đợi Q49, WP-18 lát 3. Phần Gói/Thông báo/Chia sẻ đã merge (#201). **PR này là đợt 1 của phần Cài đặt**; còn đợt 2 (ghi rõ bên dưới), nên Q49 chưa hoàn tất sau PR này.

Màn hình: SCR-SET-HOME (Cài đặt), Giao diện, Ngôn ngữ và khu vực, Cỡ chữ và trợ năng, Quyền riêng tư (dữ liệu sử dụng), Thông báo, Đồng bộ, Cài đặt lịch, Dung lượng, Tài khoản và đăng nhập, Khóa ứng dụng, Giới thiệu, Có gì mới, Thiết lập (SCR-SET-SETUP), SCR-SET-REACH (tầm với ngón cái), SCR-EDIT-IME, SCR-EDIT-OFFLINE (thử gộp).

## Mục tiêu
Chuyển chữ của ba lớp `SettingsStrings`, `ReachStrings`, `EditSimStrings` (khoảng 250 khóa) sang ARB vi/en/ja, không đổi hành vi (tiếng Việt giữ nguyên).

## Cách hoạt động
- Thêm 254 khóa vào `app/lib/l10n/app_{vi,en,ja}.arb` (tiền tố `settings*`, `settingsReach*`, `editSim*`); ba lớp cũ đã xóa, các màn dùng `context.l10n.<khóa>`.
- Phần ghép/chọn theo giá trị nằm trong `SettingsL10n` (`features/settings/settings_l10n.dart`): thời lượng mặc định, dòng lịch sử lựa chọn, danh sách giới hạn của khóa ứng dụng, tầm với (dấu thập phân theo ngôn ngữ), tên vùng, số khối tự gộp. `reachCount` ("3/8") không phụ thuộc ngôn ngữ.
- Dữ liệu tĩnh cần ngôn ngữ (danh sách loại thông báo ở màn Thông báo, nhãn tuần/giờ ở màn Khu vực) đổi từ `static const` sang hàm nhận `AppLocalizations`.
- Ngoại lệ có chủ đích, ghi kèm lý do trong test quét: tên ngôn ngữ viết bằng chính ngôn ngữ đó (Tiếng Việt, English, 日本語) và nội dung ghi chú mẫu của màn thử gộp.

## Ảnh chụp
Tiếng Nhật (`ja`), iPhone 17 Pro, sáng và tối. Danh mục cài đặt bên dưới (Tài khoản, Hồ sơ…) và thanh điều hướng dưới còn tiếng Việt vì thuộc đợt 2 và Q56.
![Cài đặt (ja, sáng)](screenshots/settings-ja-light.png)
![Cài đặt (ja, tối)](screenshots/settings-ja-dark.png)
![Cỡ chữ (ja, sáng)](screenshots/text-size-ja-light.png)
![Cỡ chữ (ja, tối)](screenshots/text-size-ja-dark.png)

## Kiểm thử
- `features_no_hardcoded_strings_test.dart`: quét 18 màn Cài đặt đã chuyển (trừ ngoại lệ có lý do) và kiểm ba lớp cũ không còn.
- `arb_completeness_test.dart` (có sẵn) phủ khóa mới: đủ vi/en/ja, cùng tham số.
- `settings_ja_test.dart`: hàm ghép/chọn đúng ở ba ngôn ngữ; Cài đặt bằng ja/en; **ja ở 18 màn Cài đặt không tràn ở chữ 200% và giao diện tối**.

## Việc còn lại (đợt 2 của Q49)
`settings_catalog.dart` (danh mục và tìm kiếm cài đặt), các lớp `settings_more_strings`, `settings_more2_strings`, `settings_prefs_strings`, `settings_security_strings`, chuỗi trong `scopes_page`, `release_notes`, `export_page`... Sau đó mở rộng test quét ra toàn `features/settings/**` và bộ dò cho chuỗi nháy kép.
Bản dịch en/ja là bản nháp, cần người bản ngữ rà lại trước khi phát hành.
