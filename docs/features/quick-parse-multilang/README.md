# Q62: câu nhập nhanh hiểu tiếng Việt, tiếng Anh, tiếng Nhật

> Nhánh: `feat/quick-parse-multilang` · Ngày: 2026-12-10 · PR: xem PR của nhánh này · Gói: WP-18 (lát 6)

## Vấn đề trước đó
`parseQuick` trộn từ khóa vi/en/ja trong một bộ mẫu, không có ngôn ngữ ứng dụng, không hiểu thời lượng và lặp lại; `parseDateHits` (chữ thành sự kiện từ ghi chú) chỉ hiểu vi/ja, không có tiếng Anh ("tomorrow 3pm", "next Monday").

## Thay đổi
- `QuickLang { vi, en, ja }` (`fromCode`, ngôn ngữ lạ → null, không đoán). `parseQuick(input, {lang})` và `parseDateHits(text, now, {lang})` chỉ đọc từ khóa của ngôn ngữ ứng dụng đang chọn; không truyền `lang` thì hiểu cả ba như trước (test cũ giữ nguyên).
- `QuickParse` thêm `durationMinutes` ("trong 2 tiếng", "30 phút", "for 2 hours", "2時間", "30分間") và `rrule` ("hàng ngày/tuần/tháng/năm", "mỗi thứ sáu", "daily", "every Monday", "毎週月曜日", "毎日"...). Thời lượng chỉ tính khi có từ báo rõ: "Review 2 hours" vẫn là tên. Câu mơ hồ không bị đoán: từ khóa ngoài ngôn ngữ ứng dụng ở lại trong tên.
- `parseDateHits` hiểu tiếng Anh: today/tomorrow/day after tomorrow, (next) Monday..Sunday, 3pm/3:30 pm, "at".
- Màn Tạo nhanh sự kiện dùng ngôn ngữ ứng dụng (`context.l10n.localeName`), áp thời lượng và `rrule` khi lưu (`createTimed(rrule:)`) và hiện dòng "Lặp lại hằng …" (ARB `calQuickRepeat*`); màn "Chữ thành sự kiện" cũng truyền ngôn ngữ.

## Kiểm thử
`test/quick_parse_multilang_test.dart`: bảng 11, 12, 11 câu cho vi, en, ja (ngày tương đối, giờ, thời lượng, lặp lại, câu giữ nguyên); kiểm cổng ngôn ngữ; 8 ca tiếng Anh cho `parseDateHits`. `quick_parse_test.dart` và các test meeting cũ chạy nguyên văn.

## Ảnh chụp
Tiếng Nhật, iPhone 17 Pro, Tạo nhanh sự kiện với "明日15時 会議" (ngày mai, 15:00):
![Tạo nhanh (ja, sáng)](screenshots/quick-event-ja-light.png)
![Tạo nhanh (ja, tối)](screenshots/quick-event-ja-dark.png)

Ghi chú: thời lượng và lặp lại được kiểm bằng bảng test; trình mô phỏng không cho gõ chữ Nhật mà không có hộp thoại dán của hệ điều hành nên ảnh dùng câu ví dụ có sẵn.

## Chưa làm (ghi nhận)
Ngày cụ thể ("15/12", "12月5日", "Dec 5"), "tuần sau/next week" cho `parseQuick`, khoảng giờ ("2-3pm") vẫn ngoài phạm vi (TODO(M4) trong mã). `rrule.dart` là bộ đọc RRULE chuẩn, không đổi.
