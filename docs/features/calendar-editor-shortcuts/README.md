# Q89: phím tắt màn Lịch (và phần soạn thảo)

> Nhánh: `feat/calendar-editor-shortcuts` · Ngày: 2026-12-11 · Gói: WP-15/WP-08/WP-02 · Màn: `SCR-SET-SHORTCUTS` (bảng tra), `SCR-CAL-MONTH/WEEK/DAY/LIST` (nơi chạy)

## Thay đổi
- **Sổ đăng ký phím tắt theo màn** (`app_shortcuts.dart`): `ScreenShortcuts` bọc một widget và đăng ký `{mã phím tắt → hành động}` vào `ScreenShortcutRegistry` (hủy khi màn bị gỡ). Phím tắt ở cấp ứng dụng (`AppShortcutsHost`, Q87) tra sổ này: chỉ chạy khi có màn **đang hiện** (route hiện tại và không nằm ở tab khác) đăng ký đúng mã đó; mục đăng ký sau cùng đang hiện thắng. Vẫn tra bằng `shortcutFor`, vẫn tôn trọng vai trò (`canRunShortcut`) và không chạy khi đang gõ trong ô nhập.
- **Màn Lịch** (cả bốn kiểu xem dùng chung `CalendarTitleRow`/`CalendarSwitch`) đăng ký: ⌘T hôm nay, ⌘← kỳ trước, ⌘→ kỳ sau, ⌘1 xem ngày, ⌘2 xem tuần, ⌘3 xem tháng, ⌘⇧E tạo sự kiện ở ngày đang chọn (chỉ khi có quyền sửa). Mỗi kiểu xem dùng đúng hàm điều hướng sẵn có của nó, nên hành vi giống bấm nút.
- Không thêm chuỗi ARB.

## Chưa làm: phím soạn thảo ⌘B / ⌘I / ⌘U / ⌘Z (⌘⇧Z)
Trình soạn thảo hiện **không có** mô hình chữ đậm / nghiêng / gạch chân (khối chỉ có loại khối, tô sáng cả khối, đã xong) và **không có** hoàn tác/làm lại (chỉ có lịch sử phiên bản). Gắn phím tắt vào những thứ chưa tồn tại sẽ chỉ là phím chết, nên mình không đăng ký chúng; ⌘Z trong ô nhập vẫn do ô nhập tự xử lý. Cần hai task riêng: (1) định dạng chữ trong dòng (đậm/nghiêng/gạch chân) ở mô hình `DocBlock`, (2) hoàn tác/làm lại cục bộ trong phiên soạn; khi có, chỉ việc đăng ký bằng `ScreenShortcuts` ở trình soạn thảo.

## Kiểm thử (`test/settings_more2/screen_shortcuts_test.dart`, viết trước)
Sổ đăng ký (đăng ký sau thắng, mục không hiện bị bỏ qua, hủy đăng ký); phím lịch có trong bảng tra và đúng quyền (⌘⇧E cần quyền sửa, điều hướng thì không); ⌘T / ⌘← / ⌘→ / ⌘1 / ⌘2 / ⌘3 gọi đúng hành động; ⌘⇧E có quyền thì chạy, viewer thì không (phím điều hướng vẫn chạy); ⌘E thiếu ⇧ không làm gì; màn khác đè lên Lịch hoặc sang màn không phải Lịch thì phím lịch không chạy, quay lại thì chạy; đang gõ trong ô nhập thì không chạy; trong ứng dụng thật ở Lịch tháng: ⌘1 → `/calendar/day`, ⌘2 → `/calendar/week`, ⌘3 → `/calendar`.

## Ảnh chụp
Bảng tra "Phím tắt iPad" (nhóm Lịch), iPhone 17 Pro (simulator không gửi được phím ⌘ nên hành vi do widget test kiểm):
| | Sáng | Tối |
|---|---|---|
| vi | ![vi sáng](screenshots/shortcuts-vi-light.png) | ![vi tối](screenshots/shortcuts-vi-dark.png) |
| ja | ![ja sáng](screenshots/shortcuts-ja-light.png) | ![ja tối](screenshots/shortcuts-ja-dark.png) |

## Giới hạn
Ở xem Danh sách, ⌘←/⌘→ không làm gì (danh sách cuộn liên tục, không có kỳ trước/sau, giống nút mũi tên đã ẩn ở đó). Phím soạn thảo xem mục trên.
