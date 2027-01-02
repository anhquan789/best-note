# Thành viên chưa có tên không còn để chỗ trống giữa câu

> Nhánh: `fix/member-dialog-empty-name` · Ngày: 2026-12-25

## Mục tiêu
Hộp thoại gỡ thành viên, đổi vai và chuyển quyền đọc được trọn câu khi người kia chưa đặt tên hiển thị.

## Cách hoạt động
- Không có tên thì câu dùng "thành viên này" / "this member" / "このメンバー", viết hoa khi đứng đầu câu.
- Không bao giờ lấy email thay tên. Dòng email dưới ảnh đại diện vẫn chỉ hiện với người được xem như trước.
- Áp dụng cho: gỡ thành viên (hỏi và báo xong), bảng đổi vai, thông báo đổi vai, vai bị đổi ở nơi khác, chuyển quyền chủ.

## Ảnh chụp
![Gỡ thành viên (sáng)](screenshots/remove-light.png)
![Gỡ thành viên (tối)](screenshots/remove-dark.png)
![Chuyển quyền (sáng)](screenshots/transfer-light.png)
![Chuyển quyền (tối)](screenshots/transfer-dark.png)

## Kiểm thử
`app/test/members/unnamed_member_test.dart`: bốn luồng trên, ba ngôn ngữ, bảng gỡ không có ký tự `@`.

## Ghi chú / việc còn lại
Không.
