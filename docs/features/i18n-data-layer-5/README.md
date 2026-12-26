# Q61 lát 5: lời nhắc kiểm tên và quy tắc không gian chuyển sang ErrCode + ARB

> Nhánh: `feat/i18n-data-layer-5` · Ngày: 2026-12-10 · PR: xem PR của nhánh này

Lát 5 của Q61 (sau #251, #253, #255, #257).

## Vấn đề trước đó
- `validateEventTitle` và `validateTaskTitle` (`data/providers/calendar_providers.dart`, `tasks_providers.dart`) trả chuỗi Việt cứng ("Nhập tên sự kiện trước khi lưu.", "Tên tối đa N ký tự, đang dư M") và ba màn (sửa sự kiện, tạo nhanh, việc theo ngày) hiện nguyên văn: **en/ja thấy tiếng Việt**.
- `data/rules/workspace_rules.dart` mang 12 thông báo Việt cứng và được miễn trong test quét.

## Thay đổi
- 14 mã `ErrCode` mới (12 quy tắc không gian, `eventTitleEmpty`, `taskTitleEmpty`) và khóa ARB `err*` ở vi/en/ja; `errText` đủ mọi mã.
- Câu "Tên tối đa N ký tự, đang dư M" lấy từ khóa `wsfNameTooLong` đã có; `errMsg` nhận ra mẫu và dịch.
- Ba màn đổi `err` sang `context.l10n.errMsg(err)`; `message` vẫn là tiếng Việt từ ARB nên test cũ giữ nguyên.
- `workspace_rules.dart` bỏ khỏi danh sách miễn của test quét.

## Kiểm thử
`test/l10n/validation_rules_l10n_test.dart`: lời nhắc kiểm tên (rỗng, quá dài) dịch đúng ở en/ja cho cả sự kiện và việc; mọi thông báo quy tắc không gian có bản en/ja khác vi; ba tệp không còn chuỗi có dấu.

## Ảnh chụp
Tiếng Nhật, iPhone 17 Pro, sửa sự kiện bỏ trống tên rồi lưu:
![Lỗi tên sự kiện (ja, sáng)](screenshots/event-title-error-ja-light.png)
![Lỗi tên sự kiện (ja, tối)](screenshots/event-title-error-ja-dark.png)

## Còn lại của Q61
`calendar_labels` (đã theo `Locale` nhưng còn bảng chữ trong mã), `json_export` (lỗi nhập cho người dùng), `noteTimeText` sang giá trị có kiểu, nhãn `PermRow` ở `workspace_policy.dart`; mở rộng quét sang `lib/data/**`, `lib/core/**`.
