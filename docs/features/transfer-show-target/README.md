# Màn xác nhận chuyển quyền cho thấy người nhận

> Nhánh: `fix/transfer-show-target` · Ngày: 2026-12-25

## Mục tiêu
Chuyển quyền chủ không tự lấy lại được, nên trước khi giữ nút phải thấy rõ đang giao cho ai, kể cả khi người đó chưa đặt tên.

## Cách hoạt động
- Đầu màn có thẻ "Người nhận quyền chủ": ảnh đại diện, tên (hoặc "Chưa đặt tên"), email, vai hiện tại.
- Không có email thì ghi rõ là không có gì để đối chiếu và nhắc kiểm lại.
- Trình đọc màn hình đọc cả thẻ thành một mục, trước nút giữ.

## Ảnh chụp
![Có email (sáng)](screenshots/email-light.png)
![Có email (tối)](screenshots/email-dark.png)
![Không email (sáng)](screenshots/no-email-light.png)
![Không email (tối)](screenshots/no-email-dark.png)

## Kiểm thử
`app/test/workspace/transfer_target_test.dart`: ba ngôn ngữ, có và không email, thứ tự đọc, 300 px và chữ 200%.

## Ghi chú / việc còn lại
Danh sách thành viên trên máy chủ (`CloudMembersRepository`) chưa trả email (`TODO(M1)` trong `member.dart`), nên với dữ liệu thật hiện thẻ luôn hiện câu "chưa có email". Muốn đối chiếu bằng email cần đưa email vào dữ liệu thành viên theo đúng quyền xem.
