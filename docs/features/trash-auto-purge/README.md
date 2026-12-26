# Q264: tự xóa hẳn ghi chú cá nhân quá 30 ngày trong thùng rác

Giao diện hứa "giữ 30 ngày rồi tự xóa hẳn" nhưng trước đây không nơi nào xóa: ghi chú quá hạn chỉ bị ẩn khỏi Thùng rác, dữ liệu vẫn nằm trên máy. Không đổi giao diện nên không có ảnh.

- Chạy khi mở app và khi sang ngày mới (`TrashAutoPurge`, ngày do `DayWatcher` báo).
- Chỉ không gian cá nhân (DB gốc), dù đang mở không gian nào. Không gian chung để Q265.
- Đi qua đường xóa hẳn của Thùng rác (`DriftTrashRepository`): tệp đính kèm, liên kết sự kiện, bình luận, outbox. Ghi chú không có lời nhắc riêng.
- Kiểm lại trong giao dịch xóa: còn ở thùng rác, đã đủ 30 ngày (so `expiresAt`), không còn gì chờ xử lý.
- Lỗi một ghi chú không chặn ghi chú khác; không chặn mở app.

## Thao tác đang chờ gửi

Xung đột hoặc bị từ chối: luôn giữ. Đang chờ: chỉ giữ khi đồng bộ đang chạy. Với khách, người chưa đồng ý, bản không có máy chủ và người để đồng bộ tắt (mặc định), thao tác nằm mãi trong hàng đợi, nên nếu cũng giữ thì ghi chú không bao giờ hết hạn.

## Chốt đồng hồ máy

Lần này bị bỏ qua và "giữ" 24 giờ khi: chưa có lần mở trước, giờ lùi quá 1 giờ, hoặc nhảy tới quá 3 ngày. Sau 24 giờ mà giờ vẫn đi tới thì chạy, nên người mở app thưa vẫn được dọn ở lần mở sau.

Giới hạn: đồng hồ sai về tương lai và giữ nguyên sai hơn 24 giờ qua hai lần mở thì chốt này không phát hiện được. Giờ lệch dưới 3 ngày có thể làm xóa sớm tối đa chừng đó.

## Giới hạn khác

Nếu máy khác vừa khôi phục ghi chú mà máy này chưa kéo về, thao tác xóa mang revision cũ và máy chủ sẽ báo xung đột thay vì xóa.

Chưa thử trên máy thật.
