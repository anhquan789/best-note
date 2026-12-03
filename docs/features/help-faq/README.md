# Trợ giúp (câu hỏi thường gặp)

> Nhánh: `feat/help-faq` · Ngày: 2026-12-04 · PR: sẽ ghi sau khi mở

## Mục tiêu
Người dùng tự tìm câu trả lời cho các thắc mắc phổ biến và lấy được địa chỉ email hỗ trợ khi cần liên hệ.

## Cách hoạt động
- Luồng chính: Cài đặt › Hỗ trợ › **Trợ giúp** (`/settings/help`, không cần đăng nhập, dùng được khi ngoại tuyến).
- Danh sách câu hỏi dạng thu gọn; chạm một câu thì mở câu trả lời, mở câu khác thì câu cũ đóng, chạm lại thì đóng. Trình đọc màn hình nghe trạng thái mở/đóng.
- Phần "Hỗ trợ": chạm dòng "Gửi email cho hỗ trợ" sao chép `support@teamnotes.example` và báo "Đã sao chép địa chỉ email hỗ trợ" (giống màn Về ứng dụng; hằng số email nay dùng chung ở `SettingsStrings.supportEmail`).
- Dữ liệu: danh sách tĩnh `helpFaq` trong `help_faq.dart`; không lưu gì, không qua outbox.

## Ảnh chụp
Câu hỏi đầu đang mở.

![Trợ giúp (sáng)](screenshots/light.png)
![Trợ giúp (tối)](screenshots/dark.png)

## Kiểm thử
- `app/test/settings/help_page_test.dart`: mục catalog có route, không cần đăng nhập; dữ liệu (≥5 câu, có nội dung, không trùng); mở đầu chỉ hiện câu hỏi; mở/đóng một câu mỗi lần; trạng thái expanded trong semantics; sao chép email; chữ 200% không tràn.
- `about_page_test.dart` hiện có vẫn qua sau khi chuyển hằng số email.

## Ghi chú / việc còn lại
- Prototype chưa có màn riêng nên dùng thẻ giống màn Về ứng dụng. Nội dung 6 câu hỏi là bản nháp, chủ dự án chỉnh khi có trang hỗ trợ thật.
- TODO: mở email/trang hỗ trợ thật (cần `url_launcher`), tìm trong câu hỏi, đa ngôn ngữ (chuỗi tiếng Việt cứng, chờ i18n).
