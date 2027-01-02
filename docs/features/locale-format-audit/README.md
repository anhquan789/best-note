# Q64: định dạng ngày, giờ, số, dung lượng theo intl và ngôn ngữ ứng dụng

> Nhánh: `test/locale-format-audit` · Ngày: 2026-12-10 · Gói: WP-18 (nối Q61)

## Vấn đề
Nhiều chỗ ở `features/**` ghép tay ngày/giờ/số: `'${d.day}/${d.month}'` (thứ tự vi cho cả en/ja), `padLeft(2,'0')` cho giờ phút, `toStringAsFixed` + `replaceAll('.', ',')` (dấu phẩy kiểu Việt cho mọi ngôn ngữ).

## Thay đổi
- `l10n/formats.dart` thêm `formatClock`, `formatMonthDay`, `formatNumericDate`, `formatDecimal`, `formatByteSize` (intl; khi dữ liệu ngày chưa nạp thì rơi về dạng trung tính, không sập). `test/flutter_test_config.dart` nạp `initFormats()` như lúc khởi động app.
- Đã thay ở: Có gì mới (ngày phát hành), Nhật ký cài đặt, Lịch sử dùng, Hộp thư thông báo, Cài đặt thông báo (giờ yên lặng), Tầm với, Gói và dung lượng (GB), Xuất ghi chú (dung lượng), Tệp đính kèm, Lưu trữ, bộ chọn giờ, múi giờ, nhắc việc, hạn việc, nguồn việc, lọc "sửa trong khoảng", chèn giờ/ngày nhanh vào ghi chú (theo ngôn ngữ lúc chèn), phiên bản ghi chú, giờ Google Calendar, màn hạn việc, gán việc. Chỗ đã có `CalendarLabels.hm` (hỗ trợ 12 giờ) dùng lại thay vì padLeft.
- Kết quả vi giữ nguyên với toàn bộ test cũ (một chữ số thập phân cố định, không nhóm nghìn ở dung lượng); khác biệt thật chỉ ở en/ja: ngày/tháng đúng thứ tự, dấu thập phân chấm.

## Kiểm thử (`test/l10n/locale_format_test.dart`)
- Bộ dò cấm ghép tay ở `lib/features/**` và `lib/core/widgets/**` (có test dương và âm; chú thích bị bỏ qua).
- Bài đo vi/en/ja: giờ `09:05`; ngày/tháng vi `5/12`, en/ja `12/5`; ngày số vi `5/12/2026`, en `12/5/2026`, ja `2026/12/5`; số thập phân `4,5` / `4.5`; dung lượng `1,5 KB` / `1.5 KB`; ngôn ngữ lạ rơi về vi.

## Ảnh chụp
Màn "Có gì mới" (ngày phát hành 3/12/2026), iPhone 17 Pro, sáng và tối:
| | Sáng | Tối |
|---|---|---|
| vi | ![vi sáng](screenshots/whatsnew-vi-light.png) | ![vi tối](screenshots/whatsnew-vi-dark.png) |
| en | ![en sáng](screenshots/whatsnew-en-light.png) | ![en tối](screenshots/whatsnew-en-dark.png) |
| ja | ![ja sáng](screenshots/whatsnew-ja-light.png) | ![ja tối](screenshots/whatsnew-ja-dark.png) |

## Ghi chú về phạm vi
`core/utils/calendar_labels.dart` (bảng nhãn lịch theo Locale, đã đúng thứ tự từng ngôn ngữ) và định dạng RRULE/ICS/tên tệp (không phải chữ hiển thị) để ngoài; bộ dò không quét chúng.
