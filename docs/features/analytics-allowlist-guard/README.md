# Q98: test quét mã giữ cho đo lường không bị lạm dụng

> Nhánh: `test/analytics-allowlist-guard` · Ngày: 2026-12-12 · Gói: WP-15 (nối Q92 và Q95) · Không đổi hành vi app, không đổi giao diện.

## Thay đổi
Thêm `app/test/privacy/analytics_call_scan_test.dart`, quét mã `app/lib` (mẫu như `features_no_hardcoded_strings_test.dart`):
1. **Mọi lời gọi ghi sự kiện hợp lệ**: tìm mọi `analyticsSinkProvider).log(` / `…sink.log(`; tên sự kiện phải là chuỗi hằng có trong `analyticsAllowlist`; khóa thuộc tính phải nằm trong danh sách cho phép của sự kiện đó; giá trị phải là chuỗi hằng không nội suy, `bool`, số, hoặc `điều_kiện ? 'a' : 'b'`. Giá trị lấy từ `.title`, `.name`, `.email`, `.text`, `.body`, `.preview`, `.label` hoặc có `$` bị bắt.
2. **Không có mục chết**: mỗi sự kiện trong `analyticsAllowlist` có ít nhất một nơi ghi.
3. **README khớp**: bảng sự kiện ở `docs/features/analytics-events/README.md` có đúng tập sự kiện và đúng khóa thuộc tính của danh sách cho phép.

**Ngoại lệ có chủ đích** (giá trị là một biến luôn nhận hằng cố định), mỗi mục kèm lý do trong test:
- `app_shell.dart`: `id` = mã tab chính cố định (notes/calendar/settings/notifications).
- `new_note_page.dart`: `kind` = cách bắt đầu cố định (blank/checklist/template).

Có test **chống ngoại lệ thừa** (mỗi ngoại lệ phải thật sự được dùng ở đúng tệp) và test ngoại lệ không bao giờ là giá trị lấy từ nội dung.

## Kiểm tra bộ dò
- Test đơn vị của bộ dò trên mã mẫu: tên lạ, nội suy `$title`, `note.title`/`user.email`/`member.name`, khóa lạ, tên là biến, thuộc tính không phải bản đồ hằng, biến trần ngoài ngoại lệ đều cho vi phạm; dấu phẩy trong chuỗi không làm tách sai.
- **Thử cố ý trên mã thật**: chèn tạm `log('note_opened', {'screen': '${_ctrl.text}'})` vào `search_page.dart` thì test (1) đỏ ("tên sự kiện \"note_opened\" không có trong analyticsAllowlist"); đã hoàn tác, không commit.

## Giới hạn
Bộ dò là quét văn bản (không phân tích cú pháp Dart đầy đủ): chỉ bắt lời gọi có người nhận là `analyticsSinkProvider)` hoặc biến có chữ `sink`; một lời gọi qua biến đặt tên khác sẽ lọt. Quy ước đặt tên này nêu ở đây để người thêm đo lường theo.
