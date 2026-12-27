# Hồ sơ ở cỡ chữ lớn (200%)

> Nhánh: `fix/large-text-profile` · Ngày: 2026-12-27 · PR: Q231

## Mục tiêu
Ở cỡ chữ 200%, màn Hồ sơ không cắt "Tiếng Việt" thành "Tiếng" và chữ trong ô nhập không sát mép.

## Cách hoạt động
- Ô tên, email, múi giờ: `height` cố định → `minHeight` (cùng giá trị nên 100% không đổi) + đệm dọc.
- Thanh chọn ngôn ngữ: `minHeight` + `IntrinsicHeight`; tên ngôn ngữ xuống dòng, ba nút bằng chiều cao.
- Huy hiệu vai trò/nhà cung cấp: chữ `Flexible` (cột hẹp 300 px tràn 1 px).

## Ảnh chụp (200%, vi)
![Sáng](screenshots/profile-200-light.png)
![Tối](screenshots/profile-200-dark.png)

## Kiểm thử
- `app/test/profile/profile_large_text_test.dart`: 200% × 402/300 px × vi/en/ja × sáng/tối: tên ngôn ngữ nằm gọn trong nút, ô nhập có đệm ≥ 4, không tràn; 100% giữ 46.

## Ghi chú / việc còn lại
- Quét cùng kiểu chiều cao cố định ở màn auth khác (chưa sửa, ngoài phạm vi): `legal_page.dart:191` (thanh mục lục `d52`), `welcome_page.dart:49` (`d56`), `delete_info_page.dart:72` (`d54`), `choose_page.dart` (`touch`).
- Golden `profile_*_200` đổi theo; cần sinh lại trên Linux (xem PR).
