# Xóa tài khoản: xử lý không gian bằng dữ liệu thật

> Nhánh: `fix/delete-account-real-steps` · Ngày: 2026-12-25 · Issue #631

## Mục tiêu
Bước "chuyển quyền hoặc xóa không gian" trước đây là màn mẫu: không gian bịa, nút không làm gì.

## Cách hoạt động
- Liệt kê đúng không gian chung mình đang làm chủ. Không gian đang chờ xóa chỉ được nhắc.
- "Chuyển quyền" và "Xóa không gian" chuyển sang đúng không gian rồi mở màn thật; quay lại thì đọc lại danh sách. Chuyển quyền xong tự về bước này.
- Không còn gì cần xử lý: bước thông tin đi thẳng tới xác nhận.
- Không kiểm được (mất mạng...): báo và cho thử lại, không coi là "không có". Máy chủ vẫn là nơi chặn cuối.
- "Xuất dữ liệu trước" mở màn xuất dữ liệu (#633).
- Email hiện là của người đang đăng nhập; không có thì ẩn. Bỏ các tên mẫu và 12 chuỗi không còn dùng.

## Câu chữ mới hoặc đổi (chờ chủ dự án duyệt)
- `authDelInfo2Text`: "Bạn rời mọi không gian chung. Không gian bạn làm chủ phải chuyển quyền hoặc xóa trước (bước tiếp theo)."
- `authDelInfoAccount`: "Bạn đang xóa tài khoản {email}."
- `authDelOwnerLoadFail`: "Chưa kiểm tra được không gian bạn đang làm chủ. Cần có mạng để tiếp tục."
- `authDelInfo3Text`, `authDelInfo5Text`, `authLegalP4Text`: bỏ ghi chú nội bộ ("giả định, chờ chốt"...); tên sau khi xóa ghi đúng như app hiện ("Thành viên cũ").

## Ảnh chụp
![Còn việc (sáng)](screenshots/owner-light.png)
![Còn việc (tối)](screenshots/owner-dark.png)
![Không tải được (sáng)](screenshots/owner-error-light.png)
![Không tải được (tối)](screenshots/owner-error-dark.png)

## Kiểm thử
`app/test/auth/delete_real_steps_test.dart`: vi/en/ja, mở màn thật, cập nhật khi quay lại, bỏ qua bước, lỗi tải, chuyển quyền rồi quay về.

## Ghi chú / việc còn lại
- Xóa tài khoản khi đang mở không gian mình không làm chủ: màn Xuất dữ liệu chỉ cho chủ sở hữu, sẽ báo không đủ quyền.
- Chưa thử trên thiết bị với Firebase và Functions thật (cần chủ dự án).
