# Q272: tăng độ tương phản

Công tắc "Tăng độ tương phản" ở Cài đặt → Cỡ chữ và trợ năng.

- Chữ phụ đạt ≥ 7:1 và đường viền đạt ≥ 3:1 trên mọi nền, cả sáng và tối. Màu chính, màu nền và màu trạng thái không đổi.
- Bật tắt áp dụng ngay, lưu trên máy.
- Cộng với thiết lập của hệ điều hành: máy bật tăng tương phản thì app theo dù công tắc tắt. Flutter chỉ nhận được thiết lập này trên iOS;
  trên Android người dùng bật công tắc trong app.
- Tắt cả hai thì giao diện như cũ (không đổi golden nào).
- Token: `AppTokens.lightHighContrast`/`darkHighContrast` và `--hc-*` trong `tokens.css` (bật bằng `data-contrast="high"` hoặc `prefers-contrast: more`).

Chuỗi mới chờ chủ dự án duyệt: `settingsA11yContrast`, `settingsA11yContrastHint`.

Sửa kèm: bài kiểm thứ tự đọc (`semantics_audit_test.dart`) không còn đếm công tắc đã gộp vào hàng thành nút riêng.

| Sáng | Tối |
|---|---|
| ![](screenshots/co-chu-sang.png) | ![](screenshots/co-chu-toi.png) |
