# Rung và âm thanh thao tác theo đúng cài đặt (Q257)

**Lỗi:** tắt "Rung phản hồi" không có tác dụng; "Âm thanh thao tác" được lưu nhưng không nơi nào phát tiếng.

**Sửa:**
- `hapticsProvider` đọc `defHaptics`; ô trong Cài đặt nhanh cũng theo cài đặt. "Thử rung" vẫn rung.
- "Âm thanh thao tác" bật thì phát âm bấm của hệ thống (`SystemSound.click`, không thêm gói) khi tích việc, hoàn tất và xóa; theo chế độ im lặng / âm chạm của máy.
- Vuốt một dòng ghi chú: rung (và phát tiếng nếu bật) một lần khi chạm ngưỡng, đúng như câu gợi ý.

**Ngoài phạm vi, chưa sửa:** rung và tiếng do hệ thống tự phát khi chạm, giữ (InkWell) không theo cài đặt này.

**Kiểm:** `app/test/core/haptics_setting_test.dart`. Chưa thử trên máy thật. Giao diện không đổi.

| Sáng | Tối |
| --- | --- |
| ![](screenshots/phan-hoi-sang.png) | ![](screenshots/phan-hoi-toi.png) |
