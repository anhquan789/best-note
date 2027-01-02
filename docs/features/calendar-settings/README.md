# Cài đặt lịch (thời lượng mặc định)

> Nhánh: `feat/calendar-settings` · Ngày: 2026-12-04 · PR: sẽ ghi sau khi mở

## Mục tiêu
Người dùng chọn thời lượng mặc định của sự kiện tạo nhanh (15/30/45 phút, 1 giờ, 1 giờ 30, 2 giờ); lần tạo nhanh sau dùng đúng thời lượng đó.

## Cách hoạt động
- Luồng chính: Cài đặt › Lịch › **Cài đặt lịch** (`/settings/calendar`, không cần đăng nhập, dùng được khi ngoại tuyến) → mục "Sự kiện mới" › "Thời lượng mặc định" → chạm một lựa chọn, áp dụng ngay.
- Tạo nhanh (`QuickEventSheet`) lấy `defaultEventDurationProvider` làm thời lượng ban đầu khi nơi gọi không chỉ định; thời lượng mặc định không có trong dãy chip cơ bản (15/30/60/120), ví dụ 45 hoặc 90, được thêm vào dãy để chip đang chọn luôn hiện.
- Mặc định 60 phút. Giá trị lưu hỏng hoặc ngoài danh sách thì về 60; `set` bỏ qua giá trị ngoài danh sách.
- Dữ liệu: chỉ lưu cục bộ (`shared_preferences`, khóa `pref.cal.duration`); không đi qua outbox.

## Ảnh chụp
Ảnh chọn "45 phút".

![Cài đặt lịch (sáng)](screenshots/light.png)
![Cài đặt lịch (tối)](screenshots/dark.png)

## Kiểm thử
- `app/test/settings/calendar_settings_test.dart`: mục catalog có route và không cần đăng nhập; mặc định 60 và dãy lựa chọn; đặt/lưu bền/bỏ qua giá trị lạ; giá trị lưu hỏng về 60; màn hiện đủ sáu chip với trạng thái selected, chạm đổi ngay, 200% không tràn, vùng chạm ≥ 44; tạo nhanh dùng mặc định đã lưu (90 phút).
- Commit `test(fix)`: bản đỏ đầu dùng hai container lồng nhau nên để Timer treo; viết lại một ProviderScope, vẫn khẳng định cùng điều.

## Ghi chú / việc còn lại
- Prototype `set-calendar.html` còn: kiểu xem mặc định (tháng/tuần/ngày/danh sách), lời nhắc mặc định, giờ làm việc (kéo hai tay nắm), hiện số tuần ISO, xem trước lịch tháng — chưa làm trong PR này (ghi TODO ở `calendar_settings_page.dart`) vì mỗi mục cần nối vào màn lịch tương ứng.
- Chuỗi tiếng Việt cứng (chờ i18n).
