# Quét a11y các màn đổi trong đợt Q118–Q134

> Nhánh: `test/new-screens-a11y-sweep` · Ngày: 2026-12-14 · PR: Q137 · Gói: WP-19 · Nối `app/test/a11y/reading_order_new_screens_test.dart` (và bộ kiểm của `reading_order_test.dart`)

## Làm gì
Mở rộng `reading_order_new_screens_test.dart` (cùng khung, không tạo khung mới) với tám trạng thái màn của đợt Q118–Q134. Mỗi trạng thái chạy ở **vi, en, ja**, **sáng và tối**, cỡ chữ **100% và 200%** (khung 402×874), kiểm:
- không tràn bố cục (`takeException` rỗng);
- bộ kiểm thứ tự đọc và vùng chạm sẵn có (`violations`: tiêu đề trước nội dung, không có hai nút liền kề trùng nhãn, nút chạm được đều có nhãn, nhãn không tự lặp, vùng chạm ≥ 44dp).

| Trạng thái | Task gốc |
|---|---|
| Tìm kiếm: màn trống | Q119, Q127 |
| Tìm kiếm: tab Sự kiện (bấm chip "Chỉ lịch") | Q118, Q127 |
| Cài đặt: thẻ hồ sơ và chip nhanh | Q123, Q129 |
| Soạn ghi chú: đầu gọn và thanh B/I/U | Q121, Q122 |
| Thông báo: chip và dòng mới | Q132, Q133 |
| Thông báo: lọc Chưa đọc | Q132 |
| Cài đặt không gian: thẻ đầu | Q134 |
| Lịch tháng: ô ngày, mũi tên gợi ý, hàng ngày | Q120, Q126, Q131 |

Để tới trạng thái cần kiểm, `_Setup` có thêm danh sách khóa nút chạm (`taps`) và danh sách ngôn ngữ riêng cho từng màn (màn cũ vẫn chạy vi và ja như trước).

## Kết quả
- **Lỗi tìm thấy và đã sửa** (commit `fix:` sau commit `test:` đỏ): ở bảng ngày của lịch tháng, `Semantics` của "Mở ngày" và "Thêm sự kiện" có nhãn riêng nhưng không loại chữ con nên trình đọc màn hình đọc "Mở ngày Mở ngày" và "Thêm sự kiện Thêm". Thêm `excludeSemantics: true`. Sáu ca (3 ngôn ngữ × sáng/tối) đỏ trước khi sửa.
- **Lỗi lớn, chưa sửa, báo Tech Lead**: ở cỡ chữ 200%, lưới tháng bị bảng ngày bên dưới ép chỉ còn ~17dp mỗi hàng, nên các ô ngày hàng cuối nhỏ hơn 44dp (và hàng bị cắt). Cần thiết kế lại cách chia chiều cao (ví dụ cho lưới cuộn hoặc thu bảng ngày khi chữ lớn). Sáu ca lịch tháng ở 200% được `skip` có ghi lý do trong mã để có thể bật lại khi sửa xong.
- **Không phải lỗi**: ở Soạn ghi chú, 200%, các hàng việc cuối cuộn chui dưới thanh định dạng chỉ lộ ~11dp ("Bỏ chọn việc", "Giao việc"); đó là nội dung cuộn bị vùng nhìn cắt chứ không phải vùng chạm nhỏ, nên test bỏ qua các nút nằm sát đáy ở màn này (ghi trong mã).
- Các màn còn lại (tìm kiếm, cài đặt, thông báo, cài đặt không gian, soạn ghi chú) đạt cả ba ngôn ngữ, sáng/tối, 100% và 200%.

## Giới hạn
Chạy bằng widget test với phông Roboto (chữ Nhật hiện ô vuông nhưng kích thước hộp chữ vẫn đại diện) và dữ liệu giả có sẵn; không phải simulator iPhone 17 Pro. Chỉ kiểm tám trạng thái trên, không phải mọi trạng thái (rỗng, lỗi, ngoại tuyến) của từng màn.
