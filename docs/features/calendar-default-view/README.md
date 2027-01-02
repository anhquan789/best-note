# Kiểu xem mặc định của Lịch

> Nhánh: `feat/calendar-default-view` · Ngày: 2026-12-15 · PR: Q142 · Gói: WP-19 (SHOULD, parity-audit-3 mục 14) · prototype `12-settings-more/set-calendar.html`

## Thay đổi
- **Cài đặt › Lịch › "Khi mở lịch"**: hàng "Kiểu xem mặc định" với bốn ô **Tháng / Tuần / Ngày / Danh sách** (đúng bốn kiểu của prototype; app đã có đủ cả bốn nên không phải bỏ kiểu nào). Chọn là lưu ngay (`pref.cal.view`), phạm vi "Tài khoản" như prototype (lưu cục bộ qua kho cài đặt có sẵn). Mặc định Tháng nên hành vi hiện tại không đổi.
- **Mở lịch**: tab Lịch (`/calendar`, không kèm ngày/kịch bản) chuyển sang kiểu đã chọn **lần đầu mỗi lần vào app** (`calendarOpenedProvider`); sau đó chuyển kiểu trong lịch tự do và quay lại `/calendar` không bị đẩy đi nữa. Đây là cách hiểu "lần mở đầu" của Q142; prototype ghi "luôn mở ở kiểu này", ghi chú trong màn nói rõ "lần đầu mỗi lần vào app".
- `CalendarViewKind` (prefs.dart) có `route` của từng kiểu; giá trị lưu lạ thì về Tháng.
- Semantics: mỗi ô là nút thuộc nhóm loại trừ, báo trạng thái chọn; cao ≥ `AppTokens.touch`; chữ 200% xuống dòng, không tràn. Chỉ dùng token. ARB vi/en/ja (`settingsCalOpenWith`, `settingsCalView*`).

## Giới hạn
- Chưa chạy trên simulator; ảnh là widget test 402×874 (font Roboto).
- Các hàng khác của prototype (lời nhắc mặc định, giờ làm việc) vẫn chưa có, ghi ở TODO của màn.

## Ảnh chụp
| Sáng | Tối |
|---|---|
| ![](screenshots/calendar-settings-light.png) | ![](screenshots/calendar-settings-dark.png) |
(đang chọn "Tuần")

## Kiểm thử
`app/test/settings/calendar_default_view_test.dart`: mặc định Tháng, lưu bền, giá trị lạ; bốn ô, trạng thái chọn (Semantics), chạm lưu, 200% sáng/tối; `/calendar` chuyển đúng sang tuần/ngày/danh sách ở lần đầu, ở Tháng thì ở lại, chỉ chuyển một lần.
