# Trợ giúp (câu hỏi thường gặp)

> Nhánh: `feat/help-faq` · Ngày: 2026-12-04 · PR: sẽ ghi sau khi mở

## Mục tiêu
Người dùng tự tìm câu trả lời cho các thắc mắc phổ biến và lấy được địa chỉ email hỗ trợ khi cần liên hệ.

## Cách hoạt động
- Luồng chính: Cài đặt › Hỗ trợ › **Trợ giúp** (`/settings/help`, không cần đăng nhập, dùng được khi ngoại tuyến).
- Danh sách câu hỏi dạng thu gọn; chạm một câu thì mở câu trả lời, mở câu khác thì câu cũ đóng, chạm lại thì đóng. Trình đọc màn hình nghe trạng thái mở/đóng.
- Chỉ nêu tính năng chạy được ở bản release: ngoại tuyến, thùng rác, ngày đầu tuần, cỡ chữ, giao diện sáng/tối. Không nhắc sinh trắc học, đồng bộ máy chủ, liên kết mời cho tới khi các tính năng đó nối xong (test khóa danh sách từ cấm).
- Phần "Hỗ trợ": chạm dòng "Gửi email cho hỗ trợ" sao chép địa chỉ và báo "Đã sao chép địa chỉ email hỗ trợ". Địa chỉ lấy từ `AppEnv.supportEmail` theo flavor: dev/staging dùng địa chỉ thử; prod để trống (null) cho tới khi có địa chỉ thật, khi đó ẩn cả phần Hỗ trợ ở Trợ giúp và dòng email ở Về ứng dụng.
- Dữ liệu: danh sách tĩnh `helpFaq` trong `help_faq.dart`; không lưu gì, không qua outbox.

## Ảnh chụp
Một câu đang mở (ảnh chụp ở flavor dev nên còn thấy dòng email thử).

![Trợ giúp (sáng)](screenshots/light.png)
![Trợ giúp (tối)](screenshots/dark.png)

## Kiểm thử
- `app/test/settings/help_page_test.dart`: mục catalog có route, không cần đăng nhập; dữ liệu (≥5 câu, có nội dung, không trùng, không nhắc tính năng chưa chạy); mở đầu chỉ hiện câu hỏi; mở/đóng một câu mỗi lần; trạng thái expanded trong semantics; sao chép email (theo `AppEnv.dev`); bản prod ẩn dòng email; chữ 200% không tràn.
- `app_env_test.dart`: prod không dùng địa chỉ `.example`; dev/staging có địa chỉ. `about_page_test.dart`: prod ẩn dòng email.

## Ghi chú / việc còn lại
- Prototype chưa có màn riêng nên dùng thẻ giống màn Về ứng dụng. Nội dung 5 câu hỏi là bản nháp, chủ dự án chỉnh khi có trang hỗ trợ thật.
- Trang pháp lý (`legal_page.dart`) vẫn ghi cứng cùng địa chỉ giữ chỗ, chưa sửa trong PR này.
- TODO: mở email/trang hỗ trợ thật (cần `url_launcher`), tìm trong câu hỏi, đa ngôn ngữ (chuỗi tiếng Việt cứng, chờ i18n).
