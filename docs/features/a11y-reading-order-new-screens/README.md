# Q93: thứ tự đọc của trình đọc màn hình cho các màn đổi ở Q76–Q90

> Nhánh: `test/a11y-reading-order-new-screens` · Ngày: 2026-12-12 · Gói: WP-19 (nối Q75, `test/a11y/reading_order_test.dart`)

## Thay đổi
- Thêm `app/test/a11y/reading_order_new_screens_test.dart`: dùng đúng bộ kiểm của Q75 (`readingOrder` và `violations`, import từ `reading_order_test.dart`, không nới ngoại lệ nào) cho 7 màn × vi/ja = 14 bài:
  1. Ghi chú mới (có thư mục mặc định)
  2. Xóa không gian (nút giữ + thao tác thay thế)
  3. Bảng gợi ý thiết lập lần đầu
  4. Trang "chưa có dữ liệu, cần mạng"
  5. Bảng thao tác ghi chú, chủ sở hữu
  6. Bảng thao tác ghi chú, người xem
  7. Việc từ cuộc họp (có nút theo người)
- Quy tắc kiểm (không đổi): tiêu đề/Quay lại đứng trước nội dung; nút chính sau nội dung; không hai nút liền kề trùng nhãn; không nút chạm được thiếu nhãn; nhãn không tự lặp; vùng chạm ≥ 44.

## Vi phạm tìm thấy và đã sửa
Chỉ màn **Ghi chú mới** vi phạm, ở cả vi và ja: nhãn tự lặp ("Khách hàng Khách hàng", "Họp Họp", "フォルダーなし フォルダーなし"…) do `Semantics(label)` bọc `GestureDetector` có `Text` cùng chữ nên trình đọc đọc hai lần (cùng kiểu lỗi đã sửa ở Q75). Sửa bằng `onTap` + `excludeSemantics: true`:
- `app/lib/features/notes/new_note_page.dart:181` (`_Pick`: nút chọn thư mục, 4 nút)
- `app/lib/features/notes/new_note_page.dart:248` (`_WideCard`: thẻ "Ghi chú nhanh")
- `app/lib/features/notes/new_note_page.dart:283` (`_TplChip`: mẫu và "Xem tất cả mẫu", 5 nút)

Sáu màn còn lại sạch ngay từ đầu (không vi phạm). Hình ảnh không đổi nên golden Q70/Q91 không đổi.

## Giới hạn
- Bộ kiểm chỉ duyệt cây ngữ nghĩa tĩnh ở khung 402×874, 100% chữ (như Q75); không thay cho thử bằng VoiceOver thật.
- "Thao tác thay thế" của nút giữ để xóa được kiểm bằng widget test riêng ở Q84; ở đây chỉ kiểm nhãn, thứ tự và vùng chạm của nút.
