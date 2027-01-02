# Dung lượng trên máy

> Nhánh: `feat/storage-usage` · Ngày: 2026-12-04 · PR: sẽ ghi sau khi mở

## Mục tiêu
Người dùng xem app đang chiếm bao nhiêu dung lượng trên máy và có bao nhiêu ghi chú, sự kiện, việc, thay đổi chưa đồng bộ.

## Cách hoạt động
- Cài đặt › Dữ liệu và ngoại tuyến › **Dung lượng trên máy** (`/settings/storage`).
- Thẻ tổng: kích thước cơ sở dữ liệu trên máy (số trang × cỡ trang, qua `PRAGMA page_count/page_size`), định dạng B/KB/MB/GB một chữ số thập phân, dấu phẩy kiểu Việt (`formatBytes`).
- Danh sách theo loại: ghi chú, ghi chú trong thùng rác (xóa mềm), sự kiện, việc, thay đổi chưa đồng bộ (chỉ thao tác đang chờ gửi; xung đột/bị từ chối không tính).
- Trạng thái đang tải (vòng quay) và lỗi (thông báo + "Thử lại"). Provider không tự thử lại khi lỗi; số thay đổi chờ gửi đọc lại khi trạng thái đồng bộ đổi.
- Quyết định: bản này chưa có ảnh, tệp đính kèm, bộ nhớ đệm, nên **không** có nút "Xóa bộ nhớ đệm" hay "Tự dọn" như prototype `set-storage.html`; màn nói rõ điều đó. Mô tả mục trong Cài đặt đổi từ "Bộ nhớ đệm theo không gian" thành "Dữ liệu đã lưu trên máy" cho đúng thực tế.
- Dữ liệu: chỉ đọc, không ghi, không qua outbox.

## Ảnh chụp
Chụp trên simulator ở bản debug nên cơ sở dữ liệu là bản trong bộ nhớ (trống, mọi số đếm 0; 140 KB là lược đồ). Bản release dùng file SQLite thật nên số liệu phản ánh dữ liệu người dùng.

![Dung lượng trên máy (sáng)](screenshots/light.png)
![Dung lượng trên máy (tối)](screenshots/dark.png)

## Kiểm thử
- `app/test/core/byte_format_test.dart`: các mốc B/KB/MB/GB, làm tròn, số âm.
- `app/test/data/local_storage_usage_test.dart`: DB trống; đếm từng loại và xóa mềm; chỉ đếm thao tác chờ gửi; kích thước không giảm; provider thật với DB trong bộ nhớ.
- `app/test/settings/storage_page_test.dart`: mục catalog có route; tổng và số đếm; ghi chú "chưa có bộ nhớ đệm" và không có nút xóa; tải/lỗi/thử lại; chữ 200%.
- Commit `test(fix)`: ca tải/lỗi dùng ProviderScope riêng mỗi lần mở và tạo Future trong nhà máy (lỗi hạ tầng test).

## Ghi chú / việc còn lại
- TODO: theo không gian làm việc, xóa bộ nhớ đệm, tự dọn, giữ lại để dùng ngoại tuyến — chờ có ảnh/tệp/bộ nhớ đệm thật.
- Chuỗi tiếng Việt cứng (chờ i18n).
