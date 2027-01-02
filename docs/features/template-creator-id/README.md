# Q281: người tạo mẫu là mã người dùng

Trước đây `createdBy` của mẫu là chữ giao diện "Bạn"/"You"/"あなた" và được gửi lên máy chủ.
Nay là uid; chưa đăng nhập thì để rỗng. Khi đưa dữ liệu trên máy vào tài khoản, giá trị rỗng và ba chữ cũ thành uid.

Mẫu đã đồng bộ lên máy chủ trước bản sửa vẫn mang chữ cũ (chưa màn nào hiện người tạo). Không đổi giao diện, không chuỗi mới, không cần deploy.

## Rà payload khác
Tác giả, người xóa, người bình luận, người được giao, người được mời và `updatedBy` đều là mã. Chữ giao diện còn gửi lên chỉ là **nội dung**
(tên và mô tả mặc định, hậu tố "(bản sao)", tên không gian cá nhân), theo ngôn ngữ lúc tạo.
