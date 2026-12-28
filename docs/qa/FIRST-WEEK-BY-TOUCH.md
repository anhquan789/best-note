# Tuần đầu bằng cảm ứng ở bản phát hành (Q378)

> Nhánh `test/first-week-by-touch` · 2026-12-28 · Chỉ thêm bài kiểm, không đổi mã app, không có chữ mới. Bổ sung cho [`FIRST-WEEK-RELEASE.md`](FIRST-WEEK-RELEASE.md) (bài đó ghi dữ liệu bằng cách gọi thẳng kho).

## Bài kiểm
`app/test/release/first_week_by_touch_test.dart`, chạy cho **vi, en, ja**. Dựng giống `first_week_journey_test.dart` (phát hành, SQLite thật trên đĩa, prefs giữ qua các lần mở) nhưng **chỉ bấm và gõ**; repository chỉ dùng để đọc kết quả.

| Bước (chỉ bấm, gõ) | Kiểm |
|---|---|
| Cài mới → dùng thử → tạo không gian → Mở ghi chú | Vào thẳng danh sách |
| Biểu ngữ "Tùy chỉnh nhanh" → Để sau; **Tạo ghi chú** → Trống → gõ tiêu đề, gõ nội dung | — |
| **Xuống nền ngay sau khi gõ** (inactive → hidden → paused, chưa tới 600 ms hẹn giờ tự lưu) | DB **đã có** ghi chú ngay lúc đó |
| Gỡ cây widget rồi mở lại (đi ngược hidden → inactive → resumed) | Vào thẳng danh sách; tiêu đề và nội dung còn đủ |
| Màn Thư mục → Tạo → gõ tên → Lưu | Thư mục có trong DB và trên màn |
| Màn Thẻ → gõ ô tìm → "Tạo thẻ" | Thẻ có trong DB |
| Lịch → nút tạo sự kiện → gõ → Lưu | Sự kiện có trong DB |
| Trang ngày → Thêm vào ngày này → Việc mới → gõ → Thêm | Việc có trong DB |
| Tắt mở lại | Ghi chú, thư mục, thẻ còn đủ |
| Giữ lâu ghi chú → Xóa; Thùng rác → Khôi phục | Mất khỏi danh sách rồi quay lại |
| Ngôn ngữ → chọn ngôn ngữ khác; Giao diện → Tối; tắt mở lại | Ngôn ngữ, giao diện giữ; không về màn đầu |

Sau mỗi bước vẫn kiểm: không ngoại lệ chưa bắt, không chữ giả lập hoặc "chưa khả dụng", không vòng quay vô định.
Để đến được màn Thư mục, Thẻ, Lịch, trang ngày, Ngôn ngữ, Giao diện, bài **mở thẳng địa chỉ** (`go`) rồi mới bấm; việc đi tới từng màn bằng menu chưa được kiểm ở đây.

## Kết quả
Cả ba ngôn ngữ xanh, **không tìm ra lỗi mới**, nên không có PR sửa lỗi kèm theo. Hai lần thử phá để chắc bài có răng:
- Bỏ lệnh ghi khi xuống nền của màn soạn (`didChangeAppLifecycleState`) thì bài đỏ ở bước "xuống nền phải ghi ngay". Lần đầu bài **không** đỏ vì chờ thêm 600 ms làm hẹn giờ tự lưu chạy trước; đã đổi sang đọc DB ngay sau lúc xuống nền.
- Đổi DB đĩa thành bộ nhớ (như bài `first_week_journey_test.dart`) thì đỏ ở bước mở lại.

## Điều ghi nhận (không phải lỗi)
- Lần đầu vào danh sách trống, bảng hỏi "Tùy chỉnh nhanh" hiện một lần ở cuối màn (bảng kéo lên, đóng bằng "Để sau", vuốt hay bấm ra ngoài); đóng rồi mới bấm được "Tạo ghi chú". Danh sách trống không có nút nổi (chỉ hiện khi đã có ghi chú).
- Thông báo "đã tạo sự kiện" phủ lên nút "Thêm vào ngày này" của trang ngày trong vài giây đầu.
- Trình mô phỏng vòng đời của test phải đi từng bậc (resumed → inactive → hidden → paused và ngược lại), nếu không Flutter báo chuyển trạng thái sai.

## Chưa làm
Đi tới các màn bằng menu và ngăn kéo; sửa nội dung ghi chú đã có rồi tắt ngay; nhập tệp, đính kèm, bình luận.
