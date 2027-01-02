# Nút xin lời mời mới gửi thật

> Nhánh: `fix/invite-ask-honest` · Ngày: 2026-12-26 · Q284

## Mục tiêu
App không báo "đã nhắn" khi chưa gửi gì.

## Cách hoạt động
- Ở lời mời hết hạn hoặc bị thu hồi, nút mở bảng chia sẻ của máy với câu soạn sẵn xin lời mời mới.
- Chỉ khi người dùng chọn nơi nhận mới đổi thành "Đã chia sẻ lời nhắn". Đóng bảng (hay nền tảng không cho biết kết quả) thì giữ nguyên nút; lỗi nền tảng thì báo ngay dưới nút.
- `SharePort.shareText` nay trả `bool`.

## Ảnh chụp
Ảnh dựng bằng test widget với phông của ứng dụng (không phải ảnh simulator, không có bảng chia sẻ của hệ điều hành).

![Trước khi gửi, sáng](screenshots/truoc-khi-gui-sang.png)
![Trước khi gửi, tối](screenshots/truoc-khi-gui-toi.png)
![Đã chia sẻ, sáng](screenshots/da-chia-se-sang.png)
![Đã chia sẻ, tối](screenshots/da-chia-se-toi.png)

## Kiểm thử
- `app/test/workspace/join_ask_test.dart`.

## Ghi chú / việc còn lại
- Chưa thử bảng chia sẻ thật trên máy; bản phát hành hiện cũng chưa tới được hai trạng thái này.
