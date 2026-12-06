# Kiểu chữ, tô sáng và bảng trong ghi chú

> Nhánh: `feat/note-textstyle-table` · Ngày: 2026-12-04 · PR: xem PR trên GitHub · Gói: WP-04 (lát 1)
> Mã màn hình: `SCR-NOTE-TEXTSTYLE`, `SCR-NOTE-TABLE`

## Mục tiêu
Người dùng định dạng khối chữ (tiêu đề, tiêu đề phụ, nội dung, monospace, tô sáng) và chèn bảng để nhập số liệu ngay trong ghi chú; mọi thứ lưu, đồng bộ, gộp xung đột và xuất Markdown đúng.

## Cách hoạt động
- **Lối vào**: thanh công cụ của trình soạn thảo có thêm hai nút — "Kiểu chữ và tô sáng" (biểu tượng chữ) và "Chèn bảng" (biểu tượng lưới). Chỉ editor+ thấy (người chỉ xem/bình luận không có thanh công cụ).
- **Kiểu chữ** (`DocBlockKind`: thêm `subheading`, `mono` ở CUỐI enum nên chỉ số đã lưu không đổi): sheet cho bốn kiểu và năm màu tô + bỏ tô, áp dụng NGAY cho khối đang chọn và phản ánh trạng thái hiện tại. Màu tô lấy từ token (`accentSoft`, `successSoft`, `infoSoft`, `dangerSoft`, `warnSoft`; `core/theme/highlight_colors.dart`) nên đổi theo sáng/tối. Tô sáng áp cho CẢ KHỐI.
- **Bảng** (`DocBlockKind.table`): lưới ô sửa trực tiếp, cuộn ngang khi rộng; thanh chip "Hàng/Cột" chèn SAU ô đang chọn, "Xóa hàng/Xóa cột"; tối đa 6 cột × 20 hàng, tối thiểu 1 × 1, chạm trần thì báo ("Tối đa 20 hàng"...). Tùy chọn bảng: "Hàng đầu là tiêu đề" (in đậm, nền riêng), "Xóa bảng". Bảng mới là 3 × 3 trống, chèn sau khối đang chọn. Logic thuần ở `core/utils/note_table.dart`.
- **Dữ liệu**: `DocBlock` có thêm `highlight`, `cells`, `headerRow`. Drift **v9**: cột `note_blocks.highlight` (mặc định 0); ô của bảng lưu dạng JSON `{"h":…, "c":[[…]]}` ở cột `body` (không cần cột riêng). Đọc dữ liệu hỏng/lạ không làm sập (bảng hỏng → 1 × 1 trống; tô sáng ngoài khoảng → 0; chỉ số kiểu lạ → đoạn văn). Payload đồng bộ thêm `highlight` (khi ≠ 0), `cells` và `header` (bảng); payload cũ đọc bình thường. Gộp xung đột so sánh cả kiểu, tô sáng và ô bảng; chọn "cả hai" giữ nguyên bảng của mỗi bên.
- **Markdown**: tiêu đề phụ → `### …`; monospace → khối mã rào ``` (rào dài hơn nếu nội dung có ```); bảng → bảng Markdown (`| a | b |`, dòng phân cách; `|` được thoát; bảng không có hàng tiêu đề dùng hàng trống). Đọc lại: bảng, khối mã (kể cả không đóng) và khứ hồi bảng/mono giữ nguyên. Tô sáng không có cú pháp Markdown chuẩn nên chỉ xuất chữ.
- **Nơi khác dùng nội dung khối**: tìm ghi chú, xem trước danh sách, bản nháp bị từ chối và màn xung đồng bộ dùng `plainText` (bảng = các ô, cách nhau bằng tab); mục lục và Gập/mở mục coi cả tiêu đề phụ là tiêu đề; **nhân đôi ghi chú giữ kiểu chữ, tô sáng và bảng** (sửa lỗi sẽ làm mất).
- Trạng thái: default; bảng ở giới hạn; chỉ xem (ô chỉ đọc, không có thanh thao tác); ngoại tuyến (lưu cục bộ như mọi khối).

## Ảnh chụp
iPhone 17 Pro (simulator, build dev, ghi chú mẫu "Họp kế hoạch quý 4").

| | Sáng | Tối |
|---|---|---|
| Kiểu chữ và tô sáng trong ghi chú | ![](screenshots/styles-light.png) | ![](screenshots/styles-dark.png) |
| Sheet kiểu chữ và tô sáng | ![](screenshots/style-sheet-light.png) | ![](screenshots/style-sheet-dark.png) |
| Bảng trong ghi chú | ![](screenshots/table-light.png) | ![](screenshots/table-dark.png) |
| Tùy chọn bảng | ![](screenshots/table-options-light.png) | ![](screenshots/table-options-dark.png) |

## Kiểm thử
- Logic: `app/test/core/note_table_test.dart`.
- Dữ liệu: `app/test/data/db/note_blocks_style_table_test.dart` (khứ hồi DB, migration v8→v9, schema v9), `app/test/data/sync/note_merge_styles_test.dart` (payload, gộp), `app/test/export/markdown_styles_table_test.dart`, `app/test/notes_logic/note_styles_carry_test.dart` (nhân đôi, tìm, xem trước).
- Trình soạn thảo: `app/test/editor/editor_style_table_notifier_test.dart`, `note_table_block_test.dart`, `text_style_sheet_test.dart`, `editor_style_table_page_test.dart`.
- Ca biên đã phủ: giới hạn 1..6 × 1..20 và chỉ số ngoài khoảng, dữ liệu hỏng/sai kiểu, ký tự đặc biệt/tiếng Nhật/emoji trong ô, `|` và xuống dòng trong ô, khối mã chứa ```, vai trò chỉ xem, bảng là khối duy nhất bị xóa, ghi chú chỉ có bảng không bị coi là rỗng, 200% chữ.

## Ghi chú / việc còn lại
- **Giới hạn bảng**: tối đa `tableMaxCols = 6` cột và `tableMaxRows = 20` hàng (`app/lib/core/utils/note_table.dart`); thêm hàng/cột vượt giới hạn bị từ chối và báo cho người dùng, dữ liệu nhập vào ngoài khoảng được kẹp lại.
- **Tô sáng theo vùng chọn chữ** (prototype bôi chọn một đoạn) chưa làm: hiện tô cả khối; cần mô hình văn bản giàu định dạng (làm cùng bước Yjs, M3).
- Bảng: chưa có "Chuyển thành văn bản", chưa có hoàn tác khi xóa hàng/cột/bảng (prototype có toast hoàn tác); chưa tìm chữ trong ô ở màn Tìm trong ghi chú; so sánh phiên bản (`doc_diff`) chưa hiển thị thay đổi trong bảng.
- Nhập Markdown: `###` vẫn đọc thành tiêu đề (không phải tiêu đề phụ) để giữ tương thích; tô sáng mất khi xuất Markdown.
- Chuỗi giao diện trong `NoteFormatStrings` (TODO i18n cùng bước ARB).
