# Q274: một thay đổi lỗi không giữ cả hàng đợi

Trước đây mọi lỗi khi gửi đều dừng cả lượt đồng bộ, nên một thay đổi luôn lỗi làm mọi thay đổi khác không lên được và không tải về được.

- Lỗi mạng: như cũ (hẹn lại, dừng lượt), không bao giờ vì thế mà bị từ chối.
- Lỗi khác: chỉ hoãn bản ghi đó (giữ đúng thứ tự trong bản ghi); bản ghi khác vẫn gửi, vẫn tải về. Trạng thái đồng bộ vẫn báo lỗi kèm chi tiết.
- Sau 8 lần liên tiếp (khoảng 10 phút) thao tác vào mục bị từ chối (`unexpected_error`), còn nguyên nội dung; "Giữ bản của tôi" gửi lại từ đầu.
- Mã máy chủ tạm thời `cancelled`, `internal`, `resource-exhausted` được coi như mất mạng.

Lưu ý: bình luận của một ghi chú đang bị hoãn lần tạo vẫn được gửi (bản ghi khác) và có thể bị Rules từ chối; nội dung nằm ở mục bị từ chối.

Chuỗi mới chờ chủ dự án duyệt: `syncRejReasonUnexpected`. Không đổi bố cục nên không có ảnh. Không cần deploy.
