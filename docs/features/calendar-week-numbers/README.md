# Hiện số tuần ISO ở lịch tháng

> Nhánh: `feat/calendar-week-numbers` · Ngày: 2026-12-04 · PR: sẽ ghi sau khi mở

## Mục tiêu
Người dùng bật "Hiện số tuần" để lịch tháng có thêm cột số tuần ISO 8601 bên trái.

## Cách hoạt động
- Cài đặt › Lịch › Cài đặt lịch › mục "Hiển thị" › công tắc **Hiện số tuần** (mặc định tắt, áp dụng ngay).
- Bật: lịch tháng thêm cột hẹp bên trái, mỗi hàng ghi số tuần ISO (1–53); tiêu đề thứ có một ô trống tương ứng để thẳng cột.
- Số tuần của hàng tính theo ngày **Thứ Năm** của hàng (đúng quy tắc ISO) nên đúng cả khi tuần bắt đầu từ Chủ Nhật hay Thứ Bảy. Cuối/đầu năm xử lý đúng: 29/12 có thể là tuần 1 năm sau; 1/1 có thể là tuần 52/53 năm trước (ảnh: 28/12/2026 là tuần 53, 4/1/2027 là tuần 1).
- Nhãn trợ năng của số: "Tuần N".
- Dữ liệu: chỉ lưu cục bộ (`shared_preferences`, khóa `pref.cal.weekNum`, kiểu bool); giá trị sai kiểu thì tắt; không qua outbox.

## Ảnh chụp
`month-*`: lịch tháng 12/2026 khi bật; `settings-dark`: công tắc đang bật.

![Lịch tháng (sáng)](screenshots/month-light.png)
![Lịch tháng (tối)](screenshots/month-dark.png)
![Cài đặt lịch (tối)](screenshots/settings-dark.png)

## Kiểm thử
- `app/test/calendar/week_numbers_test.dart`: `isoWeekNumber` ở các mốc đầu/cuối năm, tuần 53, năm nhuận, cả tuần Thứ Hai–Chủ Nhật cùng số; tùy chọn mặc định tắt/lưu bền/sai kiểu; công tắc trong màn cài đặt (đổi giá trị, trạng thái toggled); lịch tháng tắt thì không có cột, bật thì 40–45 (tháng 10/2026) với tuần bắt đầu Thứ Hai và Chủ Nhật; chữ 200% không tràn.
- Golden hiện có của lịch tháng không đổi vì mặc định tắt.

## Ghi chú / việc còn lại
- Prototype `set-calendar.html` còn: kiểu xem mặc định, lời nhắc mặc định (chờ nhắc nhở chạy ở release), giờ làm việc, xem trước lịch tháng.
- Chuỗi tiếng Việt cứng (chờ i18n).
