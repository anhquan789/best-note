# Đa ngôn ngữ cho Cài đặt, đợt 2a: danh mục và ba màn (Q49, phần 2b)

> Nhánh: `feat/i18n-settings-rest` · Ngày: 2026-12-07 · PR: xem PR của nhánh này

Hàng đợi Q49, WP-18 lát 3. Sau #201 (Gói/Thông báo/Chia sẻ) và #203 (Cài đặt đợt 1), PR này chuyển **danh mục cài đặt ở màn Cài đặt (SCR-SET-HOME) và ba màn**: Bố cục và xoay màn hình, Tải sẵn để dùng ngoại tuyến, Phạm vi cài đặt. **Q49 vẫn chưa xong**: còn ba lớp chuỗi (xem cuối).

## Mục tiêu
Chuyển chữ của `settings_catalog.dart` (9 nhóm, 44 mục, tên và mô tả) và `SettingsMoreStrings` sang ARB vi/en/ja, không đổi hành vi (tiếng Việt giữ nguyên).

## Cách hoạt động
- Thêm 154 khóa vào `app/lib/l10n/app_{vi,en,ja}.arb`: `settingsCatGroup<Id>Title/Desc`, `settingsCatItem<Id>Title/Desc`, `settingsMore*`.
- `SettingsItem` và `SettingsGroup` không còn mang chữ: bỏ `title`/`desc`, mục có mô tả đánh dấu `hasDesc`. Chữ tra qua `SettingsL10n` (`settingsGroupTitle`, `settingsItemTitle`, `settingsItemDesc`...). Hai dòng ngoài danh mục (Đăng xuất, Xóa tài khoản) truyền tên trực tiếp.
- **Tìm cài đặt** khớp trên chữ của ngôn ngữ đang chọn (tên, mô tả, tên nhóm) cộng `keywords` (từ khóa không dấu, gồm cả từ tiếng Anh) nên gõ tiếng Nhật hoặc tiếng Anh đều tìm được; `keywords` chưa có từ khóa tiếng Nhật riêng (xem Việc còn lại).
- `SettingsMoreStrings` đã bị xóa; phần ghép/chọn theo giá trị (tóm tắt tải sẵn, tên phạm vi, nhãn cài đặt, bật/tắt, mô tả cỡ bố cục) nằm trong `SettingsL10n`. Giá trị ngôn ngữ ở màn Phạm vi dùng tên ngôn ngữ đã dịch (`languageNameVi/En/Ja`).
- Nhãn cài đặt ngoài danh sách sáu mã đã biết vẫn lấy từ lớp dữ liệu (`settingLabel`, còn tiếng Việt); chuyển ở lát dữ liệu (Q56).

## Ảnh chụp
Tiếng Nhật (`ja`), iPhone 17 Pro, sáng và tối. Thanh điều hướng dưới còn tiếng Việt (thuộc Q56).
![Cài đặt (ja, sáng)](screenshots/home-ja-light.png)
![Cài đặt (ja, tối)](screenshots/home-ja-dark.png)
![Phạm vi (ja, sáng)](screenshots/scopes-ja-light.png)
![Phạm vi (ja, tối)](screenshots/scopes-ja-dark.png)
![Bố cục (ja, sáng)](screenshots/layout-ja-light.png)
![Bố cục (ja, tối)](screenshots/layout-ja-dark.png)

## Kiểm thử
- `features_no_hardcoded_strings_test.dart`: quét thêm `settings_catalog`, `layout_page`, `offline_prefs_page`, `scopes_page`; kiểm `settings_more_strings.dart` đã bỏ.
- `settings_ja_test.dart`: **mọi nhóm và mục của danh mục có tên đủ vi/en/ja, mô tả khớp `hasDesc`**; hàm chọn chuỗi mới (tóm tắt số nhiều, phạm vi, nhãn); màn Cài đặt ja hiện tên nhóm tiếng Nhật; ja ở 21 màn Cài đặt (thêm Bố cục, Tải sẵn, Phạm vi) không tràn ở chữ 200% và giao diện tối.
- `arb_completeness_test.dart` (có sẵn) phủ khóa mới. Các test Cài đặt cũ vẫn xanh (tiếng Việt không đổi).

## Việc còn lại (Q49)
`settings_more2_strings`, `settings_prefs_strings`, `settings_security_strings` (~230 chuỗi) và chuỗi lẻ ở `release_notes`, `export_page`...; từ khóa tìm kiếm tiếng Nhật; mở rộng test quét ra toàn `features/settings/**` và bộ dò cho chuỗi nháy kép.
Bản dịch en/ja là bản nháp, cần người bản ngữ rà lại trước khi phát hành.
