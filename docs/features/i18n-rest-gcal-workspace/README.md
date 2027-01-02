# Đa ngôn ngữ phần còn lại, đợt 8: Lịch Google và Không gian làm việc (Q56)

> Nhánh: `feat/i18n-rest-gcal-workspace` · Ngày: 2026-12-09 · PR: xem PR của nhánh này

Hàng đợi Q56, WP-18 lát 4, đợt 8 (sau #226). **Q56 chưa hoàn tất.**

Màn hình: Lịch Google (kết nối, sự cố, ngắt kết nối, lớp phủ trên Lịch), Tạo không gian làm việc, Tham gia bằng lời mời (các trạng thái hợp lệ, hết hạn, thu hồi, đã là thành viên, sai tài khoản).

## Mục tiêu
Chuyển chữ cứng của `lib/features/gcal` và `lib/features/workspace` (~190 chuỗi) sang ARB vi/en/ja, không đổi hành vi (tiếng Việt giữ nguyên).

## Cách hoạt động
- Khóa mới: `gcal*` (Lịch Google) và `wsf*` (tạo/tham gia) trong `app/lib/l10n/app_{vi,en,ja}.arb`; số nhiều en dùng ICU `plural`.
- `GcalStrings` từ lớp hằng tĩnh thành lớp theo ngôn ngữ (`context.gs`); thứ trong tuần và ngày dùng khóa riêng để ja đặt đúng thứ tự (`12/7（月曜日）`).
- Mô tả vai trò và danh sách "được/không được làm" ở thẻ lời mời nằm trong `role_l10n.dart` (`roleDescription`, `roleAbilities`); tên vai trò dùng `roleName` có sẵn.
- Danh sách tên màu/biểu tượng ở màn Tạo thành getter theo ngôn ngữ.

## Ảnh chụp
Tiếng Nhật (`ja`), iPhone 17 Pro, sáng và tối.
![Tạo không gian (ja, sáng)](screenshots/create-ja-light.png)
![Tạo không gian (ja, tối)](screenshots/create-ja-dark.png)
![Lời mời tham gia (ja, sáng)](screenshots/join-ja-light.png)
![Lời mời tham gia (ja, tối)](screenshots/join-ja-dark.png)
![Lịch Google (ja, sáng)](screenshots/gcal-ja-light.png)
![Lịch Google (ja, tối)](screenshots/gcal-ja-dark.png)

## Kiểm thử
- `features_no_hardcoded_strings_test.dart`: quét thêm `lib/features/gcal` và `lib/features/workspace`.
- `workspace_gcal_ja_test.dart`: chuỗi ghép/ngày/số nhiều ở ba ngôn ngữ; 12 route (tạo, tham gia 7 trạng thái, 3 màn Lịch Google) ở ja và en, chữ 200% và giao diện tối: không tràn, không còn chữ Việt.

## Việc còn lại của Q56
`editor` (~400 chuỗi, nên tách hai PR); nhãn vai trò ở `WorkspaceRole.label/description` (còn dùng ở nơi chưa chuyển); tầng `data/`; thanh điều hướng dưới (ảnh trên còn nhãn tiếng Việt); `repeat_text.dart`; thứ trong tuần của `formatNoteTime`. Bản dịch en/ja là bản nháp, cần người bản ngữ rà lại.
