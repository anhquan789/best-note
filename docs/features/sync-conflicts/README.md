# Gộp xung đột giữa hai máy và kéo lại tài liệu bị bỏ qua

> Nhánh: `feat/sync-conflicts` · Ngày: 2026-12-17 · PR: (xem PR) · Q161 = lát 6 của `docs/SYNC-DESIGN.md` §3.2

## Mục tiêu
Hai máy sửa cùng một bản ghi khi ngoại tuyến rồi đồng bộ lại thì hội tụ mà **không mất chữ của người dùng**; chỉ khi hai bên sửa CÙNG một khối nội dung mới chờ người dùng chọn. Kèm sửa một lỗ hổng của kéo về (#471). **Chưa nối vào app, không có giao diện mới**: ảnh là kết quả thật của bộ test.

## Sửa lỗ hổng kéo về (#471)
Con trỏ kéo về đi qua cả tài liệu bị BỎ QUA vì bản cục bộ còn thao tác chờ; nếu thao tác đó sau đó bị từ chối/bỏ thì bản từ xa không bao giờ được kéo lại. Nay: tài liệu bị bỏ qua được ghi vào bảng `sync_deferred` (lược đồ **v14**), con trỏ vẫn tiến (không đọc lại cả trang), và **mỗi lượt kéo thử lại** các tài liệu đó: còn thao tác (chờ/xung đột/bị từ chối) thì giữ; hết thao tác thì đọc trực tiếp bản từ xa và **áp dụng ép** (cùng số revision không có nghĩa là cùng nội dung khi thao tác chờ đã bị bỏ); tài liệu không còn trên máy chủ thì quên; mất mạng thì giữ nguyên danh sách.

## Cách gộp
- **Ghi chú, nội dung:** gộp ba bên có sẵn (khác khối tự gộp; cùng khối thành xung đột chờ chọn; một bên xóa khối bên kia sửa thì giữ khối). Nay bản gốc lấy từ lần sửa nội dung ĐẦU của ghi chú trong hàng đợi (kể cả khi đứng sau một thao tác thuộc tính).
- **Ghi chú, thuộc tính (thẻ, màu, biểu tượng, thư mục, thùng rác):** gộp theo trường và **luôn tự gộp**: trường tôi đã đổi thắng (bản đẩy sau thắng), trường khác lấy của máy chủ; **thùng rác: "đã xóa" thắng** (tôi bỏ vào thùng rác thì thắng; tôi khôi phục nhưng máy chủ đã xóa thì khôi phục thua). Trước đây thao tác chỉ đổi thuộc tính (không có bản gốc) luôn thành xung đột chờ người dùng. Máy chủ nay trả cả `deletedBy`.
- **Sự kiện, việc:** `FieldConflictResolver` gộp theo trường ba bên: bản gốc (`baseDoc`, nay được ghi khi sửa sự kiện/việc) so với bản của tôi cho biết trường nào tôi đổi; trường tôi đổi thắng, trường khác lấy của máy chủ; gửi lại MỘT thao tác chỉ mang trường tôi đổi. Thiếu bản gốc (thao tác cũ) thì không tự gộp. Máy chủ từ chối (đã xóa) vẫn đi đường "bị từ chối", bản cục bộ còn nguyên.
- **Nhật ký đồng bộ:** bảng `sync_log` (v14), mỗi lần tự gộp một dòng chỉ gồm loại, thực thể, mã và tên trường (KHÔNG có nội dung người dùng), giữ 200 dòng gần nhất. Màn hiển thị nhật ký chưa làm.
- Bản cục bộ sau khi gộp = đúng thứ máy chủ sẽ có sau khi gửi (revision = máy chủ, +1 nếu còn gì để gửi).

## Ảnh chụp
![Kết quả test (sáng)](screenshots/conflicts-tests-light.png)
![Kết quả test (tối)](screenshots/conflicts-tests-dark.png)

## Kiểm thử
- `test/data/sync/pull_deferred_test.dart` (6 ca), `conflict_merge_test.dart` (ghi chú: thuộc tính khác/cùng, nội dung A + thẻ B, thư mục + màu, thùng rác, khác/cùng khối, xóa hẳn so với sửa; sự kiện/việc: khác trường/cùng trường/việc/bị từ chối/không có bản gốc; nhật ký), `migration_v14_test.dart`; hai `AppDatabase` hội tụ trên bộ nhớ và **Firestore Emulator** (`emulator_pull_test.dart`: thuộc tính + thùng rác, khác/cùng khối, kéo lại tài liệu bị bỏ qua). Emulator: 49 test đạt.
- Ca sự kiện/việc dùng **cổng giả** vì đẩy sự kiện/việc lên Firestore là Q160 (#473), chưa vào `staging`; sau khi #473 merge nên thêm bản Emulator cho các ca này.

## Ghi chú / việc còn lại
- **Chưa kiểm:** Firestore thật; nối vào app (Q162); màn nhật ký đồng bộ; kéo về cho sự kiện/việc/thẻ/mẫu (PullEngine mới có thư mục và ghi chú, nên ca sự kiện/việc dựng sẵn bản đồng bộ ở máy thứ hai).
- Hạn chế đã biết: `_gather` đọc mọi thao tác chờ/xung đột của ghi chú nên gộp một lần cho cả cụm; xung đột nội dung do người dùng chọn (`resolve`/`keepMine`) cũng áp quy tắc thuộc tính ở trên.
