# Q70: golden 8 màn chính ở vi/en/ja

> Nhánh: `test/golden-multilang-key-screens` · Ngày: 2026-12-11 · Gói: WP-18/WP-19 (nối Q57, Q63)

## Mục đích
Q57 và Q63 đã duyệt mọi route về tràn chữ ở ja/en/vi nhưng chưa khóa bố cục bằng ảnh. Test này khóa bố cục 8 màn chính theo ngôn ngữ và theme để thay đổi giao diện hoặc chữ dịch gây lệch bị phát hiện ngay.

## Danh sách màn và lý do chọn
| Màn | Route | Lý do |
|---|---|---|
| Ghi chú | `/notes` | màn chính, danh sách, thanh trạng thái, nhãn thời gian |
| Soạn ghi chú | `/notes/edit/n2` | nhiều nút chữ dài (Tệp đính kèm, Lịch sử, Bình luận...) |
| Lịch ngày | `/calendar/day` | lưới giờ, ngày/giờ theo ngôn ngữ |
| Chi tiết sự kiện | `/calendar/event/e1` | khối ngày giờ, múi giờ, đếm ngược |
| Tìm kiếm | `/notes/search` | ô tìm, gợi ý, trạng thái rỗng |
| Cài đặt | `/settings` | danh sách nhóm dài, tên ngôn ngữ |
| Gói và giới hạn | `/settings/plan` | câu dài, thẻ thông tin, số liệu |
| Thông báo | `/notifications` | nhóm theo ngày, giờ/ngày gọn |

48 ảnh = 8 màn × vi/en/ja × sáng/tối, chữ 100%. Chạy qua `BestNoteApp` thật (router, theme, ngôn ngữ như app) với dữ liệu giả có sẵn và đồng hồ cố định (10/12/2026 09:00 giờ Việt Nam); ghép chung font Roboto của `test/support/test_fonts.dart` và bộ so sánh có dung sai của `test/support/golden_comparator.dart` (0,5% điểm ảnh, vì ảnh sinh trên macOS còn CI chạy Linux).

## Dung lượng và ổn định
- Khung 300×440 điểm ảnh (đã cắt nhỏ để vừa ngân sách): tổng **1.418.828 byte** (≈1,35 MiB) cho 48 ảnh, dưới ngưỡng 1,5 MB.
- Chạy 3 lần liên tiếp cục bộ đều đạt (đồng hồ cố định, không phụ thuộc ngày giờ thật).

## Cách cập nhật ảnh
```bash
cd app && flutter test --update-goldens test/golden/key_screens_multilang_test.dart
```
Xem diff ảnh trong PR trước khi commit; ảnh nằm ở `app/test/golden/key_<màn>_<ngôn ngữ>_<theme>.png`.

## Giới hạn cần biết
- **Chữ Nhật hiện là ô vuông (tofu)** trong ảnh: môi trường test chỉ nạp Roboto (không có font CJK, SDK Flutter không kèm). Ảnh ja vẫn khóa được bố cục và độ rộng (mỗi ký tự chiếm ô vuông cố định) nhưng không đọc được chữ; muốn đọc được cần bổ sung font CJK vào `test/support/test_fonts.dart`, việc này để PR riêng.
- Dữ liệu mẫu của app giả (tên ghi chú, sự kiện) là tiếng Việt ở cả ba ngôn ngữ; chỉ chữ giao diện đổi theo ngôn ngữ.
- Ảnh sinh trên macOS; nếu CI Linux lệch quá dung sai thì cập nhật ảnh bằng lệnh trên từ máy CI hoặc nới `tolerance` có lý do.
