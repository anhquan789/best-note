# Bình luận neo đoạn (lát 1)

> Nhánh: `feat/comments-ui` · Ngày: 2026-12-05 · Gói: WP-07 (lát 1) · Màn: SCR-CMT-LIST, SCR-CMT-NEW, SCR-CMT-THREAD (kèm trạng thái SCR-CMT-ORPHAN)

## Mục tiêu
Góp ý đúng chỗ trong ghi chú: bình luận gắn vào một đoạn, trả lời, đánh dấu đã xử lý, và không mất khi đoạn bị xóa.

## Cách hoạt động
- **Lối vào**: chip "Bình luận · N" (N = số luồng đang mở) ở đầu trình soạn thảo → `/notes/edit/:id/comments`.
- **SCR-CMT-LIST**: bình luận gom theo đoạn, đúng thứ tự đoạn trong ghi chú; đoạn hiện dạng trích dẫn; mỗi luồng là một thẻ (người, thời gian, nội dung, số trả lời, nhãn "Đã xử lý"). Lọc Đang mở (mặc định) / Đã xử lý / Tất cả. Luồng của đoạn đã xóa gom riêng ở "Bình luận của đoạn đã xóa". Nút "Thêm bình luận" cho người bình luận trở lên; người xem chỉ đọc kèm giải thích. Trạng thái: đang tải, lỗi (thử lại), không có quyền xem ghi chú, rỗng, ngoại tuyến, và **release chưa có cổng → "Bình luận chưa khả dụng ở bản này"**.
- **SCR-CMT-NEW** (`/comments/new?block=`): chọn hoặc đổi đoạn, viết nội dung (tối đa 2000 ký tự, bộ đếm, không cắt đôi ký tự), gửi → mở luồng. Ngoại tuyến vẫn gửi được; lỗi lưu giữ nguyên chữ và báo lỗi.
- **SCR-CMT-THREAD** (`/comments/:tid`): đoạn được bình luận, các bình luận theo thời gian, trả lời, "Đánh dấu đã xử lý"/"Mở lại" (ghi người xử lý), sửa/xóa **chỉ bình luận của mình** (xóa mềm → "Bình luận đã xóa", có xác nhận). Luồng mồ côi có biểu ngữ "Đoạn gốc đã bị xóa — bình luận vẫn còn", vẫn đọc/trả lời/xử lý được và "Gắn vào đoạn khác" được.

## Thuật toán neo (logic thuần, `data/comments/comments.dart`)
- Neo theo **id khối**, không theo nội dung: sửa chữ hoặc đổi chỗ khối thì bình luận đi theo. Khối bị xóa → luồng thành mồ côi (không bị xóa). Khối quay lại (ví dụ khôi phục bản cũ) → tự gắn lại đúng chỗ.
- Trích dẫn chụp lúc tạo (≤ 80 ký tự); `reattach` đổi khối và trích dẫn, giữ nguyên bình luận.
- Quyền khớp `canComment` trong `firebase/permissions.json`: thêm, trả lời, xử lý từ người bình luận trở lên; sửa/xóa chỉ của mình; người xem chỉ đọc.

## Quyết định
- Bản này dùng kho giả trong bộ nhớ ở debug; **release chưa có cổng thật nên báo "chưa khả dụng"** (đúng nghiệm thu). "Lưu cục bộ (Drift) + outbox" cần bảng mới và migration v11 — để lát sau cùng cổng máy chủ; giao diện đã đi qua `CommentsRepository` trừu tượng nên chỉ thay bản cài đặt.
- Chưa làm: @nhắc đến (SCR-CMT-MENTION), thông báo trả lời bình luận, nhắn từ vị trí con trỏ/chọn chữ trong editor (hiện chọn đoạn trong màn "Thêm bình luận"), xem bình luận ngay cạnh đoạn trong editor.

## Ảnh chụp
![Chip ở trình soạn thảo (sáng)](screenshots/note-light.png) ![Chip ở trình soạn thảo (tối)](screenshots/note-dark.png)
![Danh sách (sáng)](screenshots/list-light.png) ![Danh sách (tối)](screenshots/list-dark.png)
![Thêm bình luận (sáng)](screenshots/new-light.png) ![Thêm bình luận (tối)](screenshots/new-dark.png)
![Luồng (sáng)](screenshots/thread-light.png) ![Luồng (tối)](screenshots/thread-dark.png)
![Luồng mồ côi (sáng)](screenshots/orphan-light.png) ![Luồng mồ côi (tối)](screenshots/orphan-dark.png)

## Kiểm thử
- `test/comments/comments_logic_test.dart` (đỏ trước): chuẩn hóa nội dung, trích dẫn, neo/mồ côi/gắn lại/tự gắn lại, gom luồng và lọc, thao tác (tạo, trả lời, xử lý, sửa, xóa mềm), quyền theo vai trò.
- `test/comments/comments_providers_test.dart`: kiểm quyền, nội dung trống, trả lời/xử lý/sửa/xóa chỉ của mình, gắn lại, lỗi lưu giữ nguyên trạng thái cũ, lỗi tải, release chưa khả dụng, đếm luồng đang mở.
- `test/comments/comments_pages_test.dart`: ba màn và mọi trạng thái (đang tải/lỗi/rỗng/không quyền/ngoại tuyến/release), người xem chỉ đọc, luồng mồ côi và tự gắn lại khi đoạn quay về.
- Bắt được một lỗi đua khi viết: thêm luồng trước khi lần tải đầu xong bị ghi đè → các thao tác đợi `future` của lần tải đầu.
