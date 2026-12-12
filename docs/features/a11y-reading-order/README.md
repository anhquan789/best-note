# Q75: thứ tự đọc của trình đọc màn hình ở 8 màn chính

> Nhánh: `test/a11y-reading-order` · Ngày: 2026-12-11 · Gói: WP-19 (nối `semantics_audit_test.dart`)

## Kiểm gì (`app/test/a11y/reading_order_test.dart`, vi và ja × 8 màn của Q70)
Duyệt cây Semantics theo `traversalOrder` của Ghi chú, Soạn ghi chú, Lịch ngày, Chi tiết sự kiện, Tìm kiếm, Cài đặt, Gói và giới hạn, Thông báo:
1. Thanh trên (Quay lại/tiêu đề) đứng trước nội dung.
2. Nút hành động chính (Tạo ghi chú ở Ghi chú, Tạo sự kiện ở Lịch ngày, Sửa ở Chi tiết sự kiện) đứng sau nội dung nó tác động (nội dung bắt đầu cao hơn nút, trừ thanh điều hướng dưới).
3. Không có hai nút liền kề trùng nhãn.
4. Không có nút chạm được thiếu nhãn (ô nhập văn bản có nhãn riêng nên bỏ qua).
5. Nhãn không tự lặp ("A A": trình đọc sẽ đọc hai lần).
6. Vùng chạm ≥ 44 (bỏ phần bị cắt ở mép màn hình, nút cuối của thanh công cụ cuộn ngang chỉ còn 1px trong khung nhìn, và dải sát thanh điều hướng dưới).
Thông báo lỗi nêu màn, ngôn ngữ và nút (kèm vị trí, kích thước). Có test cho chính bộ dò (bắt đúng từng loại vi phạm trên cây mẫu).

## Vi phạm test tìm ra và cách sửa (không đổi bố cục thấy được)
Thứ tự đọc (1, 2) và nhãn trùng/thiếu (3, 4) đều đạt sẵn. Vi phạm thật ở mục 5: **nhãn khai trong `Semantics(label: X)` trùng với `Text(X)` bên trong nên trình đọc đọc "X X"**, ở mọi hàng nút dùng mẫu `Semantics(button, label) + GestureDetector + Text`. Sửa bằng `onTap` + `excludeSemantics: true` trên `Semantics` (hành động chạm giữ nguyên, cây con không đọc lặp):
- `PillButton` (`core/widgets/app_widgets.dart`): mọi nút bo tròn của app (Sửa, Xóa, Nâng cấp...);
- mục thanh điều hướng dưới (`core/router/app_shell.dart`: Ghi chú, Lịch, Cài đặt) trên cả ba tab;
- bộ chọn chế độ lịch (Ngày/Tuần/Tháng/Danh sách) và nút Hôm nay (`calendar_chrome.dart`);
- tab Ghi chú/Sự kiện và chip lọc của Tìm kiếm (`search_page.dart`);
- chip Cài đặt nhanh (Tối, Chữ lớn, Gói, Xuất dữ liệu) ở `settings_page.dart`.
Mục 6: nút **Hôm nay** ở tiếng Nhật ("今日") chỉ rộng 36 px nên thêm `minWidth: AppTokens.touch` (44); thay đổi nhìn thấy duy nhất là nút này rộng thêm 8 px ở ja nên không chụp ảnh riêng; golden Q70 và mọi test cũ giữ nguyên, không cập nhật golden nào.

## Chưa làm / giới hạn
Mẫu `Semantics + GestureDetector + Text` còn ở nhiều màn ngoài 8 màn này (Gói, hộp thoại, sheet...), chưa bị test bắt vì chưa được duyệt; nên mở rộng danh sách màn hoặc đưa mẫu về một widget chung ở lát sau. Đo thứ tự bằng cây Semantics trong `flutter test`, không thay cho thử thật với VoiceOver trên máy.
