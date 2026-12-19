# Q61 lát 9 (kết): quét chuỗi cứng `lib/data/**` và `lib/core/**`, sửa các chỗ rò còn lại

> Nhánh: `feat/i18n-data-layer-9` · Ngày: 2026-12-10 · PR: xem PR của nhánh này

Lát cuối của Q61 (sau #251, #253, #255, #257, #259, #261, #263, #265).

## Thay đổi
- **Test quét mới** `test/l10n/data_core_no_hardcoded_strings_test.dart`: mọi tệp trong `lib/data/**` và `lib/core/**` (bỏ `fake/`, tệp sinh) không được có chuỗi có dấu/chữ Nhật cứng, trừ danh sách ngoại lệ **kèm lý do** (37 tệp: thông báo cho lập trình viên, nội dung tệp xuất, chuỗi LƯU vào dữ liệu, bảng nhận diện của bộ phân tích câu và bảng nhãn lịch theo `Locale`). Mỗi ngoại lệ có test khẳng định tệp vẫn còn chuỗi cứng, nên không để ngoại lệ thừa.
- **Sửa 5 chỗ rò thật** thấy khi rà:
  - lỗi địa điểm quá dài (`validateEventLocation`) hiện tiếng Việt ở sheet Địa điểm; giờ qua `errMsg` + ARB (ảnh ja sáng/tối);
  - nhãn trình đọc màn hình "Đang xem: …" của thanh người đang xem: `presenceLabelText` (ARB, số nhiều ở en);
  - trang "không tìm thấy" của router: `routeNotFound`;
  - tiêu đề dự phòng "Thay đổi" của thay đổi bị từ chối: giao diện lấy `syncRejFallbackTitle`;
  - thông báo "không lưu được liên kết ghi chú": mã `ErrCode.noteLinkSaveFailed`.

## Ngoại lệ có chủ đích và việc kế tiếp
- `calendar_labels` → Q64 (`intl DateFormat`); `quick_parse`, `text_to_event`, `meeting_agenda`, `meeting_capture`, `meeting_notes` → Q62 (đa ngôn ngữ hóa bộ phân tích câu và tiêu đề khối).
- Chuỗi LƯU vào dữ liệu (hậu tố "(bản sao)", mô tả mẫu, tên thư mục thông minh dự phòng, tên tệp dự phòng) chốt theo ngôn ngữ lúc tạo; hiện vẫn tiếng Việt, ghi rõ ở danh sách ngoại lệ. `NoteUser.name` dự phòng "Thành viên cũ" cần giá trị có kiểu (việc nhỏ về sau).

## Kiểm thử
`test/l10n/lat9_l10n_test.dart`, `test/l10n/location_sheet_l10n_test.dart` (ja/en/vi), test quét ở trên; `presence_test` và `rejected_resolver_test` đổi cách khẳng định (nhãn lấy từ ARB, tiêu đề dự phòng do giao diện quyết định).

## Ảnh chụp
Tiếng Nhật, iPhone 17 Pro, sheet Địa điểm khi nhập quá 200 ký tự:
![Lỗi địa điểm (ja, sáng)](screenshots/location-error-ja-light.png)
![Lỗi địa điểm (ja, tối)](screenshots/location-error-ja-dark.png)
