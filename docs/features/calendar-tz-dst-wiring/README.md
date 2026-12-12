# Đổi múi giờ giữ đúng thời điểm và đẩy giờ khỏi khoảng nhảy giờ mùa hè

> Nhánh: `feat/calendar-tz-dst-wiring` · Ngày: 2026-12-12 · PR: Q109 · Gói: WP-08 · Màn: `SCR-CAL-TZ`, `SCR-CAL-TIME` (prototype `screens/05-calendar/cal-tz.html`)

## Mục tiêu
Người dùng đổi múi giờ của sự kiện mà không lệch giờ họp, và không vô tình đặt giờ rơi vào khoảng đồng hồ nhảy khi sang giờ mùa hè.

## Cách hoạt động
- **Đổi múi giờ** (`calendar_event_edit_page.dart`, dòng "Múi giờ"): chọn múi giờ ở `timezone_sheet.dart` rồi form gọi `changeEventTimeZone`. Thời điểm (UTC) giữ nguyên; nếu đã chọn lặp hằng tuần mà ngày của lần đầu lệch sang múi giờ mới thì `BYDAY` dời theo. Ngay dưới dòng hiện **giờ bắt đầu theo múi giờ mới** ("Giờ bắt đầu ở New York: 22:00"), kèm cảnh báo khi luật lặp đã dời hoặc các lần lặp sẽ lệch giờ vì giờ mùa hè khác nhau. Đổi về múi giờ ban đầu thì ghi chú biến mất. Hai dòng này là `liveRegion`. Màn không tự tính giờ nữa.
- **Chọn giờ** (`time_sheet.dart`): giờ rơi vào khoảng nhảy (ví dụ New York 8/3/2026: 02:30) được đẩy bằng `snapOutOfGap` tới ngay sau khoảng nhảy (03:00). Bảng báo "Giờ 02:30 không có vào ngày này (đồng hồ nhảy giờ), sẽ lưu thành 03:00." (`liveRegion`), và nút Xong trả về giờ đã đẩy nên dòng Bắt đầu/Kết thúc của form hiện đúng giờ được lưu.
- Trạng thái: chỉ xem vẫn như cũ (không đổi được); sự kiện cả ngày không có dòng múi giờ; sự kiện lặp sẵn vẫn ẩn dòng múi giờ như trước.
- Dữ liệu/đồng bộ: không đổi cấu trúc; chỉ dùng logic đã có và đã có test (`changeEventTimeZone`, `snapOutOfGap`). Xóa hai mục khỏi `tool/dead_code_allow.txt`.
- Thay đổi hành vi cần biết: trước đây bảng chọn giờ báo "sẽ lưu thành 03:30" (cộng nguyên độ dài khoảng nhảy); nay theo hợp đồng của `snapOutOfGap` (02:30 → 03:00) là **03:00**; prototype `cal-time.html`/`cal-tz.html` không nêu giờ này. Hàm `effectiveWallMinutes` không còn ai dùng nên bị xóa cùng test của nó.
- Chuỗi mới (ARB vi/en/ja): `calTzStartAt`, `calTzRuleShifted`, `calTzOccurrencesMoved`.

## Ảnh chụp
Ảnh sinh từ widget test ở kích thước 402×874 (iPhone 17 Pro chưa dùng được trong phiên này).

| Trường hợp | Sáng | Tối |
|---|---|---|
| Đổi sang New York khi đang lặp hằng tuần | ![](screenshots/doi-mui-gio-light.png) | ![](screenshots/doi-mui-gio-dark.png) |
| Chọn 02:30 ngày chuyển giờ mùa hè ở New York | ![](screenshots/gio-nhay-light.png) | ![](screenshots/gio-nhay-dark.png) |

## Kiểm thử
- File test chính: `app/test/calendar/calendar_tz_dst_wiring_test.dart` (15 test), `app/test/calendar/time_sheet_test.dart` (ca khoảng nhảy đổi sang 03:00 và trả về giờ đã đẩy).
- Ca biên đã phủ: đổi múi giờ giữ UTC và hiện giờ mới; luật `BYDAY` được lưu đúng bằng kết quả của `changeEventTimeZone` (09:00 thứ Hai Hà Nội = Chủ nhật ở New York); cảnh báo lặp lệch giờ; đổi lại múi giờ gốc; 02:30 → 03:00 ở New York và lưu đúng; ngày thường không thông báo; đủ vi/en/ja; sáng và tối; chữ 200% không tràn.

## Ghi chú / việc còn lại
- Dòng múi giờ vẫn ẩn với sự kiện đã lặp từ trước (đổi múi giờ cho cả chuỗi cần hộp chọn phạm vi riêng); phần dời `BYDAY` chỉ chạy khi đặt lặp ngay trong form.
- Khi bắt đầu được đẩy mà kết thúc không rơi vào khoảng nhảy thì độ dài ngắn đi (02:30–03:30 thành 03:00–03:30).
- **Chờ chủ dự án quyết (sản phẩm):** đẩy tới 03:00 (ngay sau khoảng nhảy, như `snapOutOfGap`) hay 03:30 (cộng nguyên độ dài khoảng nhảy, như chuẩn iCalendar). Hiện theo `snapOutOfGap`.
