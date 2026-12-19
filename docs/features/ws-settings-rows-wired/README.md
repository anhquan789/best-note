# Cài đặt không gian: nối hai hàng "Liên kết mời" và "Xuất dữ liệu"

> Nhánh: `fix/ws-settings-rows-wired` · Ngày: 2026-12-15 · PR: Q139 · Gói: WP-19 · Màn: `SCR-WS-SETTINGS`, mục (b) của `docs/features/parity-check-3/README.md`

## Vấn đề
Hai hàng `invite-links` và `export` ở `ws_settings_page.dart` được đặt `disabled: true`: mờ (độ đục .6) và bấm chỉ báo "Màn này sẽ có ở bước sau", dù màn đích đã có.

## Thay đổi
- "Liên kết mời" mở `/settings/members/invite` (`InviteLinkPage`), vẫn chỉ hiện với vai trò sửa được (`if (canEdit)`: chủ sở hữu và quản trị viên).
- "Xuất dữ liệu" mở `/settings/export` (`ExportPage`), hiện với mọi vai trò như trước.
- Bỏ tham số `disabled` của `row()` cùng lớp `Opacity` và việc báo "sắp có"; hàng nào cũng bấm được, không còn hàng mờ.
- Khóa ARB `wsAdminSoon` **giữ lại** vì còn hai nơi dùng (nút "Liên hệ hỗ trợ" ở thẻ không có chủ sở hữu và bảng chuyển không gian `workspace_switcher_sheet.dart`), nên không gỡ khóa hay sinh lại bảng i18n.

## Ảnh chụp
Dựng bằng widget test ở 402×874 (chưa dùng simulator iPhone 17 Pro). "Trước" lấy từ ảnh của Q134 (hai hàng còn mờ), "Sau" là bản này.

| | Sáng | Tối |
|---|---|---|
| Trước (hai hàng mờ) | ![](screenshots/truoc-wssettings-light.png) | ![](screenshots/truoc-wssettings-dark.png) |
| Sau (hai hàng bình thường) | ![](screenshots/sau-wssettings-light.png) | ![](screenshots/sau-wssettings-dark.png) |

## Kiểm thử
`app/test/workspace/ws_settings_rows_wired_test.dart` (5 ca): chủ sở hữu bấm "Liên kết mời" tới `/settings/members/invite` và "Xuất dữ liệu" tới `/settings/export`; quản trị viên cũng dùng được "Liên kết mời"; người chỉnh sửa không thấy "Liên kết mời" nhưng vẫn có "Xuất dữ liệu"; không còn `Opacity` trên các hàng và bấm không hiện "sắp có". Toàn bộ test thư mục `workspace` (222 ca) xanh.
