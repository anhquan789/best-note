# Đa ngôn ngữ phần còn lại, đợt 10: Trình soạn thảo, phần 2 (Q56)

> Nhánh: `feat/i18n-rest-editor-2` · Ngày: 2026-12-10 · PR: xem PR của nhánh này

Hàng đợi Q56, WP-18 lát 4, đợt 10 (sau #230). Hoàn tất `lib/features/editor`. **Q56 chưa hoàn tất** (còn nhãn vai trò, tầng `data/`, thanh điều hướng dưới, `repeat_text.dart`).

Màn hình: màn soạn ghi chú (trạng thái lưu, chỉ đọc, mục lục, hộp thoại xung đột/thoát), Chế độ họp, Chữ thành sự kiện, Ghi chú thuộc sự kiện (ai xem và sửa, ngoại tuyến), Khóa ghi chú (cài đặt và màn khóa), Tìm trong ghi chú, Gập/mở mục, Liên kết giữa ghi chú, Đang xem (presence).

## Mục tiêu
Chuyển ~210 chuỗi còn lại của `lib/features/editor` sang ARB vi/en/ja, không đổi hành vi (tiếng Việt giữ nguyên).

## Cách hoạt động
- Khóa mới `edMeet*`, `edEvn*`, `edLock*`, `edView*`, `edLinks*`, `edPres*`, `edEd*`, `edPage*` trong `app/lib/l10n/app_{vi,en,ja}.arb`; số nhiều en dùng ICU `plural`.
- Bảy lớp chuỗi (`MeetingModeStrings`, `EventNoteStrings`, `NoteLockStrings`, `NoteViewStrings`, `NoteLinksStrings`, `PresenceStrings`, `EditorStrings`) thành lớp theo ngôn ngữ, gọi bằng `context.edMeet`, `edEvn`, `edLock`, `edView`, `edLinks`, `edPres`, `edEd`. Câu ghép (số quyết định/việc, thời lượng, kết quả tìm) tách khóa để ja/en đặt đúng thứ tự.
- `editor_page.dart` dùng `context.l10n.edPage*`; `note_to_event_page.dart` lấy chuỗi trước `await` để không dùng `context` qua khoảng bất đồng bộ.

## Ảnh chụp
Tiếng Nhật (`ja`), iPhone 17 Pro, sáng và tối. Tiêu đề ghi chú và chương trình họp trong ảnh là dữ liệu mẫu.
![Màn soạn (ja, sáng)](screenshots/editor-ja-light.png)
![Màn soạn (ja, tối)](screenshots/editor-ja-dark.png)
![Chế độ họp (ja, sáng)](screenshots/meeting-ja-light.png)
![Chế độ họp (ja, tối)](screenshots/meeting-ja-dark.png)
![Khóa ghi chú (ja, sáng)](screenshots/lock-ja-light.png)
![Khóa ghi chú (ja, tối)](screenshots/lock-ja-dark.png)

## Kiểm thử
- `features_no_hardcoded_strings_test.dart`: quét cả thư mục `lib/features/editor`.
- `editor2_ja_test.dart`: chuỗi ghép ở ba ngôn ngữ; 9 route (màn soạn, tìm, gập, liên kết, khóa, chế độ họp, chữ thành sự kiện, ai xem và sửa, đang xem) ở ja và en, chữ 200%, sáng/tối: không tràn, không còn chữ Việt của màn.

## Việc còn lại của Q56
Nhãn vai trò ở `WorkspaceRole.label/description` (còn dùng ở nơi chưa chuyển); tầng `data/` (kể cả thứ trong tuần của `formatNoteTime`); thanh điều hướng dưới (ảnh trên còn nhãn tiếng Việt); `repeat_text.dart`. Bản dịch en/ja là bản nháp, cần người bản ngữ rà lại.
