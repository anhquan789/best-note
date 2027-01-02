# Bỏ lời nhắc, bỏ giờ, tắt lặp phải đồng bộ (tìm thấy ở Q275)

Máy chủ ghi kiểu gộp, còn payload bỏ hẳn khóa khi giá trị rỗng, nên máy khác vẫn giữ: lời nhắc đã bỏ của việc, giờ đã bỏ của việc, lặp đã tắt của sự kiện.
Đường đồng bộ nay gửi `null` tường minh (`taskSyncPayload`, `eventSyncPayload`); xuất JSON không đổi.

Thay đổi đã bỏ TRƯỚC bản sửa vẫn còn giá trị cũ trên máy chủ; sửa lại việc/sự kiện đó một lần thì đúng.

Không đổi giao diện, không có chuỗi mới, không cần deploy (Rules nhận `null`, đã kiểm trên emulator).
