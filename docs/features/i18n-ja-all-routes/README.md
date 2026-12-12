# Q57: duyệt mọi route ở ja/en, chữ 200%, sáng/tối

> Nhánh: `test/i18n-ja-all-routes` · Ngày: 2026-12-10 · PR: xem PR của nhánh này

Kiểm cuối của WP-18 sau Q56 (#238).

## Test mới
`app/test/l10n/all_routes_ja_en_test.dart`:
- Danh sách route **lấy từ `router`** (duyệt cây `GoRoute`, thay tham số bằng id mẫu), không gõ tay: 122 route.
- Mỗi route mở ở `ja` và `en`, chữ 200%, giao diện sáng và tối, với phiên đăng nhập phù hợp theo `guardRedirect`.
- Không được có lỗi dựng/tràn (`RenderFlex overflowed`…), và không còn câu tiếng Việt của giao diện: mỗi chữ hiện ra được so với mẫu dựng từ ARB `vi` (khóa có tham số thành regex). Chữ dữ liệu mẫu của app giả và tên ngôn ngữ tự gọi nằm trong danh sách `_data` có nêu lý do.
- In tổng kết: route đã duyệt, route bị chuyển hướng (`/notes/editor` → `/notes`, chỉ là điểm chuyển hướng).

## Các màn tràn tìm được (và đã sửa trong PR)
Tiếng Nhật không tràn màn nào. Tiếng Anh ở 200%:
| Route | Chỗ tràn | Sửa |
|---|---|---|
| `/delete/confirm` | thanh bước 1-2 (`delete_confirm_page.dart`) và nút "Đăng nhập lại" | thanh bước dùng `Wrap`; nút dùng chiều cao tối thiểu và chữ co giãn |
| `/delete/owner` | tiêu đề trang (`delete_widgets.dart`) | `Expanded` + tối đa 2 dòng |
| `/notes/edit/n2` | chip ở đầu ghi chú (`editor_page.dart`) | chữ chip `Flexible` |
| `/notes/edit/n2/versions/compare` | hai nút chế độ xem | `Wrap` |
| `/notes/edit/n2/versions/:vid` | hai tab Nội dung / So với hiện tại | `Wrap` |

## Chữ Việt lọt vào giao diện tìm được (và đã sửa)
- Tên 20 cài đặt ở màn Phạm vi cài đặt và Nhật ký cài đặt (cử chỉ, phản hồi, giao diện, ghi chú…): thêm khóa `settingsMoreLabel*`.
- Nhãn thời gian của ghi chú "Hôm qua" và thứ "T2".."CN" (tầng dữ liệu): `noteTimeText` ở `lib/l10n/note_text_l10n.dart`, dùng ở danh sách, thư viện, ghim, tìm kiếm, thẻ.
- Tên hai thư mục thông minh gợi ý "Việc cần làm", "Mới sửa tuần này": `smartFolderName`.

## Ảnh chụp
Tiếng Anh, chữ 200%, iPhone 17 Pro, sáng và tối: Xác nhận xóa tài khoản, Soạn ghi chú (chip), Xem phiên bản (tab). Tên ghi chú/sự kiện là dữ liệu mẫu.
![Xác nhận xóa (en 200%, sáng)](screenshots/delete-confirm-en200-light.png)
![Xác nhận xóa (en 200%, tối)](screenshots/delete-confirm-en200-dark.png)
![Soạn ghi chú (en 200%, sáng)](screenshots/editor-en200-light.png)
![Soạn ghi chú (en 200%, tối)](screenshots/editor-en200-dark.png)
![Xem phiên bản (en 200%, sáng)](screenshots/version-view-en200-light.png)
![Xem phiên bản (en 200%, tối)](screenshots/version-view-en200-dark.png)

## Kiểm thử khác
`note_text_l10n_test.dart`: nhãn thời gian và tên thư mục thông minh ở ba ngôn ngữ.

## Giới hạn đã biết
Bộ dò chữ Việt dựa trên ARB `vi`, nên chỉ bắt được chuỗi đã có khóa ARB; chuỗi tiếng Việt cứng chưa có khóa được bắt bởi test quét mã nguồn (`features_no_hardcoded_strings_test.dart`). Bản dịch en/ja là bản nháp, cần người bản ngữ rà lại.
