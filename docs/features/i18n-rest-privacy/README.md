# Đa ngôn ngữ phần còn lại, đợt 4: Quyền riêng tư, khóa ứng dụng, tính năng tạm tắt, đăng xuất (Q56)

> Nhánh: `feat/i18n-rest-privacy` · Ngày: 2026-12-08 · PR: xem PR của nhánh này

Hàng đợi Q56, WP-18 lát 4, đợt 4 (sau #215, #216, #218). **Q56 chưa hoàn tất.**

Màn hình: SCR-PRIVACY (Quyền riêng tư), Báo lỗi (SCR-PRIVACY-CRASH), Tính năng tạm tắt (SCR-FEATURE-OFF) và biểu ngữ của nó, lớp khóa ứng dụng (`AppLockGate`), bảng đăng xuất (SCR-AUTH-LOGOUT), khung xương danh sách ghi chú.

## Mục tiêu
Chuyển chữ của `PrivacyStrings`, `AppLockStrings`, `FeatureOffStrings` và chuỗi lẻ ở `logout_sheet`, `skeleton` (90 khóa) sang ARB vi/en/ja, không đổi hành vi (tiếng Việt giữ nguyên).

## Cách hoạt động
- Thêm 90 khóa vào `app/lib/l10n/app_{vi,en,ja}.arb` (`privacy*`, `appLock*`, `featureOff*`, `logout*`, `skeleton*`); ba lớp cũ đã xóa.
- Phần chọn/ghép theo giá trị nằm trong `PrivacyL10n` (`app/lib/l10n/privacy_l10n.dart`): dòng trạng thái lựa chọn (năm trường hợp), tên tính năng tắt từ xa, hai danh sách "có gửi / không bao giờ gửi". Số nhiều tiếng Anh dùng ICU `plural`.
- Bản "báo lỗi mẫu" ở màn Báo lỗi (chuỗi lỗi chứa email và token giả để minh họa bộ lọc) cũng có ba ngôn ngữ; bộ lọc làm việc theo mẫu nên vẫn che email và token ở mọi ngôn ngữ.
- `NotesSkeleton.caption` nay nullable: không truyền thì dùng câu mặc định theo ngôn ngữ (hằng `const` không tra được ngôn ngữ). Ba mục minh họa trong bảng đăng xuất cũng lấy từ ARB.

## Ảnh chụp
Tiếng Nhật (`ja`), iPhone 17 Pro, sáng và tối: Quyền riêng tư và Báo lỗi.
![Quyền riêng tư (ja, sáng)](screenshots/privacy-ja-light.png)
![Quyền riêng tư (ja, tối)](screenshots/privacy-ja-dark.png)
![Báo lỗi (ja, sáng)](screenshots/crash-ja-light.png)
![Báo lỗi (ja, tối)](screenshots/crash-ja-dark.png)

## Kiểm thử
- `features_no_hardcoded_strings_test.dart`: quét thêm cả thư mục `features/privacy`, bốn tệp `core/widgets` (`app_lock_gate`, `feature_off_notice`, `logout_sheet`, `skeleton`) và kiểm ba lớp cũ không còn.
- `privacy_ja_test.dart`: hàm chọn/ghép và khóa tham số/số nhiều ở ba ngôn ngữ (kể cả dấu xuống dòng của vết lỗi mẫu); Quyền riêng tư bằng ja; **ja ở 3 màn không tràn ở chữ 200% và giao diện tối**.
- `app_lock_gate_test` cập nhật theo ARB; các test màn hình cũ vẫn xanh (tiếng Việt không đổi).

## Việc còn lại của Q56
`editor` (~400 chuỗi), `auth` (kể cả `consent`, `intro`), `sync`, `gcal`, `comments`, `attachments`; `workspace/` (tạo, tham gia); nhãn vai trò (`WorkspaceRole.label/description`); tầng `data/` (lý do lỗi, nhãn, mẫu); thanh điều hướng dưới; `repeat_text.dart`. Bản dịch en/ja là bản nháp, cần người bản ngữ rà lại trước khi phát hành.
