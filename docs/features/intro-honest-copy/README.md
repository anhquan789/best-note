# Trang giới thiệu nói đúng điều app làm được

> Nhánh: `fix/intro-honest-copy` · Ngày: 2026-12-25 · Issue: #605

## Mục tiêu
Người mới không bị hứa đồng sửa thời gian thực, thứ app chưa có.

## Cách hoạt động
Trang 1: "Cả team dùng chung ghi chú" — "Bật đồng bộ là mọi người trong không gian thấy cùng một bản." (đồng bộ mặc định tắt nên câu phải nói rõ) Bỏ nhãn "2 người đang xem", giữ hình đại diện. Đổi lại khi đồng sửa (R4) xong.
Trang 3 và dòng "Chỉ xem" trong trình soạn cũng bỏ lời hứa tự đồng bộ, thời gian thực.
Màn chào: "cùng viết" đổi thành "dùng chung ghi chú".

## Ảnh chụp
![Trang 1 (sáng)](screenshots/intro_light_100.png)
![Trang 1 (tối)](screenshots/intro_dark_100.png)

![Màn chào (sáng)](screenshots/welcome_light_100.png)
![Màn chào (tối)](screenshots/welcome_dark_100.png)

## Kiểm thử
- `app/test/auth/intro_honest_copy_test.dart`: vi/en/ja.
