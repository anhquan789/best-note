# Đa ngôn ngữ phần còn lại, đợt 13: nghiệm thu quét toàn bộ giao diện (Q56)

> Nhánh: `feat/i18n-rest-final` · Ngày: 2026-12-10 · PR: xem PR của nhánh này

Hàng đợi Q56, WP-18 lát 4, đợt cuối (sau #236).

## Mục tiêu
Đạt tiêu chí nghiệm thu của Q56: test quét **toàn bộ** `app/lib/features/**` và `app/lib/core/widgets/**` không còn chuỗi cứng (trừ chuỗi lưu vào dữ liệu, có nêu lý do), và gộp `repeat_text.dart` vào ARB.

## Cách hoạt động
- `repeat_text.dart`: bỏ hàm `pick(vi, en, ja)`; câu lặp lấy từ khóa ARB mới `rep*` (không lặp, mỗi N ngày/tuần/tháng, ngày trong tuần, đến ngày, N lần, dấu ngăn danh sách `・` ở ja). Hàm vẫn nhận `CalendarLabels` (không cần `BuildContext`) và tra `AppLocalizations` theo ngôn ngữ của nó nên người gọi và test cũ không đổi.
- `ws_danger_widgets.dart`: gợi ý trợ năng "Giữ để xác nhận" thành khóa `wsfDangerHoldHint` (chữ cuối còn sót khi quét cả thư mục).
- `features_no_hardcoded_strings_test.dart`: quét cả hai thư mục thay vì danh sách thư mục; bỏ ngoại lệ `repeat_text.dart`. Chỉ còn hai ngoại lệ có lý do: `quick_note_logic.dart` (tên mặc định lưu vào dữ liệu) và `merge_lab_page.dart` (nội dung ghi chú mẫu của màn thử gộp).

## Ảnh chụp
Tiếng Nhật (`ja`), iPhone 17 Pro, sáng và tối: Sửa sự kiện (dòng lặp "毎週火曜日" lấy từ ARB) và Cài đặt (đổi ngôn ngữ đổi cả thanh điều hướng). Tên sự kiện là dữ liệu mẫu.
![Sửa sự kiện (ja, sáng)](screenshots/event-edit-ja-light.png)
![Sửa sự kiện (ja, tối)](screenshots/event-edit-ja-dark.png)
![Cài đặt (ja, sáng)](screenshots/settings-ja-light.png)
![Cài đặt (ja, tối)](screenshots/settings-ja-dark.png)

## Kiểm thử
- `features_no_hardcoded_strings_test.dart`: quét toàn bộ `lib/features` và `lib/core/widgets`.
- `language_tabs_test.dart` (mới): ở bốn tab chính (Ghi chú, Lịch, Cài đặt, Thông báo), đổi ngôn ngữ vi → ja → en đổi chữ ngay, chữ cũ biến mất.
- `repeat_text_test.dart` (có sẵn, không đổi) vẫn khẳng định đủ vi/en/ja.

## Việc còn lại
Q57 (test duyệt mọi route ở ja/en). Nhóm nhỏ ở tầng `data/` không hiện cho người dùng hoặc là dữ liệu mẫu (`settings_log`, `builtin_templates`, `quick_parse`, `text_to_event`, `data/fake`). Bản dịch en/ja là bản nháp, cần người bản ngữ rà lại trước khi phát hành.
