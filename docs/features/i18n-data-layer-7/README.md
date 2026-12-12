# Q61 lát 7: lời nhắc kiểm tên thẻ/thư mục/mẫu và "còn N ngày" theo ngôn ngữ

> Nhánh: `feat/i18n-data-layer-7` · Ngày: 2026-12-10 · PR: xem PR của nhánh này

Lát 7 của Q61 (sau #251, #253, #255, #257, #259, #261).

## Vấn đề trước đó
- `validateTagName`, `validateFolderName`, `validateTemplateName` trả chuỗi Việt cứng ("Hãy nhập tên thẻ", "Đã có thư mục tên này", "Tên tối đa N ký tự, đang dư M"…) và ba màn (Thẻ, Thư mục, Mẫu) hiện nguyên văn: **en/ja thấy tiếng Việt**.
- `undoRemainingLabel` ("còn 6 ngày", "sắp hết hạn") được ghép vào câu en/ja của màn Xóa không gian.
- `templates_providers` đặt tên tác giả mẫu là "Bạn" cứng.

## Thay đổi
- 6 mã `ErrCode` mới + khóa ARB `err*` ở vi/en/ja; "tên tối đa" dùng lại `wsfNameTooLong` (`errMsg` đã nhận ra mẫu câu).
- Ba màn hiển thị qua `context.l10n.errMsg(err)`; `message` vẫn là tiếng Việt từ ARB nên test cũ giữ nguyên.
- `undoRemainingLabel` bỏ khỏi `data/`; thay bằng `AppLocalizations.undoRemainingText` (4 khóa `wsUndoLeft*`, số nhiều đúng ở en).
- Tên tác giả mẫu lấy "Bạn" từ ARB theo ngôn ngữ lúc tạo (chuỗi lưu vào dữ liệu, chốt theo ngôn ngữ lúc tạo).

## Kiểm thử
`test/l10n/name_validation_undo_l10n_test.dart` (lỗi tên vi/en/ja, nhãn còn-lại có số nhiều, quét chuỗi có dấu ở 4 tệp); `danger_policy_test` dùng `undoRemainingText`.

## Ảnh chụp
Tiếng Nhật, iPhone 17 Pro, tạo thư mục với tên trống rồi lưu:
![Lỗi tên thư mục (ja, sáng)](screenshots/folder-name-error-ja-light.png)
![Lỗi tên thư mục (ja, tối)](screenshots/folder-name-error-ja-dark.png)

## Còn lại của Q61
`calendar_labels`, `json_export`, `attachment_policy` (thông báo đính kèm), `app_lock` (nhãn khóa lại và lý do xác thực), nhãn `PermRow` ở `workspace_policy.dart`; mở rộng quét sang `lib/data/**`, `lib/core/**`.
