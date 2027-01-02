# Tuần đầu của người dùng mới ở bản phát hành (Q375)

> Nhánh `test/first-week-release` · 2026-12-28 · Chỉ thêm bài kiểm, không đổi mã app. Không có chữ mới, không có ảnh (không đổi giao diện).

## Bài kiểm
`app/test/release/first_week_journey_test.dart`, chạy ba lần cho **vi, en, ja**. Khác `release_boot_smoke_test.dart` (một lần mở, DB trong bộ nhớ): ở đây DB là **tệp SQLite thật trên đĩa** (`appDatabaseOpenerProvider` trỏ vào thư mục tạm), prefs giữ qua các lần mở, và app được **tắt (gỡ cây widget, đóng DB) rồi mở lại** hai lần.

Chế độ phát hành: `releaseModeProvider`, dữ liệu thật, `bootRoleOverride(debug: false)`; chỉ thay plugin nền tảng (thông báo, chia sẻ tệp, thư mục xuất).

| Bước | Kiểm |
|---|---|
| Cài mới → chào mừng → đăng nhập cục bộ (dùng thử) → đồng ý → giới thiệu → tạo không gian → mở ghi chú | Đúng từng màn; người mới **không có** ghi chú, thư mục, thẻ, thùng rác mẫu |
| Tạo ghi chú (trong thư mục, gắn thẻ), thư mục, thẻ, việc, sự kiện | Ghi được |
| **Tắt mở lại** | Vào thẳng danh sách ghi chú (không bắt đăng nhập lại); ghi chú, thẻ gắn, thư mục, thẻ còn đủ từ tệp trên đĩa |
| Tìm theo nội dung, xóa vào thùng rác, xem thùng rác, khôi phục | Đúng kết quả; khôi phục xong ghi chú về danh sách |
| Xuất cả không gian | Bản xuất có đủ ghi chú, thư mục, thẻ, sự kiện, việc; mở màn xuất ghi chú |
| Đổi ngôn ngữ và giao diện (tối), vào Cài đặt, **tắt mở lại** | Ngôn ngữ và giao diện được giữ; không bị đưa về màn đầu; ghi chú còn, thùng rác rỗng |

Sau **mỗi** màn/bước (`clean`): không ngoại lệ chưa bắt; không chữ "giả lập"/"simulated"/"シミュレーション"/"lorem" hay "chưa khả dụng"; không vòng quay vô định (vòng tiến độ có giá trị, như vòng số ngày còn lại ở thùng rác, không tính).

## Kết quả
Cả ba ngôn ngữ **xanh ngay lần đầu, không tìm ra lỗi mới**, nên không có PR sửa lỗi kèm theo. Đã thử phá: đổi DB đĩa thành DB bộ nhớ thì bài đỏ ở bước "tắt mở lại", nên bài thực sự kiểm việc lưu qua các lần mở.

Hai điều ghi nhận khi viết bài (không phải lỗi):
- Đóng app khi màn "Không gian đã tạo" chưa bấm **Mở ghi chú** thì lần mở sau vào lại màn chọn không gian (cờ đã chọn chỉ lưu khi bấm). Hợp lý, bài kiểm bấm nút rồi mới đóng.
- Truy vấn theo dõi của Drift hẹn giờ trong vùng thời gian giả của test; việc ghi DB phải vừa chạy thật vừa bơm khung (hàm `T` trong bài), nếu không bị treo.

## Chưa làm
Chỉ đi qua tầng kho dữ liệu và các màn chính; nhập/xuất tệp qua bảng chia sẻ thật, đính kèm, bình luận, ghi chú khóa nằm ngoài lần này (đã có `release_boot_smoke_test.dart` cho đính kèm và chia sẻ).
