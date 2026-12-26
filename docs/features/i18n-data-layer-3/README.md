# Q61 lát 3: mã lỗi có kiểu (`ErrCode`) thay cho tra bảng theo chữ

> Nhánh: `feat/i18n-data-layer-3` · Ngày: 2026-12-11 · PR: xem PR của nhánh này

Lát 3 của Q61 (sau #251, #253): phần "`errMsg` đổi từ tra bảng theo chữ sang mã có kiểu, để đổi một chữ ở `data/` không rơi về tiếng Việt âm thầm".

## Vấn đề trước đó
`errMsg(message)` (#236) có một bảng viết tay `chữ tiếng Việt → khóa ARB` (~80 mục) và 112 chỗ ném lỗi mang chuỗi Việt cứng. Sửa một chữ ở nơi ném lỗi mà quên sửa bảng thì lỗi hiện nguyên tiếng Việt ở en/ja, không có gì báo.

## Thay đổi
- `lib/data/errors/err_code.dart`: `enum ErrCode` (82 mã) và `ErrCode.x.msg` = thông báo tiếng Việt lấy từ **ARB `vi`** (không còn chuỗi có dấu trong tầng dữ liệu).
- 112 chỗ ném lỗi ở 36 tệp (`CalendarException`, `TaskException`, `ShareException`, `MemberException`, … kể cả `data/fake`) đổi từ `XException('chữ Việt')` sang `XException(ErrCode.x.msg)`. Ba hàm trợ giúp có tham số chữ (`_requireEdit(verb)`, `_needEdit(verb)`, `_requireOnline(what)`) nhận `ErrCode`. `RemoteUnavailable.message` thành getter vì không dùng được extension ở giá trị mặc định `const`.
- `errMsg` tra **ngược** từ chữ Việt về mã bằng bảng dựng từ `ErrCode.values` + ARB (`errText(ErrCode)` là `switch` đủ mọi mã nên thiếu mã là lỗi biên dịch); bỏ bảng viết tay. Hành vi hiển thị không đổi, test hiện có giữ nguyên.
- Giữ nguyên `message` tiếng Việt nên mọi test cũ so sánh `e.message` vẫn đúng.

## Kiểm thử (`test/l10n/error_messages_test.dart`)
- **Siết**: tầng dữ liệu không được ném chuỗi có dấu cứng (trừ lỗi kỹ thuật cho lập trình viên); trước đây chỉ yêu cầu chuỗi nằm trong bảng. Đỏ trên mã cũ (còn 112 chuỗi cứng, và `ErrCode` chưa tồn tại).
- **Mới**: mỗi `ErrCode` có khóa ARB `err*` ở cả ba ngôn ngữ, khớp một-một (trừ câu có tham số), `msg` không trùng nhau, tra ngược đúng về mã, en/ja khác vi.

## Ảnh chụp
Tiếng Nhật, iPhone 17 Pro, sáng và tối: Thùng rác và Thư mục tải lỗi (kịch bản lỗi của repository giả, thông báo lấy từ `ErrCode`).
![Thùng rác lỗi (ja, sáng)](screenshots/trash-error-ja-light.png)
![Thùng rác lỗi (ja, tối)](screenshots/trash-error-ja-dark.png)
![Thư mục lỗi (ja, sáng)](screenshots/folders-error-ja-light.png)
![Thư mục lỗi (ja, tối)](screenshots/folders-error-ja-dark.png)

## Còn lại của Q61
Thông báo có tham số/động (`MemberException.conflict` ghép nhãn vai trò, `workspace_rules`, `json_export`, `calendar_labels`, `workspace_role`, `tasks_providers`…); `noteTimeText` sang giá trị có kiểu; lỗi kỹ thuật cho lập trình viên (`rrule`, zip, ics, `ArgumentError`, `StateError`) được giữ có chủ đích; mở rộng quét sang `lib/data/**`, `lib/core/**`.
