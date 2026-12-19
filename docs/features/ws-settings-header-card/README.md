# Cài đặt không gian: thẻ đầu trang gộp avatar, tên, số thành viên, vai trò, ô tên và bảng màu

> Nhánh: `feat/ws-settings-header-card` · Ngày: 2026-12-14 · PR: Q134 · Gói: WP-19 · Màn: `SCR-WS-SETTINGS` (prototype `screens/02-workspace-members/ws-settings.html`), mục #9 của `docs/features/parity-audit-2/README.md`

## Mục tiêu
App đặt một ô chuyển không gian rời rồi ô tên và bảng màu rời nhau, không có nhãn vai trò và số thành viên ở đầu. Prototype gộp tất cả vào một thẻ.

## Thay đổi
- **Thẻ đầu trang** (`ws-header-card`): avatar vuông bo góc chữ cái đầu của tên không gian, màu theo màu đang chọn (đổi tức thì khi chọn màu, chưa cần lưu; `ws-avatar`); tên không gian (đầu mục cho Semantics, `ws-header-name`); nhãn vai trò của mình (`ws-header-role`, chủ sở hữu có vương miện) và "N thành viên" (`ws-header-members`, dùng chuỗi `wsfMemberCount` có sẵn, đúng số nhiều).
- Ô đổi tên, bảng màu, nút Hủy / Lưu thay đổi (hoặc ghi chú chỉ xem) **nằm trong cùng thẻ**. Hành vi lưu/hủy/chỉ xem không đổi.
- **Chuyển không gian**: ô chuyển rời được thay bằng nút biểu tượng trong thẻ (`open-switcher`, 44×44, nhãn "Chuyển không gian") mở cùng bảng chuyển nhanh như trước.
- Không có chuỗi hay token mới (dùng `roleName`, `wsfMemberCount`, `wsAdminSwitchWs` có sẵn).
- Ghi nhận cho parity-check Q135(b): hàng "Liên kết mời" và "Xuất dữ liệu" mờ trong ảnh là do hai hàng này đang `disabled: true` trong mã (chưa làm; bấm chỉ hiện thông báo "sắp có"), không phải do vai trò.

## Ảnh chụp
Dựng bằng widget test ở 402×874 (chưa dùng simulator iPhone 17 Pro); prototype chụp bằng Chrome không đầu. Dữ liệu hai bên khác nhau.

| Ảnh | Sáng | Tối |
|---|---|---|
| Prototype | ![](screenshots/proto-wssettings-light.jpg) | ![](screenshots/proto-wssettings-dark.jpg) |
| App, chủ sở hữu (sửa được) | ![](screenshots/app-wssettings-owner-light.png) | ![](screenshots/app-wssettings-owner-dark.png) |
| App, người chỉnh sửa (chỉ xem) | ![](screenshots/app-wssettings-member-light.png) | |

## Kiểm thử
`app/test/workspace/ws_settings_header_card_test.dart` (9 ca): thẻ đủ avatar/tên/số thành viên/vai trò/ô tên/bảng màu; chủ sở hữu sửa tên và màu (avatar đổi theo màu, lưu xong thẻ đổi tên và chữ cái); người chỉnh sửa chỉ xem và không đổi được màu; nút chuyển không gian hoạt động và có nhãn Semantics; tên là đầu mục; nhãn vi/en/ja; tối, chữ 200% không tràn và nút chuyển ≥ 44. Các test không gian hiện có xanh.
