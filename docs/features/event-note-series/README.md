# Chuỗi họp, so với lần trước, ghi chú của sự kiện đã xóa (lát 2)

> Nhánh: `feat/event-note-series` · Ngày: 2026-12-05 · Gói: WP-09 (lát 2) · Màn: SCR-EVN-SERIES, SCR-EVN-PREVIOUS, SCR-EVN-DELETED, SCR-MEET-SERIES

## Mục tiêu
Họp lặp thì mỗi lần một ghi chú riêng: xem được mọi lần của chuỗi, so với lần trước và mang việc chưa xong sang, và ghi chú không mất khi sự kiện bị xóa.

## Cách hoạt động
- **SCR-EVN-SERIES** (`/notes/edit/:id/series`, nút "Các lần họp" ở thẻ sự kiện của ghi chú họp lặp): các lần họp theo thời gian (tối đa 12 lần đã họp gần nhất + 4 lần sắp tới), mỗi lần một thẻ: "Lần N", Đã họp/Đang họp/Sắp tới, giờ, và **Mở ghi chú** hoặc **Tạo ghi chú / Chuẩn bị tờ họp** (từ editor trở lên; người xem thấy "Chưa có ghi chú"). Lần đang xem được đánh dấu. Tạo ghi chú mang việc chưa xong của lần trước sang rồi mở ngay. Ngoại tuyến vẫn tạo được (đồng bộ sau).
- **SCR-MEET-SERIES** (`/calendar/meetings/series/:eventId`, thẻ "Các lần họp của chuỗi" ở màn sự kiện lặp): cùng dòng thời gian nhưng theo sự kiện, không cần mở sẵn ghi chú.
- **SCR-EVN-PREVIOUS** (`/notes/edit/:id/previous`, nút "So với lần họp trước", chỉ khi là lần thứ 2 trở đi): hai thẻ Lần trước/Lần này; nút **Mang N việc chưa xong sang lần này** (bỏ việc đã xong, việc trống và việc đã có; so không phân biệt hoa thường) xếp dưới đề mục "Từ buổi trước" rồi lưu ngay. Chưa có ghi chú lần trước → trạng thái trống có lối tới các lần họp; ngoại tuyến mà chưa tải được lần trước → "Cần mạng để tải ghi chú lần trước", không hiện trống. Người chỉ xem không có nút mang sang.
- **SCR-EVN-DELETED**: ghi chú còn liên kết tới sự kiện đã mất (ví dụ xóa ở máy khác) hiện thẻ "Sự kiện đã bị xóa — ghi chú vẫn còn" với **Gắn vào sự kiện khác** (chỉ liệt kê sự kiện chưa có ghi chú; lặp → tờ cả chuỗi, không lặp → tờ đơn) và **Giữ làm ghi chú độc lập** (gỡ liên kết, nội dung nguyên vẹn). Người chỉ xem thấy thông báo, không đổi được.

## Quyết định
- Giờ các lần họp tính theo luật lặp của sự kiện (qua giờ mùa hè vẫn 09:00 địa phương); lần "chỉ lần này" bị xóa (exdate) không có trong chuỗi và không được đếm số thứ tự. Giờ bắt đầu luôn chuẩn hóa thành UTC thuần trước khi lưu liên kết (kiểu múi giờ của thư viện làm `==` sai).
- Lỗ hổng cũ chưa làm: "Đổi tên cả chuỗi" của prototype (chỉ đổi các lần chưa diễn ra) — để lát sau. Tóm tắt/quyết định từng lần trên dòng thời gian cũng chưa có (cần cấu trúc "quyết định" trong ghi chú).
- Xóa sự kiện qua app vẫn gỡ liên kết (như cũ) nên ghi chú thành độc lập; thẻ "đã xóa" xuất hiện khi liên kết mồ côi từ đồng bộ.

## Ghi chú khóa (rà sau review #146)
Quy tắc: ghi chú đang khóa mà chưa mở (`noteIsLockedProvider`, bất kể "Ẩn xem trước") thì nội dung của nó không được đọc ra ở các màn của chuỗi họp.
- **So với lần trước** (`SCR-EVN-PREVIOUS`): lần trước đang khóa → không gọi `noteDocumentProvider`, thẻ "Lần trước" chỉ hiện "Ghi chú lần trước đã khóa" + nút **Mở khóa để xem** (đi qua màn khóa của chính ghi chú đó); không có nút mang việc sang. Mở khóa xong quay lại thì hiện bình thường. Đã sửa, có test (khóa + ẩn, khóa + không ẩn, mở khóa, không khóa).
- **Tạo ghi chú cho lần mới**: lần trước đang khóa → không đọc và **không sao chép việc** sang ghi chú mới (quyết định rõ: kênh sao chép nội dung bị chặn). Có test.
- **Các lần họp** (`SCR-EVN-SERIES`, `SCR-MEET-SERIES`): chỉ hiện số lần, giờ, trạng thái và nút mở; test xác nhận không tải nội dung ghi chú nào. Mở ghi chú khóa đi qua redirect của #142.
- **Sự kiện đã xóa** (`SCR-EVN-DELETED`): chỉ thao tác liên kết, không đọc nội dung.

## Ảnh chụp
![Ghi chú (sáng)](screenshots/note-light.png) ![Ghi chú (tối)](screenshots/note-dark.png)
![Các lần họp (sáng)](screenshots/series-light.png) ![Các lần họp (tối)](screenshots/series-dark.png)
![So với lần trước (sáng)](screenshots/previous-light.png) ![So với lần trước (tối)](screenshots/previous-dark.png)
![Sự kiện đã xóa (sáng)](screenshots/deleted-light.png) ![Sự kiện đã xóa (tối)](screenshots/deleted-dark.png)

SCR-MEET-SERIES dùng đúng widget của SCR-EVN-SERIES (chỉ khác thanh tiêu đề) nên không chụp riêng.

## Kiểm thử
- `test/meeting/event_note_series_test.dart`: logic thuần (đỏ trước): chia đã họp/sắp tới, đang diễn ra, ghi chú từng lần, exdate, giờ mùa hè (America/New_York), sự kiện không lặp, UTC thuần, mang việc (lọc/dedupe/vị trí đề mục), trạng thái liên kết.
- `test/editor/event_series_ui_test.dart`: các lần họp (mở/tạo/mang việc/quyền/ngoại tuyến/trống), so với lần trước (hai thẻ, mang sang lưu thật, quyền, chưa có, ngoại tuyến, không phải một lần), sự kiện đã xóa (giữ, gắn lại, quyền, không thẻ).
- Test editor cũ thêm giả lập `eventNoteLinkStateProvider = none` (editor giờ đọc lịch); không đổi khẳng định.
