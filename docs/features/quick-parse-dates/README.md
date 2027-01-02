# Q66: câu nhập nhanh hiểu ngày cụ thể, "tuần sau" và khoảng giờ

> Nhánh: `feat/quick-parse-dates` · Ngày: 2026-12-10 · Gói: WP-18 (nối Q62)

## Thay đổi
`parseQuick(input, {lang, today})` thêm (gỡ `TODO(M4)` tương ứng):
- **Ngày cụ thể**: vi "15/12", "ngày 5 tháng 12"; en "Dec 5", "Nov 25th", "5 Dec", "12/25"; ja "12月5日", "12/25". Cần `today` để biết năm: ngày đã qua thì lấy năm sau.
- **Tuần sau**: vi "tuần sau/tới", en "next week", "next Monday", ja "来週"; một mình thì +7 ngày, đi kèm thứ thì thứ đó của tuần sau (`QuickParse.weekOffset`).
- **Khoảng giờ**: "2-3pm", "2pm-3:30pm", "11-1pm", "14-15h", "9h-10h30", "14:00-15:30", "14時-15時30分", "12時〜13時": giờ bắt đầu + `durationMinutes` suy ra; thời lượng nói rõ ("trong 2 tiếng") thắng.
- **Không đoán**: "5/12" khi chưa biết ngôn ngữ ứng dụng mà cả hai vế ≤ 12 thì để nguyên trong tên (khi biết ngôn ngữ thì vi ngày/tháng, en/ja tháng/ngày); ngày không tồn tại ("31/2") và số có gạch ngang không có dấu hiệu giờ ("Chương 2-3") giữ nguyên; thiếu `today` thì không đọc ngày.
- Màn Tạo nhanh sự kiện truyền `today`, áp thời lượng suy ra và ngày của tuần sau.

## Kiểm thử
`test/quick_parse_multilang_test.dart`: 4-5 câu mỗi dạng cho từng vi/en/ja (ngày cụ thể gồm ca năm đã qua, tuần sau, khoảng giờ gồm "11-1pm"), ca mơ hồ, ca ngày không tồn tại, ca số không phải giờ. `quick_parse_test.dart` giữ nguyên.

## Ảnh chụp
Phần phân tích không đổi giao diện; ảnh dùng để xác nhận màn Tạo nhanh (en, iPhone 17 Pro) hiểu "Dentist Dec 25 2-3pm" thành Friday 12/25, 2:00-3:00 PM:
![Tạo nhanh (en, sáng)](screenshots/quick-event-en-light.png)
![Tạo nhanh (en, tối)](screenshots/quick-event-en-dark.png)
