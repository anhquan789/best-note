# Đa ngôn ngữ phần còn lại, đợt 12: thông báo lỗi của tầng dữ liệu (Q56)

> Nhánh: `feat/i18n-rest-data-1` · Ngày: 2026-12-10 · PR: xem PR của nhánh này

Hàng đợi Q56, WP-18 lát 4, đợt 12 (sau #234). **Q56 chưa hoàn tất.**

## Mục tiêu
Các `*Exception.message` của tầng `data/` (không có quyền, mất mạng, không tìm thấy, bị sửa ở nơi khác…) là tiếng Việt cố định nên en/ja vẫn hiện tiếng Việt trong thanh thông báo, thẻ lỗi và hộp thoại. Đổi sang ngôn ngữ đang chọn mà không đổi chỗ ném lỗi.

## Cách hoạt động
- `app/lib/l10n/error_l10n.dart`: `context.l10n.errMsg(message)` tra bảng thông báo tiếng Việt đã biết (~80 câu) sang khóa ARB `err*` (vi/en/ja); câu có tham số (vai trò bị đổi ở nơi khác) khớp bằng regex; câu lạ (lỗi kỹ thuật) trả nguyên văn.
- 52 chỗ hiển thị `e.message` trong `lib/features` và `lib/core` đổi sang `errMsg`; chỗ có `await` thì lấy `l10n` trước khi chờ (không dùng `context` qua khoảng bất đồng bộ).
- Không động tới nơi ném lỗi và test cũ: tiếng Việt vẫn là ngôn ngữ mặc định nên `message` giữ nguyên văn.
- Sửa kèm: `StateBlock` (khối lỗi/rỗng dùng chung) không có lề ngang nên câu dài (đặc biệt tiếng Nhật) chạm sát mép màn hình; thêm lề `AppTokens.s4`. Golden hiện có không đổi.

## Ảnh chụp
Tiếng Nhật (`ja`), iPhone 17 Pro, sáng và tối: Thùng rác và Thư mục khi tải lỗi (kịch bản lỗi của repository giả).
![Thùng rác lỗi (ja, sáng)](screenshots/trash-ja-light.png)
![Thùng rác lỗi (ja, tối)](screenshots/trash-ja-dark.png)
![Thư mục lỗi (ja, sáng)](screenshots/folders-ja-light.png)
![Thư mục lỗi (ja, tối)](screenshots/folders-ja-dark.png)

## Kiểm thử
- `error_messages_test.dart`: mọi câu trong bảng ở vi trả nguyên văn, en/ja có bản dịch khác và không còn chữ Việt; câu có tham số; quét tầng dữ liệu: mọi thông báo Việt truyền vào `*Exception(...)` (trừ lỗi kỹ thuật và dữ liệu giả) đều nằm trong bảng; quét giao diện không còn `e.message` nguyên văn.

## Việc còn lại của Q56
Lỗi kỹ thuật không hiện cho người dùng (`rrule`, zip, ics, định dạng tệp xuất) đã được loại khỏi bảng có chủ đích; còn `settings_log` (nhật ký cài đặt), mẫu dựng sẵn (`builtin_templates`), `quick_parse`/`text_to_event`, `calendar_providers` (chuỗi hiển thị khác), `workspace_rules` (chỉ dùng cho kiểm tra, không hiển thị). Bản dịch en/ja là bản nháp, cần người bản ngữ rà lại.
