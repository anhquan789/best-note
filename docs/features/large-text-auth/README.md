# Màn đăng nhập/pháp lý ở cỡ chữ 200%

> Nhánh: `fix/large-text-auth` · Ngày: 2026-12-27 · PR: Q342

## Mục tiêu
Quét bốn chỗ ghi ở #739 (chiều cao cố định) và sửa những chỗ thật sự cắt chữ hoặc tràn ở cỡ chữ 200%.

## Kết quả quét (test đo thật: `app/test/auth/large_text_auth_test.dart`, 200% × 402/300 px × vi/en/ja × sáng/tối)
| Chỗ | Thật sự lỗi? | Xử lý |
|---|---|---|
| `legal_page.dart` tiêu đề và ba tab | **Có**: "Quyền riêng tư"/"Điều khoản" bị ép 44 px, tiêu đề 56 px | `minHeight` + `IntrinsicHeight` (ba tab bằng nhau), căn giữa chữ |
| `legal_page.dart` thanh mục lục (`d52`) | Không cắt: chip một dòng vừa khung | Không sửa |
| `welcome_page.dart` thanh ngôn ngữ (`d56`) | Chữ không cắt theo chiều cao, nhưng **tràn ngang 16 px** ở 300 px | `minHeight`; nút "Đổi" `Flexible` + cắt bớt |
| `welcome_page.dart` hình mô phỏng điện thoại | **Có**: chữ "H", "Đã đồng bộ" phóng theo cỡ chữ trong hộp cố định | Là tranh minh họa: `MediaQuery.withNoTextScaling` |
| `delete_info_page.dart` ô biểu tượng (`d54`) | Không: chỉ chứa biểu tượng | Không sửa ô; **sửa** dòng "Xuất dữ liệu" tràn ngang 130 px ở 300 px (`Expanded`) |
| `choose_page.dart` chữ cái ở vòng avatar (`d64`) | **Có**: cần 70 có 64 | Chặn phóng chữ cái ở 150% |
| `choose_page.dart` ô nhập mã mời (`touch`) | Dễ sát mép | `minHeight` + đệm dọc |

Vùng chạm vẫn ≥ 44 (đều là `minHeight`); 100% giữ nguyên chiều cao.

## Ảnh trước/sau (200%, 300 px, vi)
| | Trước | Sau |
|---|---|---|
| Pháp lý (sáng) | ![](screenshots/legal-200-before-light.png) | ![](screenshots/legal-200-after-light.png) |
| Pháp lý (tối) | ![](screenshots/legal-200-before-dark.png) | ![](screenshots/legal-200-after-dark.png) |
| Chọn không gian (sáng) | ![](screenshots/choose-200-before-light.png) | ![](screenshots/choose-200-after-light.png) |
| Chọn không gian (tối) | ![](screenshots/choose-200-before-dark.png) | ![](screenshots/choose-200-after-dark.png) |

## Ảnh chuẩn (golden) có thể đổi
`app/test/golden/` các màn `choose`, `welcome` ở 200% (`choose_*_200.png`, `welcome_*_200.png`) và các ảnh của màn legal nếu có. Tech Lead sinh lại trên Linux.
