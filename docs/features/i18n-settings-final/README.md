# Đa ngôn ngữ cho Cài đặt, đợt cuối (Q49, hoàn tất)

> Nhánh: `feat/i18n-settings-final` · Ngày: 2026-12-07 · PR: xem PR của nhánh này

Hàng đợi Q49, WP-18 lát 3. Sau #201 (Gói/Thông báo/Chia sẻ), #203 (Cài đặt đợt 1) và #205 (danh mục + ba màn), PR này chuyển **phần Cài đặt còn lại** và đóng Q49.

Màn hình: Nhật ký cài đặt (SCR-SET-LOG), Cài đặt nhanh (SCR-SET-QUICK), Tùy chỉnh lần đầu (SCR-SET-SETUP), Studio giao diện (SCR-SET-PERSONALIZE), Thiết bị đã đăng nhập, Bảo mật, Báo cáo nội dung lạm dụng, Ghi chú (SCR-SET-NOTES), Cử chỉ và phản hồi (SCR-SET-GESTURES), Phím tắt iPad (SCR-SET-SHORTCUTS), Xuất dữ liệu (SCR-SET-EXPORT), Có gì mới.

## Mục tiêu
Chuyển chữ của `More2Strings`, `SecurityStrings`, `PrefsStrings`, nội dung `release_notes` và các chuỗi lẻ sang ARB vi/en/ja, không đổi hành vi (tiếng Việt giữ nguyên). Đến đây **không còn lớp `*Strings` nào trong `features/settings`**.

## Cách hoạt động
- Thêm khoảng 320 khóa vào `app/lib/l10n/app_{vi,en,ja}.arb` (`settingsM2*`, `settingsSec*`, `settingsPrefs*`, `releaseNote010Item*`, `settingsLockTimeout*`); ba lớp cũ đã xóa.
- Phần ghép/chọn theo giá trị trong `SettingsL10n` (`settings_l10n.dart`): lần dùng gần nhất (số nhiều), nền tảng thiết bị, lý do báo cáo, tên phím tắt và kết quả, cỡ giãn dòng, cử chỉ vuốt/nhấn giữ/nút +, tên bước thiết lập, tên phạm vi nhật ký, mật độ/bo góc. Chuỗi không phụ thuộc ngôn ngữ ("A → B", "130%", "48dp") là hàm cấp cao.
- `ReleaseNote.items` nay là hàm nhận `AppLocalizations` (nội dung bản 0.1.0 có đủ vi/en/ja); màn Có gì mới hiển thị theo ngôn ngữ đang chọn.
- Màn Ghi chú: ô thử gõ lấy chữ mẫu theo ngôn ngữ một lần ở `didChangeDependencies` (không ghi đè chữ người dùng gõ).
- Sửa khi chụp ảnh: nhãn "Sau 5 phút…" ở Bảo mật và Khóa ứng dụng đến từ lớp dữ liệu (`LockTimeout.label`, chỉ có tiếng Việt) nên vẫn là tiếng Việt khi chọn ja; nay lấy từ ARB qua `settingsLockTimeoutName`.

## Bộ dò chuỗi cứng
- `hardcodedStrings` nay bắt **cả chuỗi nháy kép** (trước chỉ nháy đơn).
- Test quét **toàn bộ** `lib/features/settings/**` cùng `notes`, `calendar`, `plans`, `notifications`, `links` và các tệp chia sẻ dùng chung. Ngoại lệ có lý do: ghi chú mẫu của màn thử gộp; tên ngôn ngữ viết bằng chính ngôn ngữ đó (chỉ miễn đúng dòng chứa "Tiếng Việt"/"日本語", không miễn cả tệp).

## Ảnh chụp
Tiếng Nhật (`ja`), iPhone 17 Pro, sáng và tối. Thanh điều hướng dưới còn tiếng Việt (thuộc Q56).
![Bảo mật (ja, sáng)](screenshots/security-ja-light.png)
![Bảo mật (ja, tối)](screenshots/security-ja-dark.png)
![Cử chỉ (ja, sáng)](screenshots/gestures-ja-light.png)
![Cử chỉ (ja, tối)](screenshots/gestures-ja-dark.png)

## Kiểm thử
- `features_no_hardcoded_strings_test.dart`: quét cả thư mục settings, bộ dò nháy kép (có test của bộ dò), kiểm các lớp cũ đã bỏ.
- `settings_ja_test.dart`: hàm chọn chuỗi của lát cuối đúng ở ba ngôn ngữ (lần dùng gần nhất, nền tảng, lý do báo cáo, phím tắt, giãn dòng, bước thiết lập, phạm vi nhật ký, nhãn khóa lại, ghi chú phát hành); **ja ở 32 màn Cài đặt không tràn ở chữ 200% và giao diện tối**.
- `release_notes_data_test` và `whats_new_page_test` cập nhật theo `items(l10n)`.

## Việc còn lại
Chuỗi tầng dữ liệu hiển thị trong Cài đặt (nhãn hành động ngoại tuyến ở màn "Cần mạng hay không?", `settingLabel`, nhãn vai trò) thuộc Q56 (chuỗi ở tầng `data/`); từ khóa tìm kiếm tiếng Nhật cho danh mục. Bản dịch en/ja là bản nháp, cần người bản ngữ rà lại trước khi phát hành.
