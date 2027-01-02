# Q267: mở lại app vào đúng không gian đang dùng

Trước đây mở lại app luôn về không gian cá nhân. Nay không gian chung đang mở được nhớ theo từng tài khoản trên máy. Không đổi giao diện nên không có ảnh.

- Khôi phục được cả khi không có mạng.
- Vai đúng ngay từ lần đọc đầu: dùng vai đã nhớ; có mã mà chưa có vai thì chỉ xem. Danh sách về thì theo vai mới của máy chủ.
- Bị gỡ hoặc không gian đã xóa: về cá nhân kèm câu báo sẵn có.
- Đăng xuất hoặc đổi tài khoản: không thấy lựa chọn của người trước.

## Phát hiện bị gỡ khi đồng bộ tắt

Đồng bộ mặc định tắt nên bộ đồng bộ không xác nhận được việc bị gỡ. Khi không gian đang mở vắng khỏi danh sách, app hỏi thẳng `workspaces/{wid}/members/{uid}`; chỉ kết luận bị gỡ khi đọc được và không còn tài liệu, hoặc bị từ chối quyền. Lỗi mạng thì giữ nguyên. Bước này không xóa dữ liệu trên máy.

Chưa thử trên máy thật.
