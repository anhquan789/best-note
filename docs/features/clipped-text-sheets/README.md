# Quét chữ bị cắt ở bảng trượt, hộp thoại và trạng thái lỗi/trống/ngoại tuyến (Q350)

> Nhánh: `test/clipped-text-sheets` · Ngày: 2026-12-28 · Bổ sung cho #749 (chỉ duyệt route).

## Test
- `app/test/a11y/large_text_sheets_test.dart` và `large_text_account_sheets_test.dart`: mở từng bảng trượt/hộp thoại ở chữ 200%, rộng **300 và 402 px**, **vi/en/ja** (trước: 320 px, vi/ja). Nay đo bằng `cutTexts` (chữ bị cắt) cả ở file bảng chung, ngoài việc đo tràn; lỗi tràn kèm vị trí trong mã.
- `large_text_pages_test.dart`: các trạng thái lỗi, trống của màn chính ở cùng ba bề rộng/ba ngôn ngữ, **thêm trạng thái ngoại tuyến** (ghi chú, lịch tháng/tuần/ngày, soạn thảo, cài đặt, thành viên, thùng rác).
- `test/support/cut_texts.dart` bỏ qua: chữ người dùng đặt, gợi ý/nhãn ô nhập một dòng, chữ 1–2 ký tự (số trong bánh xe giờ, chữ cái đại diện, hình ●▲).

## Đã sửa
- Bảng kiểu chữ: lưới tỉ lệ cố định → hai cột cao theo ô cao nhất.
- Thao tác ghi chú: dòng phụ không giới hạn 2 dòng.
- Nhắc sự kiện và Lặp lại: hàng bước tăng giảm tự xuống dòng khi hẹp.
- Ghi nhanh cuộc họp: nhãn trong viên thuốc co lại được.
- Bảng/hộp thoại xác nhận (ngắt Google, chi tiết sự kiện Google, gỡ thành viên, bỏ thay đổi bị từ chối): cuộn được; hộp thoại xóa không gian dùng `scrollable`.
- Lịch (tháng/tuần/ngày) ngoại tuyến: dải ngoại tuyến giới hạn 20% chiều cao và cuộn; ở chữ lớn hàng thứ/cả ngày của lưới giờ cuộn riêng. Ở 100% giao diện không đổi.

## Ghi chú
- Ảnh chuẩn 100% giữ nguyên (không đổi bố cục ở cỡ chữ thường).
- Review: phép đo chỉ bỏ qua một ký tự, hoặc hai ký tự không phải chữ Nhật; nhãn hai chữ như 保存 vẫn được kiểm. Giới hạn dải ngoại tuyến nằm trong `CalendarOfflineBanner`, áp dụng cho cả năm màn lịch.
