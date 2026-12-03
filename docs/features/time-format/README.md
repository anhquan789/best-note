# Định dạng giờ 12/24

> Nhánh: `feat/time-format` · Ngày: 2026-12-03 · PR: sẽ ghi sau khi mở

## Mục tiêu
Người dùng chọn hiển thị giờ kiểu 24 giờ, 12 giờ (SA/CH, AM/PM) hoặc để app theo ngôn ngữ, và mọi nhãn giờ trên các màn lịch đổi theo ngay.

## Cách hoạt động
- Luồng chính: Cài đặt › Giao diện và ngôn ngữ › **Ngôn ngữ và khu vực** → mục "Định dạng giờ": Theo ngôn ngữ / 24 giờ / 12 giờ. Dòng "Ví dụ" bên dưới cho xem trước (14:30 hoặc 2:30 PM).
- Mặc định "Theo ngôn ngữ": English → 12 giờ; tiếng Việt, 日本語 → 24 giờ. Chọn rõ thì thắng ngôn ngữ.
- 12 giờ: vi "9:05 SA/CH", en "9:05 AM/PM", ja "午前9:05/午後9:05"; 0h → 12:xx sáng, 12h → 12:xx chiều.
- `use24HourProvider` suy ra từ `timeFormatChoiceProvider` + ngôn ngữ; `calendarLabelsProvider` truyền `use24h` vào `CalendarLabels`, nên chỉ các chỗ gọi `CalendarLabels.hm` đổi. Sự kiện vẫn lưu theo múi giờ gốc, không đổi dữ liệu nào.
- Dữ liệu: chỉ lưu cục bộ (`shared_preferences`, khóa `pref.timeFormat`); không đi qua outbox.

## Ảnh chụp
Simulator có ngôn ngữ máy là English nên ví dụ hiện "2:30 PM"; cả hai ảnh chọn "12 giờ".

![12 giờ (sáng)](screenshots/light.png)
![12 giờ (tối)](screenshots/dark.png)

## Kiểm thử
- `app/test/region/time_format_test.dart`: `CalendarLabels.hm` 24h/12h theo vi/en/ja (0h, 12h, phút), suy ra `use24HourProvider` (auto/chọn rõ/đổi ngôn ngữ), lưu bền, dữ liệu hỏng, màn Cài đặt (chọn, ví dụ).
- Ca biên: giá trị lưu lạ → "theo ngôn ngữ".

## Ghi chú / việc còn lại
- Các bộ định dạng giờ khác (assign_task_sheet, timezone_sheet, reminder_sheet, màn thông báo) vẫn 24 giờ — TODO.
- Prototype `set-region.html` còn: định dạng ngày, múi giờ, giờ làm việc.
- Chuỗi tiếng Việt cứng (chờ i18n).
