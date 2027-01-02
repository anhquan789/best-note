# Màn xác nhận chuyển quyền cho thấy người nhận

> Nhánh: `fix/transfer-show-target` · Ngày: 2026-12-25

## Mục tiêu
Chuyển quyền chủ không tự lấy lại được, nên trước khi giữ nút phải thấy rõ đang giao cho ai, kể cả khi người đó chưa đặt tên.

## Cách hoạt động
- Đầu màn có thẻ "Người nhận quyền chủ": ảnh đại diện, tên (hoặc "Chưa đặt tên"), vai hiện tại, và email nếu có (không có thì ẩn dòng).
- Từ hai thành viên chưa đặt tên trở lên (không tính chủ sở hữu) mà người nhận là một trong số đó: khóa nút giữ, nêu lý do và nhờ người đó đặt tên trong Hồ sơ.
- Trình đọc màn hình đọc cả thẻ thành một mục, trước nút giữ.

## Ảnh chụp
![Có email (sáng)](screenshots/email-light.png)
![Có email (tối)](screenshots/email-dark.png)
![Không email (sáng)](screenshots/no-email-light.png)
![Không email (tối)](screenshots/no-email-dark.png)
![Bị khóa (sáng)](screenshots/locked-light.png)
![Bị khóa (tối)](screenshots/locked-dark.png)

## Kiểm thử
`app/test/workspace/transfer_target_test.dart`: ba ngôn ngữ, có và không email, khóa và không khóa, thứ tự đọc, 300 px và chữ 200%.

## Ghi chú / việc còn lại
Máy chủ cố ý không lưu email thành viên (`functions/src/profile.ts`), nên với không gian chung thật thẻ không có dòng email.
