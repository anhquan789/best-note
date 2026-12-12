# Đa ngôn ngữ phần còn lại, đợt 9: Trình soạn thảo, phần 1 (Q56)

> Nhánh: `feat/i18n-rest-editor-1` · Ngày: 2026-12-10 · PR: xem PR của nhánh này

Hàng đợi Q56, WP-18 lát 4, đợt 9 (sau #228). `editor` tách hai PR; đây là phần 1. **Q56 chưa hoàn tất.**

Màn hình: Lịch sử phiên bản (danh sách, xem, khôi phục, đặt tên, so sánh, dòng thời gian), Kiểu chữ và tô sáng, bảng trong ghi chú, Checklist có hạn, Xuất ghi chú.

## Mục tiêu
Chuyển ~180 chuỗi của bốn lớp chuỗi `note_versions_strings`, `note_format_strings`, `note_checkdue_strings`, `note_export_strings` (và các màn dùng chúng) sang ARB vi/en/ja, không đổi hành vi (tiếng Việt giữ nguyên).

## Cách hoạt động
- Khóa mới `edVer*`, `edFmt*`, `edDue*`, `edExp*` trong `app/lib/l10n/app_{vi,en,ja}.arb`; số nhiều en dùng ICU `plural`.
- Bốn lớp chuỗi từ hằng tĩnh thành lớp theo ngôn ngữ, gọi bằng `context.edVer`, `context.edFmt`, `context.edDue`, `context.edExp`; hàm ghép câu (tóm tắt thay đổi, nhãn nhắc, kích thước bảng) tách thành khóa riêng để ja/en đặt đúng thứ tự.
- Danh sách kiểu chữ ở `TextStyleSheet` thành hàm theo `BuildContext`.

## Ảnh chụp
Tiếng Nhật (`ja`), iPhone 17 Pro, sáng và tối. Tên người và tiêu đề ghi chú trong ảnh là dữ liệu mẫu, không phải chữ giao diện.
![Lịch sử phiên bản (ja, sáng)](screenshots/versions-ja-light.png)
![Lịch sử phiên bản (ja, tối)](screenshots/versions-ja-dark.png)
![Khôi phục phiên bản (ja, sáng)](screenshots/restore-ja-light.png)
![Khôi phục phiên bản (ja, tối)](screenshots/restore-ja-dark.png)
![Checklist có hạn (ja, sáng)](screenshots/checkdue-ja-light.png)
![Checklist có hạn (ja, tối)](screenshots/checkdue-ja-dark.png)

## Kiểm thử
- `features_no_hardcoded_strings_test.dart`: quét thêm 15 tệp của editor thuộc phần này.
- `editor_ja_test.dart`: chuỗi ghép ở ba ngôn ngữ; 7 route (danh sách, xem, khôi phục, so sánh, dòng thời gian, xuất, checklist có hạn) ở ja và en, chữ 200%, sáng/tối: không tràn, không còn chữ Việt của màn.

## Việc còn lại của Q56
`editor` phần 2 (`meeting_mode_strings`, `event_note_strings`, `note_lock_strings`, `note_view_strings`, `note_links_strings`, `presence_strings`, `editor_strings` và ~46 chuỗi trong `editor_page.dart`); nhãn vai trò ở `WorkspaceRole.label/description`; tầng `data/`; thanh điều hướng dưới; `repeat_text.dart`. Bản dịch en/ja là bản nháp, cần người bản ngữ rà lại.
