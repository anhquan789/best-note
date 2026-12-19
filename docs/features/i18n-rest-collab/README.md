# Đa ngôn ngữ phần còn lại, đợt 5: Bình luận, Tệp đính kèm, Ảnh (Q56)

> Nhánh: `feat/i18n-rest-collab` · Ngày: 2026-12-08 · PR: xem PR của nhánh này

Hàng đợi Q56, WP-18 lát 4, đợt 5 (sau #215, #216, #218, #220). **Q56 chưa hoàn tất.**

Màn hình: SCR-CMT-LIST / CMT-NEW / CMT-THREAD (Bình luận), SCR-NOTE-ATTACH (Tệp đính kèm), SCR-NOTE-IMAGE (Ảnh trong ghi chú) và trình xem ảnh toàn màn hình.

## Mục tiêu
Chuyển chữ của `CommentsStrings`, `AttachmentStrings`, `ImageStrings` và hai chuỗi lẻ (109 khóa) sang ARB vi/en/ja, không đổi hành vi (tiếng Việt giữ nguyên).

## Cách hoạt động
- Thêm 109 khóa vào `app/lib/l10n/app_{vi,en,ja}.arb` (`comments*`, `attachment*`, `image*`); ba lớp cũ đã xóa.
- Phần chọn/ghép theo giá trị nằm trong `CollabL10n` (`app/lib/l10n/collab_l10n.dart`): "chưa có trả lời / N trả lời", "chưa có tệp / N tệp · dung lượng", lý do tệp bị từ chối (4 loại, kèm tên tệp). Chuỗi không phụ thuộc ngôn ngữ ("12/2000", "3/10", "150%") là hàm cấp cao. Số nhiều tiếng Anh dùng ICU `plural`.
- `authorName` (tên tác giả bình luận) nhận `AppLocalizations` thay vì tự tra, vì là hàm cấp cao không có `BuildContext`.
- Sửa hai lint `use_build_context_synchronously` ở `note_images_page.dart` (lấy chuỗi trước các `await`); `flutter analyze` sạch, kể cả `info`.

## Ảnh chụp
Tiếng Nhật (`ja`), iPhone 17 Pro, sáng và tối: Bình luận (danh sách trống) và Tệp đính kèm. Tên ghi chú trong ảnh là dữ liệu mẫu. Màn "Ghi chú đã khóa" (khóa ghi chú, thuộc nhóm editor) còn tiếng Việt, làm ở đợt editor.
![Bình luận (ja, sáng)](screenshots/comments-ja-light.png)
![Bình luận (ja, tối)](screenshots/comments-ja-dark.png)
![Tệp đính kèm (ja, sáng)](screenshots/attachments-ja-light.png)
![Tệp đính kèm (ja, tối)](screenshots/attachments-ja-dark.png)

## Kiểm thử
- `features_no_hardcoded_strings_test.dart`: quét thêm cả thư mục `features/comments` và `features/attachments` và kiểm hai tệp lớp cũ không còn.
- `collab_ja_test.dart`: hàm chọn/ghép và khóa tham số/số nhiều ở ba ngôn ngữ (đủ 4 lý do tệp bị từ chối); Tệp đính kèm bằng ja; **ja ở 4 màn không tràn ở chữ 200% và giao diện tối**.
- Các test màn hình cũ vẫn xanh (tiếng Việt không đổi).

## Việc còn lại của Q56
`editor` (~400 chuỗi, gồm khóa ghi chú), `auth` (kể cả `consent`, `intro`), `sync`, `gcal`; `workspace/` (tạo, tham gia); nhãn vai trò (`WorkspaceRole.label/description`); tầng `data/` (lý do lỗi, nhãn, mẫu); thanh điều hướng dưới; `repeat_text.dart`. Bản dịch en/ja là bản nháp, cần người bản ngữ rà lại trước khi phát hành.
