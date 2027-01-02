# Họp và ghi chú: dấu ghi chú trên lịch và bộ lọc

> Nhánh: `feat/calendar-meeting-marks` · Ngày: 2026-12-04 · PR: xem PR trên GitHub · Gói: WP-10 (lát 1)
> Mã màn hình: `SCR-MEET-MARKS`

## Mục tiêu
Người dùng thấy ngay cuộc họp nào đã có ghi chú, cuộc họp nào đã diễn ra mà chưa ghi, lọc theo đó, và ghi nhanh cho cuộc họp đã qua.

## Cách hoạt động
- **Định nghĩa "cuộc họp"**: sự kiện CÓ GIỜ (kể cả từng lần của sự kiện lặp, bỏ các lần đã loại); sự kiện cả ngày không tính.
- **Dấu** (`MeetingMark`): `hasNote` (đã có ghi chú), `missed` (giờ kết thúc ≤ bây giờ mà chưa có ghi chú), `upcoming` (chưa/đang họp, chưa có ghi chú).
- **Ghi chú của một cuộc họp**: sự kiện lặp → liên kết đúng lần xảy ra (ghi chú CẢ CHUỖI không đánh dấu từng lần); sự kiện không lặp → `noteId` của sự kiện.
- **Bộ lọc**: Tất cả / Có ghi chú / Chưa có ghi chú (= đã họp mà chưa ghi; họp sắp tới không tính), kèm số đếm; công tắc Xem trước hiện trích đoạn ghi chú.
- **Màn hình** (`/calendar/meetings`, mở từ menu ⋮ của Lịch): dải 7 ngày từ hôm nay với chấm dấu (đặc = có ghi chú, vòng = chưa ghi, xám = sắp tới), danh sách theo ngày trong ±14 ngày (Hôm qua/Hôm nay/Ngày mai), mỗi dòng có giờ, tên, "Ghi chú" + "N việc mở" hoặc "Chưa ghi". Chạm tên mở sự kiện (kèm lần xảy ra).
- **Ghi nhanh** (editor+, cuộc họp đã qua chưa ghi): bảng "Ghi nhanh cho cuộc họp" tạo ghi chú họp theo khung chuẩn (nội dung vào mục "Ghi chú") và gắn đúng lần họp; lỗi lúc gắn thì bỏ ghi chú vừa tạo (không để ghi chú mồ côi). Kiểm quyền và nội dung trống ở tầng provider.
- Dữ liệu: dùng `calendarProvider`, `eventNotesProvider`, `tasksProvider`, `notesProvider` ở `data` (không import chéo feature). Logic thuần ở `app/lib/data/meeting/meeting_marks.dart`.
- Trạng thái: default, rỗng, không khớp bộ lọc, đang tải, lỗi (Thử lại), ngoại tuyến, chỉ xem.

## Ảnh chụp
Sáng/tối, iPhone 17 Pro (simulator, build dev, dữ liệu lịch giả; hôm nay 04/12/2026). Nhãn ngày/giờ hiện tiếng Anh vì ngôn ngữ máy giả lập là English (chuỗi giao diện tiếng Việt).

| Danh sách | Ghi nhanh |
|---|---|
| ![](screenshots/marks-light.png) | ![](screenshots/quick-light.png) |
| ![](screenshots/marks-dark.png) | ![](screenshots/quick-dark.png) |

Sau khi lưu (số đếm cập nhật) và lọc "Chưa có ghi chú" (sáng):

![](screenshots/saved-light.png) ![](screenshots/filter-miss-light.png)

Các trạng thái rỗng, không khớp, lỗi, ngoại tuyến, chỉ xem và 200% chữ được phủ bằng test (chưa chụp riêng).

## Kiểm thử
- `app/test/data/meeting/meeting_marks_test.dart` (dấu, sự kiện lặp/EXDATE/COUNT, phạm vi ngày bao gồm hai đầu, múi giờ, thứ tự, bộ lọc và số đếm).
- `app/test/data/providers/meeting_providers_test.dart` (gộp dữ liệu, ±14 ngày, ghi nhanh lặp/không lặp, quyền, nội dung trống, hoàn tác khi gắn lỗi).
- `app/test/calendar/meeting_marks_page_test.dart`, `calendar_offline_entry_test.dart` (lối vào từ menu).

## Ghi chú / việc còn lại
- Chưa có nút Tìm trong ghi chú họp (`SCR-MEET-FIND`), chuỗi họp (`SCR-MEET-SERIES`), việc từ họp (`SCR-MEET-TODO`) — các lát sau của WP-10.
- Trích đoạn "Xem trước" lấy từ đoạn đầu của ghi chú (chưa có mục "Quyết định" riêng trong khung họp).
- Ghi nhanh chưa mang việc chưa xong từ buổi trước (trang sự kiện có làm).
