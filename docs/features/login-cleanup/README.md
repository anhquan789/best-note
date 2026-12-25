# Dọn màn đăng nhập cũ

> Nhánh: `feat/login-cleanup` · Ngày: 2026-12-25 · PR: vào `staging`

## Mục tiêu
Bỏ phần còn sót của form đăng nhập cũ: màn "phiên hết hạn" dùng dữ liệu thật (không còn email giả/logo Google cứng) và màn đăng nhập chỉ còn một khối nút Google/Apple.

## Cách hoạt động
- **Phiên hết hạn** (`session_expired_page.dart`): hiện "Tiếp tục với" + email thật và nhà cung cấp (Google/Apple) của tài khoản vừa hết phiên (`expiredAccountProvider`, nhớ qua `LastUserAware.lastUser`). Bấm → `reauthenticate()` thật rồi vào `/notes`; hủy thì ở lại, im lặng; lỗi thì báo (`expired-error`). Tài khoản mật khẩu/chưa biết tài khoản: chỉ có "Dùng cách đăng nhập khác".
- Không còn số liệu ghi cứng ("2 thay đổi", "lúc 14:02"): app không biết thì không nêu.
- Mở lại app rồi mới hết phiên vẫn đăng nhập lại được bằng đúng nhà cung cấp.
- Màu và logo nút qua `BrandPalette` + `ProviderButton.mark()/appleMark()`, không hardcode.
- **Màn đăng nhập** (nhánh giả debug/test): bỏ hai nút trần trùng lặp và dòng `authLoginNoPassword`; dùng chung `ProviderSignInSection(withDivider: false)`. Nhánh Firebase vẫn là `EmailAuthForm` + `ProviderSignInSection`.
- Khả dụng nhà cung cấp qua `providerAvailabilityProvider` (không Firebase → khả dụng).
- Ảnh cũ ở `auth-firebase-email` và `login-local-mode-honest` được ghi chú là lỗi thời (README còn tham chiếu nên không xóa).
- Xóa khóa ARB `authLoginNoPassword`.

## Ảnh chụp
![Google (sáng)](screenshots/session-expired-google-light.png)
![Google (tối)](screenshots/session-expired-google-dark.png)
![Apple (sáng)](screenshots/session-expired-apple-light.png)
![Apple (tối)](screenshots/session-expired-apple-dark.png)

## Kiểm thử
- `app/test/auth/session_expired_real_test.dart`, `app/test/auth/login_single_form_test.dart`
- Ca biên: hủy im lặng, lỗi mạng, tài khoản mật khẩu, en/ja tối chữ 200%.

## Ghi chú / việc còn lại
- `ProviderButton.mark()` còn có thể tái dùng ở màn xác nhận xóa tài khoản.
