# Q276: giờ làm việc

Cài đặt → Lịch → "Giờ làm việc": chọn giờ bắt đầu và kết thúc, chỉnh từng 30 phút bằng nút (có nhãn cho trình đọc màn hình). Kết thúc luôn sau bắt đầu; nút khóa khi chạm giới hạn.

- Lưu trên máy (`pref.cal.workHours`); dữ liệu hỏng về 9:00–18:00.
- Lịch Ngày và Tuần tô nền khung giờ bằng `primarySoft` pha nhạt (token `workBandOpacity` / `--work-band-opacity`), mặc định 9:00–18:00 nên ảnh golden của hai màn này đổi.
- Giờ làm việc là giờ đồng hồ của múi giờ đang xem: đổi múi giờ hay ngày đổi giờ thì dải nền vẫn ở đúng các vạch giờ đó.
- Chỉ ảnh hưởng máy này; đồng đội không thấy.

Chuỗi mới chờ chủ dự án duyệt: `settingsCalWork*` (8 chuỗi, vi/en/ja).

| Sáng | Tối |
|---|---|
| ![](screenshots/cai-dat-sang.png) | ![](screenshots/cai-dat-toi.png) |
| ![](screenshots/lich-ngay-sang.png) | ![](screenshots/lich-ngay-toi.png) |
| ![](screenshots/lich-tuan-sang.png) | ![](screenshots/lich-tuan-toi.png) |

Sửa kèm theo review: số ngày "hôm nay" trên nền hổ phách dùng `onAccent` (trước đây ở chế độ tối là chữ gần trắng).
