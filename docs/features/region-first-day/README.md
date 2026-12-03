# Ngày đầu tuần theo cài đặt vùng

> Nhánh: `feat/region-settings` · Ngày: 2026-12-03 · PR: sẽ ghi sau khi mở

## Mục tiêu
Người dùng chọn tuần bắt đầu từ Thứ Hai, Chủ Nhật hoặc Thứ Bảy (hoặc để app theo ngôn ngữ), và mọi màn lịch (tháng, tuần, ngày, theo ngày) đổi theo ngay.

## Cách hoạt động
- Luồng chính: Cài đặt › Giao diện và ngôn ngữ › **Ngôn ngữ và khu vực** → chọn "Tuần bắt đầu từ": Theo ngôn ngữ / Thứ Hai / Chủ Nhật / Thứ Bảy. Dải bảy ngày bên dưới xem trước thứ tự cột; dòng "Ngôn ngữ giao diện" đi tới màn Ngôn ngữ.
- Mặc định "Theo ngôn ngữ": tiếng Việt → Thứ Hai; English/日本語 → Chủ Nhật (như prototype). Chọn rõ thì thắng ngôn ngữ; đổi ngôn ngữ khi đang "theo ngôn ngữ" thì ngày đầu tuần đổi theo.
- `firstDayProvider` (trước đây cố định Thứ Hai, các màn lịch đã đọc sẵn) nay suy ra từ `firstDayChoiceProvider` + ngôn ngữ; không đổi dữ liệu nào, sự kiện vẫn lưu theo múi giờ gốc.
- Dữ liệu: chỉ lưu cục bộ (`shared_preferences`, khóa `pref.firstDay`); không đi qua outbox.

## Ảnh chụp
Ảnh chụp trên simulator có ngôn ngữ máy là English nên dải ngày hiện Sun/Mon…; ảnh sáng chọn "Thứ Hai" (Mon đứng đầu), ảnh tối ở "Theo ngôn ngữ" (Sun đứng đầu).

![Chọn Thứ Hai (sáng)](screenshots/region-settings-light.png)
![Theo ngôn ngữ (tối)](screenshots/region-settings-dark.png)

## Kiểm thử
- `app/test/region/first_day_test.dart`: suy ra ngày đầu tuần (auto theo vi/en/ja, chọn rõ, đổi ngôn ngữ), lưu bền, dữ liệu hỏng; màn Cài đặt (4 lựa chọn, selected, xem trước đúng thứ tự, 44dp, 200%).
- Ca biên: giá trị lưu sai kiểu (số) hoặc lạ → "theo ngôn ngữ".

## Ghi chú / việc còn lại
- Prototype `set-region.html` còn: định dạng giờ 12/24, định dạng ngày, múi giờ, giờ làm việc trùng nhau — chưa làm trong PR này (ghi TODO ở `region_page.dart`).
- Chuỗi tiếng Việt cứng (chờ i18n).
