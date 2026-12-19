# Đa ngôn ngữ phần còn lại, đợt 6: Xác thực (Q56)

> Nhánh: `feat/i18n-rest-auth` · Ngày: 2026-12-09 · PR: xem PR của nhánh này

Hàng đợi Q56, WP-18 lát 4, đợt 6 (sau #222). **Q56 chưa hoàn tất.**

Màn hình: Chào mừng, Đăng nhập, Đồng ý đo lường, Giới thiệu, Chọn không gian, Hết phiên, Hồ sơ, Pháp lý và hỗ trợ, bốn bước Xóa tài khoản (thông tin, chủ sở hữu, xác nhận, hoàn tất).

## Mục tiêu
Chuyển toàn bộ chữ cứng của `lib/features/auth` (khoảng 200 chuỗi) sang ARB vi/en/ja, không đổi hành vi (tiếng Việt giữ nguyên).

## Cách hoạt động
- Thêm khóa tiền tố `auth*` vào `app/lib/l10n/app_{vi,en,ja}.arb`. Số nhiều "Còn N việc cần xử lý" dùng ICU `plural` cho tiếng Anh; câu "bạn đồng ý với … và …" ở màn Đăng nhập tách thành đầu/nối/đuôi để tiếng Nhật đặt đúng thứ tự.
- Các danh sách `static const` có chữ (giới thiệu, đồng ý, pháp lý, xóa tài khoản) thành getter/hàm theo ngôn ngữ; từ xác nhận "XÓA" đổi theo ngôn ngữ (DELETE / 削除).
- Dữ liệu minh họa (tên người, không gian, ghi chú mẫu ở slide giới thiệu) cũng nằm trong ARB.
- Sửa kèm: nút Google ở màn Hết phiên có chiều cao cố định 54 nên tràn ở chữ 200%; nay là chiều cao tối thiểu.

## Ảnh chụp
Tiếng Nhật (`ja`), iPhone 17 Pro, sáng và tối: Xử lý không gian (xóa tài khoản), Hồ sơ, Pháp lý.
![Xóa tài khoản, chủ sở hữu (ja, sáng)](screenshots/delete-owner-ja-light.png)
![Xóa tài khoản, chủ sở hữu (ja, tối)](screenshots/delete-owner-ja-dark.png)
![Hồ sơ (ja, sáng)](screenshots/profile-ja-light.png)
![Hồ sơ (ja, tối)](screenshots/profile-ja-dark.png)
![Pháp lý (ja, sáng)](screenshots/legal-ja-light.png)
![Pháp lý (ja, tối)](screenshots/legal-ja-dark.png)

## Kiểm thử
- `features_no_hardcoded_strings_test.dart`: quét thêm `lib/features/auth` (miễn riêng dòng tên ngôn ngữ tự gọi ở `welcome_page`, `profile_page`).
- `auth_ja_test.dart`: số nhiều/từ xác nhận/câu ghép ở ba ngôn ngữ; 13 route xác thực đúng chữ ja và **không tràn ở chữ 200% và giao diện tối**.

## Việc còn lại của Q56
`editor` (~400 chuỗi), `sync`, `gcal`, `workspace/` (tạo, tham gia); nhãn vai trò; tầng `data/`; thanh điều hướng dưới (ảnh trên còn nhãn tiếng Việt); `repeat_text.dart`. Bản dịch en/ja là bản nháp, cần người bản ngữ rà lại trước khi phát hành.
