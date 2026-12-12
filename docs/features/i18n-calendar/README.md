# Đa ngôn ngữ cho nhóm Lịch (Q48, phần 2/2)

> Nhánh: `feat/i18n-calendar` · Ngày: 2026-12-07 · PR: xem PR của nhánh này

Hàng đợi Q48, WP-18 lát 2 — **phần còn lại: nhóm Lịch** (`app/lib/features/calendar/**`). Phần Ghi chú đã merge (#197). Với PR này Q48 hoàn tất.

Màn hình: Lịch tháng/tuần/ngày/danh sách, chi tiết/sửa/xóa sự kiện, tạo nhanh, lặp, múi giờ, lời nhắc, người tham gia, địa điểm, màu, Họp và ghi chú (tìm, việc từ họp), Lịch khi ngoại tuyến, chọn giờ, "Hoàn thành công việc".

## Mục tiêu
Chuyển toàn bộ chữ của nhóm Lịch từ các lớp `*Strings` và chuỗi cứng sang ARB vi/en/ja; không đổi hành vi (tiếng Việt giữ nguyên).

## Cách hoạt động
- Thêm khoảng 420 khóa vào `app/lib/l10n/app_{vi,en,ja}.arb` (vi là bản gốc; khóa có tham số khai báo `@khóa`). Chín lớp `CalendarStrings`, `ColorSheetStrings`, `DayPageStrings`, `MeetingFindStrings`, `MeetingStrings`, `MeetingTasksStrings`, `CalendarOfflineStrings`, `TimeSheetStrings`, `TaskDoneStrings` đã bị xóa; widget dùng `context.l10n.<khóa>`.
- Phần cần chọn/ghép theo giá trị nằm trong `CalendarL10n` (`app/lib/features/calendar/calendar_l10n.dart`): chênh lệch múi giờ, tên màu, nhãn tick, hàng đợi ngoại tuyến (khoảng dữ liệu, loại thay đổi, trạng thái, lý do bị từ chối), thời lượng và tóm tắt chọn giờ. Hằng không phụ thuộc ngôn ngữ (`calendarColorGlyphs`, `timeSheetDurations`, `calendarDurationLabel`) cũng ở đó.
- Cùng chữ tiếng Việt nhưng khác nghĩa được dịch riêng theo khóa (ví dụ "Ngày" = Date/Day, "Xóa" = Delete/Clear, "Thêm" = More/Add).
- Trong hộp thoại dùng `ctx.l10n` của chính hộp thoại (không dùng `context` của trang đã đóng) để không tra cứu trên widget đã hủy khi đóng hộp thoại.
- Ngoại lệ có chủ đích: `repeat_text.dart` (câu mô tả luật lặp) đã có đủ vi/en/ja qua `pick()` theo ngôn ngữ của `CalendarLabels`, không có `BuildContext`; gộp vào ARB ở lát sau (ghi trong test quét kèm lý do).

## Ảnh chụp
Tiếng Nhật (`ja`), sáng và tối, ba màn Lịch:
![Tháng (ja, sáng)](screenshots/month-ja-light.png)
![Tháng (ja, tối)](screenshots/month-ja-dark.png)
![Tuần (ja, sáng)](screenshots/week-ja-light.png)
![Tuần (ja, tối)](screenshots/week-ja-dark.png)
![Danh sách (ja, sáng)](screenshots/list-ja-light.png)
![Danh sách (ja, tối)](screenshots/list-ja-dark.png)

## Kiểm thử
- `app/test/l10n/features_no_hardcoded_strings_test.dart`: quét `app/lib/features/notes/**` và `calendar/**`, không còn chuỗi cứng có chữ có dấu/chữ Nhật (ngoại lệ có lý do).
- `arb_completeness_test.dart` (có sẵn) tự phủ khóa mới: đủ vi/en/ja, không rỗng, cùng tham số.
- `calendar_ja_test.dart`: các hàm ghép/chọn chuỗi đúng ở ba ngôn ngữ; Lịch bằng ja/en; **ja ở 11 màn Lịch** (`/calendar`, list, week, day, sự kiện, sửa sự kiện, ngoại tuyến, họp, tìm họp, việc từ họp, hoàn thành công việc) **không tràn ở chữ 200% và giao diện tối**.
- `color_sheet_test.dart` cập nhật theo `calColorNames`/`calendarColorGlyphs`.

## Ghi chú / việc còn lại
- Còn tiếng Việt: thanh điều hướng dưới (Ghi chú/Lịch/Cài đặt), thông báo lỗi trong tầng dữ liệu, `repeat_text.dart`, và các nhóm khác (Q49: Cài đặt, Chia sẻ, Gói, Thông báo).
- Bản dịch en/ja là bản nháp của dự án, cần người bản ngữ rà lại trước khi phát hành.
