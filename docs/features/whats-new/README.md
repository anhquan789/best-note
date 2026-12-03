# Có gì mới (ghi chú phát hành)

> Nhánh: `feat/whats-new` · Ngày: 2026-12-04 · PR: sẽ ghi sau khi mở

## Mục tiêu
Người dùng xem danh sách các bản phát hành và thay đổi chính của từng bản; bản đang chạy có nhãn "Bạn đang dùng".

## Cách hoạt động
- Luồng chính: Cài đặt › Hỗ trợ › **Có gì mới** (`/settings/whatsnew`, không cần đăng nhập, dùng được khi ngoại tuyến vì dữ liệu nằm trong app).
- Mỗi bản là một thẻ: số phiên bản, ngày, danh sách mục thay đổi. Mới nhất đứng đầu.
- Nhãn "Bạn đang dùng" gắn vào bản có số phiên bản trùng `appInfoProvider.version`; nếu không bản nào trùng thì không gắn nhãn.
- Dữ liệu: danh sách tĩnh `releaseNotes` trong `release_notes.dart`; không lưu gì, không qua outbox.

## Ảnh chụp
![Có gì mới (sáng)](screenshots/light.png)
![Có gì mới (tối)](screenshots/dark.png)

## Kiểm thử
- `app/test/settings/whats_new_page_test.dart`: mục catalog có route và không cần đăng nhập; dữ liệu (không trống, mới nhất trước, phiên bản không trùng, mỗi bản có mục); hiển thị từng bản; nhãn chỉ ở bản đang dùng; không nhãn khi phiên bản lạ; chữ 200% không tràn.

## Ghi chú / việc còn lại
- Prototype chưa có màn riêng cho "Có gì mới" nên bố cục dùng thẻ giống màn Về ứng dụng. Nội dung hai bản hiện có là bản nháp, chủ dự án chỉnh khi phát hành thật.
- Chưa có đa ngôn ngữ cho nội dung ghi chú (chờ i18n); chuỗi tiếng Việt cứng.
