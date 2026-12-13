# Định dạng chữ trong dòng: in đậm, nghiêng, gạch chân

> Nhánh: `feat/editor-inline-format` · Ngày: 2026-12-13 · PR: Q121 · Gói: WP-19 · Màn: soạn ghi chú `SCR-EDIT-NOTE` (prototype `screens/04-editor-collab/edit-note.html`), mục Must #6 của `docs/features/parity-audit-1/README.md`; nối Q85 (phím tắt ⌘/Ctrl B, I, U có trong bảng tra nhưng chưa làm được)

## Mục tiêu
Người dùng chọn một đoạn chữ rồi in đậm, nghiêng hoặc gạch chân; định dạng được lưu, đồng bộ, xuất Markdown và không làm hỏng ghi chú cũ. Chỉ làm B/I/U (không màu, không cỡ chữ).

## Cách hoạt động
- **Mô hình** (`core/utils/inline_spans.dart`, `data/models/note_document.dart`): mỗi `DocBlock` có `spans` là danh sách `StyleSpan(bắt đầu, kết thúc, cờ)` trên chuỗi UTF-16 của khối, cờ là đậm (1), nghiêng (2), gạch chân (4); luôn ở dạng chuẩn (theo thứ tự, không chồng, gộp đoạn kề cùng cờ). Ghi chú cũ và khối bảng không có `spans` (rỗng). `plainText` không có dấu định dạng nên **tìm kiếm, đếm chữ, xem trước bỏ qua định dạng**.
- **Thanh công cụ bàn phím** (`editor_page.dart`): ba nút B / I / U đứng đầu, tác động lên **vùng chữ đang chọn** của khối đang chạm; bấm lần nữa khi cả vùng đã có kiểu đó thì bỏ. Nút hiện trạng thái bật (nền `primarySoft`, `Semantics.selected`) theo vùng chọn. Chưa chọn chữ (con trỏ đứng yên) hoặc chưa chạm khối: nhắc "Chọn chữ trước khi định dạng".
- **Phím tắt** Ctrl hoặc ⌘ + B / I / U khi đang gõ (`CallbackShortcuts` quanh thân trang, vì phím tắt toàn app không chạy lúc đang gõ). Các mã `bold`, `italic`, `underline` đã có sẵn trong bảng tra `SCR-SET-SHORTCUTS`.
- **Ô nhập** (`inline_style_controller.dart`): `InlineStyleController` vẽ đậm/nghiêng/gạch chân và **tự dời/cắt các đoạn theo chữ** mỗi khi chữ đổi (gõ, xóa, dán, bộ gõ thay chữ): gõ ngay sau một đoạn đậm thì chữ mới cũng đậm, chèn trước thì đoạn dời theo. Đang soạn dở bằng bộ gõ (Telex, IME) thì vẫn vẽ đúng định dạng kèm gạch chân của bộ gõ.
- **Lưu trữ** (Drift schema **v12**): cột `note_blocks.spans` (JSON `[[bắt đầu, kết thúc, cờ], ...]`, mặc định rỗng); nâng cấp từ v11 giữ nguyên dữ liệu; đọc lỗi/hỏng thì bỏ định dạng chứ không sập, và cắt theo độ dài chữ. **Đồng bộ**: payload thêm khóa `spans` chỉ khi có định dạng (payload cũ không đổi); bản cũ không có khóa vẫn đọc được. **Gộp hai bản** theo khối: khối khác nhau chỉ ở định dạng được tính là một chỗ trùng (người dùng chọn), định dạng đi theo khối được chọn.
- **Xuất Markdown** (`data/export/markdown.dart`): `**đậm**`, `*nghiêng*`, `<u>gạch chân</u>`, ký tự `\`, `*`, `<` trong chữ được thoát; nhập lại cho đúng chữ và đúng định dạng (kể cả đoạn nhiều dòng). Dấu `*` ở đầu dòng chỉ thoát khi là gạch đầu dòng hoặc đường kẻ. Xuất `.txt` chỉ có chữ. **PDF chưa có bộ dựng ở bản này** (`exportNote` trả null) nên chưa áp dụng.
- Chuỗi ARB mới (vi/en/ja): `edInlineBold`, `edInlineItalic`, `edInlineUnderline`, `edInlineSelectFirst`.
- Sửa kèm theo: ô nhập không còn bị `_ctrlFor` ghi chữ cũ đè trong `onChanged` (đọc thẳng ô nhập).

## Ảnh chụp
Dựng bằng widget test ở 402×874 (chưa dùng simulator iPhone 17 Pro, simulator không gửi được phím ⌘ nên phím tắt do widget test kiểm).

| Trạng thái | Sáng | Tối |
|---|---|---|
| Vùng chữ đã chọn và đã đậm, nghiêng, gạch chân; nút B/I/U ở thanh công cụ | ![](screenshots/dinh-dang-light.png) | ![](screenshots/dinh-dang-dark.png) |

## Kiểm thử
- Thuần: `app/test/core/inline_spans_test.dart` (30 ca): chuẩn hóa, bật/tắt, truy vấn, dời/cắt theo chữ, mã hóa, Markdown hai chiều.
- Mô hình/DB/đồng bộ: `test/data/inline_spans_model_test.dart`, `test/data/db/migration_v12_test.dart` (nâng cấp v11 → v12, đọc dữ liệu lệch/hỏng), các test migration cũ được chỉnh để giả lập DB cũ bỏ thêm cột `spans`.
- Xuất/nhập: `test/export/markdown_inline_test.dart`.
- Widget: `test/editor/inline_format_editor_test.dart` (B, I, U, bật/tắt, cộng kiểu, nhắc chọn chữ, trạng thái Semantics, định dạng đi theo chữ, kế thừa khi gõ cuối đoạn, phím tắt, người chỉ xem không có nút, đang soạn dở, sáng/tối, chữ 200% không tràn).

## Ghi chú / việc còn lại
- Chưa có "kiểu đang gõ" khi con trỏ đứng yên (chọn chữ trước rồi mới định dạng); chưa có xóa định dạng hàng loạt.
- Định dạng của khối bị mất khi gộp hai bản bằng cách chọn "bản kia"; chọn "cả hai" giữ định dạng của từng khối.
- Xuất PDF giữ định dạng khi có bộ dựng PDF.
