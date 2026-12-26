# Đa ngôn ngữ phần còn lại, đợt 2: Tìm kiếm, Thùng rác, Thẻ, Thư mục (Q56)

> Nhánh: `feat/i18n-rest-library` · Ngày: 2026-12-08 · PR: xem PR của nhánh này

Hàng đợi Q56, WP-18 lát 4, đợt 2 (sau #215). **Q56 chưa hoàn tất.**

Màn hình: SCR-SEARCH (Tìm kiếm), SCR-TRASH (Thùng rác), SCR-TAGS (Thẻ), SCR-FOLDERS (Thư mục): danh sách, trạng thái trống/lỗi/ngoại tuyến, hộp thoại sửa/gộp/xóa, thông báo nhanh.

## Mục tiêu
Chuyển chữ cứng trong bốn màn trên (khoảng 130 chuỗi, không có lớp `*Strings`) sang ARB vi/en/ja, không đổi hành vi (tiếng Việt giữ nguyên).

## Cách hoạt động
- Thêm khoảng 150 khóa vào `app/lib/l10n/app_{vi,en,ja}.arb` (`search*`, `trash*`, `tags*`, `folders*`); widget dùng `context.l10n.<khóa>`.
- Chuỗi ghép được tách thành khóa có tham số (tên thẻ/thư mục, số ghi chú, số ngày, người xóa); số nhiều tiếng Anh dùng ICU `plural` ("1 note"/"2 notes", "1 day left"/"2 days left"). Chuỗi "đã ở vị trí đầu/cuối" tách thành hai khóa.
- Thông báo khôi phục của Thùng rác: `_restoredText` nhận `AppLocalizations`, ghép từ ba khóa (nhiều ghi chú, một ghi chú, thư mục cũ đã mất).
- Bộ dò chuỗi cứng bỏ qua đúng một dạng dòng: `replaceAll('đ', 'd')` (chuẩn hóa so khớp không dấu của ô tìm thẻ, không phải chữ giao diện); có test cho ngoại lệ này.

## Ảnh chụp
Tiếng Nhật (`ja`), iPhone 17 Pro, sáng và tối. Tên ghi chú, thư mục, người dùng là dữ liệu mẫu; thông báo lỗi của tầng dữ liệu (ví dụ `TagException.message`) còn tiếng Việt, thuộc đợt `data/` của Q56.
![Thư mục (ja, sáng)](screenshots/folders-ja-light.png)
![Thư mục (ja, tối)](screenshots/folders-ja-dark.png)
![Thẻ (ja, sáng)](screenshots/tags-ja-light.png)
![Thẻ (ja, tối)](screenshots/tags-ja-dark.png)
![Thùng rác (ja, sáng)](screenshots/trash-ja-light.png)
![Thùng rác (ja, tối)](screenshots/trash-ja-dark.png)

## Kiểm thử
- `features_no_hardcoded_strings_test.dart`: quét thêm `features/search`, `trash`, `tags`, `folders` (và bộ dò có test cho ngoại lệ `đ`).
- `library_ja_test.dart`: khóa tham số/số nhiều đúng ở ba ngôn ngữ; Thùng rác bằng ja, Thẻ bằng en; **ja ở 4 màn không tràn ở chữ 200% và giao diện tối**.
- `arb_completeness_test` (có sẵn) phủ khóa mới; các test màn hình cũ vẫn xanh (tiếng Việt không đổi).

## Việc còn lại của Q56
`editor` (~400 chuỗi), `auth`, `sync`, `gcal`, `privacy`, `comments`, `attachments`; `WsDangerStrings` và `workspace/`; `series_strings`, `notif_flow_strings`, `connectivity_strings`; nhãn vai trò (`WorkspaceRole.label/description`); tầng `data/` (lý do lỗi, nhãn); thanh điều hướng dưới; `repeat_text.dart`. Bản dịch en/ja là bản nháp, cần người bản ngữ rà lại trước khi phát hành.
