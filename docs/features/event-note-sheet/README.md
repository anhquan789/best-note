# Ghi chú gắn với sự kiện (lát 1)

> Nhánh: `feat/event-note-sheet` · Ngày: 2026-12-04 · Gói: WP-09 · Màn: SCR-EVN-NOTE, SCR-EVN-ACCESS, SCR-EVN-OFFLINE

## Mục tiêu
Mở một ghi chú thuộc sự kiện thì thấy ngay nó thuộc sự kiện/lần họp nào, ai xem và sửa được, và khi ngoại tuyến mà ghi chú chưa tải về thì báo rõ chứ không hiện ghi chú trống.

## Cách hoạt động
- **SCR-EVN-NOTE**: thẻ "Từ sự kiện · tự cập nhật" ở đầu ghi chú: tên sự kiện, giờ (theo múi giờ người xem), nơi, số người được mời, "Lần N của chuỗi" (đếm theo các lần thật sự diễn ra, bỏ lần bị loại) hoặc "Ghi chú chung của cả chuỗi". Nút **Mở sự kiện** (đúng lần họp) và **Ai xem và sửa**. Ghi chú thường không có thẻ. Dữ liệu lấy từ liên kết `event_notes` và lịch sẵn có, đổi sự kiện thì thẻ đổi theo.
- **SCR-EVN-ACCESS** (`/notes/edit/:id/access`): danh sách thành viên, mình lên đầu, rồi chủ sở hữu → quản trị viên → người chỉnh sửa → người bình luận → người xem. Mỗi người có nhãn Xem/Bình luận/Sửa theo **vai trò** (cùng quy tắc `canEdit/canComment` của app). Được mời vào sự kiện chỉ nhận thông báo, không đổi quyền; người ngoài không gian không xem được.
- **SCR-EVN-OFFLINE**: mở ghi chú lỗi khi đang ngoại tuyến → "Chưa có dữ liệu của ghi chú này" (kèm Thử tải lại / Về danh sách), vẫn giữ biển báo ngoại tuyến; không dựng khung ghi chú trống. Lỗi không có quyền luôn giữ màn không có quyền; lỗi khi trực tuyến vẫn là lỗi chung.

## Ảnh chụp
![Ghi chú từ sự kiện (sáng)](screenshots/note-light.png)
![Ghi chú từ sự kiện (tối)](screenshots/note-dark.png)
![Ai xem và sửa (sáng)](screenshots/access-light.png)
![Ai xem và sửa (tối)](screenshots/access-dark.png)
![Chưa tải về máy (sáng)](screenshots/offline-light.png)
![Chưa tải về máy (tối)](screenshots/offline-dark.png)

## Kiểm thử
- `test/meeting/event_note_source_test.dart`, `note_access_test.dart`, `editor_failure_test.dart`: logic thuần (đỏ trước, xanh sau).
- `test/note_export_lock/note_lock_router_test.dart`: thêm `access` vào các màn con bị chặn khi ghi chú khóa chưa mở (trang quyền đi qua `redirect` khóa của #142).
- `test/editor/event_note_ui_test.dart`: thẻ, nút mở đúng lần họp, trang quyền, ba trạng thái ngoại tuyến/lỗi/không quyền.
- Ba file test editor cũ chỉ thêm giả lập "không thuộc sự kiện" (editor giờ đọc lịch), không đổi khẳng định.

## Ghi chú / việc còn lại
- Tiêu đề thanh trên của màn lỗi vẫn là "Ghi chú mới" (có sẵn từ trước, chưa sửa).
- Lát 2 (SCR-EVN-PREVIOUS/SERIES/DELETED) làm ở nhánh khác. Chuỗi tiếng Việt cứng chờ i18n.
