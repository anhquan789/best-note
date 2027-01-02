# Đa ngôn ngữ phần còn lại, đợt 11: nhãn vai trò, ma trận quyền, thanh điều hướng dưới (Q56)

> Nhánh: `feat/i18n-rest-core` · Ngày: 2026-12-10 · PR: xem PR của nhánh này

Hàng đợi Q56, WP-18 lát 4, đợt 11 (sau #232). **Q56 chưa hoàn tất.**

## Mục tiêu
Xóa chữ Việt còn lọt vào giao diện en/ja ở ba chỗ dùng chung: tên và mô tả vai trò, ma trận quyền ở màn "Vai trò và quyền", thanh điều hướng dưới.

## Cách hoạt động
- Thanh điều hướng dưới (`app_shell.dart`): nhãn lấy từ khóa mới `navNotes`, `navCalendar`, `navNotifications`, `navSettings`.
- Vai trò: mọi chỗ giao diện dùng `WorkspaceRole.label/description/abilities` (thẻ vai trò, bộ chuyển không gian, chip vai trò, màn Vai trò và quyền, chi tiết thành viên, đang xem, ai xem và sửa) đổi sang `context.l10n.roleName/roleDescription/roleAbilities` ở `role_l10n.dart`. Mô hình vẫn giữ nhãn tiếng Việt cho thông báo ở tầng dữ liệu (sẽ chuyển ở đợt tầng `data/`).
- Ma trận quyền: nhãn và ghi chú điều kiện của `permRows` qua `permLabel/permNote` (khóa `wsfPerm*`). Lỗi này lộ ra khi chụp ảnh ja: bảy dòng quyền vẫn là tiếng Việt.

## Ảnh chụp
Tiếng Nhật (`ja`), iPhone 17 Pro, sáng và tối: danh sách ghi chú (thanh điều hướng dưới), Vai trò và quyền, Thành viên. Tên người, tiêu đề ghi chú và đoạn trích mẫu là dữ liệu giả của app chụp ảnh.
![Ghi chú (ja, sáng)](screenshots/notes-ja-light.png)
![Ghi chú (ja, tối)](screenshots/notes-ja-dark.png)
![Vai trò và quyền (ja, sáng)](screenshots/roles-ja-light.png)
![Vai trò và quyền (ja, tối)](screenshots/roles-ja-dark.png)
![Thành viên (ja, sáng)](screenshots/members-ja-light.png)
![Thành viên (ja, tối)](screenshots/members-ja-dark.png)

## Kiểm thử
- `core_ja_test.dart`: tên/mô tả/quyền vai trò ở vi khớp mô hình gốc và khác nhau giữa ba ngôn ngữ; quét `lib/features` và `lib/core/widgets` không còn dùng nhãn vai trò của mô hình; thanh điều hướng đúng chữ ja/en ở 200% tối; màn Vai trò và quyền, Thành viên ở ja/en không còn chữ Việt về vai trò/quyền.

## Việc còn lại của Q56
Tầng `data/`: thông báo lỗi của `workspace_rules`, `*_providers`, chính sách (đổi thành mã lỗi → khóa ARB ở nơi hiển thị), dữ liệu giả của `data/fake` (chỉ dùng khi dev), `settings_log`, mẫu dựng sẵn, `rrule`/`quick_parse`/`text_to_event`; `repeat_text.dart` và `calendar_labels.dart` đã có vi/en/ja qua `pick()`. Bản dịch en/ja là bản nháp, cần người bản ngữ rà lại.
