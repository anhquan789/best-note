# Tài khoản và đăng nhập

> Nhánh: `feat/account-page` · Ngày: 2026-12-04 · PR: sẽ ghi sau khi mở

## Mục tiêu
Người dùng xem mình đang đăng nhập bằng tài khoản nào (tên, email, Google hay Apple) và biết tài khoản không có mật khẩu riêng.

## Cách hoạt động
- Cài đặt › Tài khoản › **Tài khoản và đăng nhập** (`/settings/account`).
- Hiện chữ cái đầu của tên (viết hoa), tên, email, nhãn "Đăng nhập bằng Google/Apple" và ghi chú "không có mật khẩu riêng để đổi".
- `currentAccountProvider` đọc `AuthRepository.currentUser`. Bản release chưa nối Firebase nên repository ném `UnimplementedError`; provider bắt lỗi đó và trả null → màn hiện "Bạn chưa đăng nhập." thay vì sập.
- Chỉ đọc; không có nút đăng xuất ở đây (màn Cài đặt đã có hàng "Đăng xuất").

## Ảnh chụp
Chụp ở bản debug với đăng nhập giả (Quân Phạm / Google).

![Tài khoản (sáng)](screenshots/light.png)
![Tài khoản (tối)](screenshots/dark.png)

## Kiểm thử
- `app/test/settings/account_page_test.dart`: mục catalog có route; provider trả người dùng / null khi chưa đăng nhập / null khi repository ném lỗi; màn Google và Apple (nhãn, chữ cái đầu viết hoa); chưa đăng nhập; chữ 200% với tên và email rất dài.

## Ghi chú / việc còn lại
- Prototype `set-account.html` còn: vòng "sức khỏe tài khoản", danh sách phiên đăng nhập, liên kết thêm nhà cung cấp, xóa tài khoản — cần Firebase Auth thật nên chưa làm (ghi TODO ở `account_page.dart`).
- Chuỗi tiếng Việt cứng (chờ i18n).
