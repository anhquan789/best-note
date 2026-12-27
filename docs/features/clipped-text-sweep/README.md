# Quét chữ bị cắt ở mọi màn (200%, 300 px, 402 px)

> Nhánh: `test/clipped-text-sweep` · Ngày: 2026-12-27 · Q347 (xếp chồng trên #746)

## Test
`app/test/a11y/large_text_pages_test.dart`: duyệt MỌI route của `router` ở vi, en, ja; cỡ chữ 200%; rộng 300 px và 402 px. Đo mọi đoạn chữ bị ép thấp hơn chiều cao nó cần hoặc bị cắt theo số dòng, rồi liệt kê `[ngôn ngữ độ-rộng] route: "chữ"`. Còn chữ cắt thì test đỏ.
Dùng chung `test/support/cut_texts.dart` và `test/support/route_sweep.dart`.

Không tính (có lý do, trong mã test):
- Chữ người dùng đặt (tên, nội dung mẫu): được rút gọn có chủ ý.
- Gợi ý/nhãn của ô nhập MỘT dòng: gõ vào là mất.
- Chữ cái đại diện và số thứ tự trong hình tròn cố định (`Q`, `S`, `Aa`, `1`, `2`, `3`).

## Đã sửa (đều do giới hạn dòng hoặc chiều cao cố định)
- Thanh tiêu đề màn con (`SubpageBar`, `SubpageScaffold`, màn xóa tài khoản, thư viện, thành viên, thông báo, hồ sơ): chiều cao tối thiểu thay vì cố định; tiêu đề xuống dòng.
- Dải 7 ngày (ngày, tuần): chữ trong ô chặn 1.3 lần như lưới tháng.
- Thông báo, mẫu ghi chú, thư mục thông minh, tiêu đề ngày, lịch danh sách, hồ sơ (múi giờ, email), chào mừng, xóa tài khoản: bỏ `maxLines`/`ellipsis` ép cắt chữ cố định.
- Báo cáo nội dung: nhãn ghi chú thành chữ riêng (nhãn trong ô bị cắt).

## Kiểm tra
Test ba ngôn ngữ xanh. Ảnh chuẩn (golden) của vài màn có thể đổi do thanh tiêu đề cao hơn ở chữ lớn: Tech Lead sinh lại trên Linux nếu CI báo.

## Sửa khi review
- Thông báo: chữ do người khác viết vẫn chặn số dòng (tiêu đề 6, nội dung 10), không để dài vô hạn.
- Chào mừng: ở cỡ thường "Ngôn ngữ" và "Đổi ngôn ngữ" vẫn nằm một hàng; hết chỗ mới xuống hàng.
- Báo cáo nội dung: nhãn ngoài ô được gộp trợ năng nên trình đọc màn hình vẫn đọc tên ô.
- Sinh lại ảnh chuẩn `key_notifications_*` và `profile_*_200` trên Linux.
