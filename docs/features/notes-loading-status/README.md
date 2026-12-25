# Màn Ghi chú không báo "Đã đồng bộ" khi chưa tải được

> Nhánh: `fix/notes-loading-status` · Ngày: 2026-12-25 · Issue #621

## Mục tiêu
Đang tải lần đầu hoặc tải lỗi thì app chưa biết gì, nên không khẳng định đã đồng bộ và không đếm "0 ghi chú".

## Cách hoạt động
- Hàng trạng thái (đồng bộ, số ghi chú, nút đổi kiểu xem) chỉ hiện khi đã có ghi chú.
- Đã kiểm cùng kiểu ở Lịch, Tìm kiếm, Thẻ: số đếm chỉ hiện sau khi có dữ liệu, không phải sửa.
- Màn Thư mục có lỗi khác (số mẫu viết cứng), ghi ở #624.

## Ảnh chụp
![Đang tải (sáng)](screenshots/notes_loading_light.png)
![Đang tải (tối)](screenshots/notes_loading_dark.png)
![Tải lỗi (sáng)](screenshots/notes_error_light.png)
![Tải lỗi (tối)](screenshots/notes_error_dark.png)

## Kiểm thử
`app/test/notes/notes_page_test.dart`: đang tải và lỗi, có mạng và ngoại tuyến. 4 ảnh golden đã sinh lại và gỡ khỏi `golden_legacy.json`.

## Ghi chú / việc còn lại
Không.
