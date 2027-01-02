# Q61 lát 2: mẫu ghi chú có sẵn theo ngôn ngữ

> Nhánh: `feat/i18n-data-layer-2` · Ngày: 2026-12-11 · PR: xem PR của nhánh này

Lát 2 của Q61 (sau #251): `data/models/builtin_templates.dart` (33 chuỗi).

## Thay đổi
- Bốn mẫu có sẵn (Họp, Retro, Danh sách công việc, Biên bản họp): tên, mô tả và mọi khối lấy chữ từ ARB (`tpl*`, 40 khóa vi/en/ja). `builtInTemplatesFor(AppLocalizations)` dựng danh sách; `builtInTemplates` (mặc định tiếng Việt) giữ cho test và dữ liệu giả.
- `TemplatesNotifier` ghép mẫu có sẵn theo `effectiveLocaleProvider` nên **đổi ngôn ngữ ở Cài đặt thì danh sách mẫu đổi theo**. (Đọc locale **trước** `await`: đặt sau `await` làm hỏng bài `editor_route_test`, đã phát hiện và sửa.)
- **Chữ được LƯU:** khối của mẫu được chép vào ghi chú mới và lưu như nội dung ghi chú, nên chữ chốt theo ngôn ngữ đang chọn **lúc dùng mẫu**; đổi ngôn ngữ sau đó không đổi ghi chú đã tạo. Id, biểu tượng, màu, loại và số khối của mỗi mẫu giống hệt ở ba ngôn ngữ (có test).
- Mẫu "Biên bản họp" giữ ý tưởng song ngữ: vi là Việt–Nhật (như cũ, đúng nguyên bản), en là Anh–Nhật (`議事録 / Minutes`), ja là tiếng Nhật thuần.

## Kiểm thử
- `test/note_new/builtin_templates_l10n_test.dart` (mới): cấu trúc giống hệt ở ba ngôn ngữ; en/ja không còn chữ có dấu tiếng Việt (kể cả nội dung khối); `builtInTemplates` mặc định là tiếng Việt, đủ 4 mẫu; `TemplatesNotifier` đổi tên và nội dung mẫu khi đổi ngôn ngữ (Họp → 会議 → Meeting).
- `features_no_hardcoded_strings_test.dart`: quét `builtin_templates.dart`.
- Q57 (`all_routes_ja_en_test.dart`): bỏ ba chữ của khung mẫu (`Thời gian`, `Người tham dự`, `Chương trình`) khỏi danh sách miễn trừ dữ liệu (nay đã dịch, route Mẫu vẫn sạch); thêm `Cần cải thiện` (tiêu đề khối trong ghi chú mẫu n2 của app giả, trùng chữ với mẫu Retro) vào danh sách dữ liệu. Commit `test:` đi trước và đỏ trên mã cũ.
- `templates_notifier_test.dart` (có sẵn) và mọi test cũ khác giữ nguyên, xanh.

## Ảnh chụp
Tiếng Nhật, iPhone 17 Pro, sáng và tối: màn Mẫu ghi chú (xem trước mẫu Họp) và ghi chú tạo từ mẫu Họp (tiêu đề, đề mục và nội dung đều tiếng Nhật).
![Mẫu ghi chú (ja, sáng)](screenshots/templates-ja-light.png)
![Mẫu ghi chú (ja, tối)](screenshots/templates-ja-dark.png)
![Ghi chú từ mẫu Họp (ja, sáng)](screenshots/note-from-template-ja-light.png)
![Ghi chú từ mẫu Họp (ja, tối)](screenshots/note-from-template-ja-dark.png)

## Còn lại của Q61
`calendar_providers` và các `*_providers`, `calendar_labels`, `workspace_role`, `workspace_rules`, `tasks_providers`, `json_export`; đổi `errMsg`/`noteTimeText` sang giá trị có kiểu; mở rộng quét sang `lib/data/**`, `lib/core/**`.
