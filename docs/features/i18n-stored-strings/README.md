# Q65: chuỗi lưu vào dữ liệu chốt theo ngôn ngữ lúc tạo

> Nhánh: `feat/i18n-stored-strings` · Ngày: 2026-12-10 · Gói: WP-18 (nối Q61)

## Vấn đề
Tầng dữ liệu còn tiếng Việt cứng ở những chuỗi được LƯU: hậu tố "(bản sao)", mô tả mẫu "Mẫu của team.", tên thư mục thông minh dự phòng, tên tệp dự phòng "tệp", và tên tác giả đã rời "Thành viên cũ".

## Thay đổi
- `StoredTexts` (`data/models/stored_texts.dart`): bộ chữ lưu lấy từ ARB (4 khóa `stored*`, vi/en/ja); `storedTextsProvider` theo ngôn ngữ ứng dụng. Kho Drift (nhân đôi ghi chú, tạo mẫu) đọc lúc tạo, nên tạo ở en lưu chuỗi en và đổi ngôn ngữ sau đó **không** sửa dữ liệu đã lưu.
- Nhân đôi: `copyTitle` dùng từ theo ngôn ngữ ("Plan (copy)", "(copy 2)", "計画 (コピー)"); hậu tố ngôn ngữ khác coi là một phần tên.
- `sanitizeFileName(fallback:)` và `smartFolderName(fallback:)` nhận chuỗi dự phòng từ UI; mặc định lấy từ ARB `vi` (không còn chuỗi cứng, test cũ giữ nguyên).
- Hai thư mục thông minh gợi ý lấy tên từ ARB `vi` và vẫn đổi theo ngôn ngữ khi hiển thị.
- `NoteUser.former()` (có kiểu `isFormer`) thay cho tên cứng "Thành viên cũ"; giao diện hiện `commentsUnknownAuthor` theo ngôn ngữ lúc hiển thị (đổi ngôn ngữ thì đổi theo).
- Gỡ 7 ngoại lệ khỏi `data_core_no_hardcoded_strings_test.dart` (bộ chống ngoại lệ thừa xác nhận).

## Kiểm thử
`test/l10n/stored_texts_test.dart` (bộ chữ vi/en/ja, đếm bản sao theo ngôn ngữ, tên dự phòng, tác giả có kiểu); `drift_notes_test` đổi khẳng định sang `isFormer`.

## Ảnh chụp
Tiếng Nhật, iPhone 17 Pro, Thư mục thông minh (tên gợi ý lấy từ ARB, hiển thị theo ngôn ngữ):
![Thư mục thông minh (ja, sáng)](screenshots/smart-folders-ja-light.png)
![Thư mục thông minh (ja, tối)](screenshots/smart-folders-ja-dark.png)

Ghi chú: bản chụp chạy trên kho giả; kho Drift (nhân đôi, tạo mẫu, tác giả đã rời) được kiểm bằng test.
