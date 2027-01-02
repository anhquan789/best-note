# Đính kèm tệp/ảnh thật ở bản release

> Nhánh: `feat/attach-file-picker` · Ngày: 2026-12-15 · PR: Q146 (ƯU TIÊN CAO) · R0 của `docs/REALITY-CHECK.md` · Màn: `SCR-NOTE-ATTACH`, `SCR-NOTE-IMAGES`

## Vấn đề
`filePickerProvider` trả `null` ở release nên màn đính kèm chỉ báo "Chọn tệp chưa khả dụng": bản thật không đính kèm được tệp hay ảnh.

## Thay đổi
- **Một gói: `file_picker`** (^13.6.3). Lý do chọn: một gói duy nhất lo cả hai việc cần có (tệp bất kỳ và thư viện ảnh nhiều ảnh một lần) bằng cửa sổ chọn gốc của hệ điều hành; trên Android dùng bộ chọn tài liệu hệ thống nên **không cần khai báo quyền nào trong manifest**. `image_picker` chỉ chọn được ảnh/video, không chọn được tệp bất kỳ. Không thêm khóa Android/iOS nào (repo hiện chỉ có thư mục `android`, không đụng).
- **`FilePickerPlugin`** (`data/storage/file_picker_plugin.dart`): lớp mỏng duy nhất gọi plugin, bọc sau cổng `RawFilePicker` để mọi phần còn lại test được. Lỗi quyền của nền tảng đổi thành `PickerDeniedException`; tệp không nằm trên đĩa cục bộ thì ghi luồng byte ra tệp tạm.
- **`LocalFilePickerService`** (`data/storage/local_file_picker.dart`): ghép vào `filePickerProvider` ở release. Mỗi tệp được chọn **sao chép vào kho cục bộ** `<thư mục tài liệu của app>/attachments/<id>_<tên>` (không phụ thuộc thư mục tạm của bộ chọn, không ghi đè khi trùng tên, không xóa tệp gốc), trả tên gốc, cỡ thật và đường dẫn trong kho; bản ghi đính kèm (`DriftAttachmentsRepository`) lưu `localPath` này và kiểm giới hạn 25 MB như cũ. Hủy trả null/rỗng và không tạo gì; tệp nguồn biến mất giữa chừng thì bỏ qua.
- **Từ chối quyền**: ảnh đã có hộp thoại sẵn; màn Tệp đính kèm trước đây không bắt ngoại lệ, nay hiện thông báo `attachmentPermDenied` (vi/en/ja) và không tạo bản ghi.
- **Chụp ảnh trực tiếp chưa hỗ trợ** (gói chọn tệp không có máy ảnh, và task chỉ cho một gói): `takePhoto()` ném `PickerUnsupportedException`, màn Ảnh báo `imageCameraUnsupported` ("hãy chọn ảnh từ thư viện") thay vì im lặng. Nối máy ảnh thật là việc riêng (cần `image_picker` hoặc tương đương và quyền máy ảnh).
- Debug/test vẫn dùng `FakeFilePicker`; `filePickerProvider` không còn trả `null`.

## Ảnh chụp
Màn Tệp đính kèm sau khi chọn một tệp qua `LocalFilePickerService` (tệp thật được sao chép vào kho tạm của test); widget test 402×874, chưa dùng simulator iPhone 17 Pro. Chưa thử cửa sổ chọn tệp gốc trên máy thật (chỉ plugin mới mở được).

| Màn | Sáng | Tối |
|---|---|---|
| Tệp đính kèm sau khi chọn | ![](screenshots/attach-after-pick-light.png) | ![](screenshots/attach-after-pick-dark.png) |

## Kiểm thử
`app/test/attachments/local_file_picker_test.dart` (12 ca): sao chép vào kho với cỡ thật, nhiều ảnh, trùng tên không ghi đè, hủy, tệp nguồn biến mất, từ chối quyền, chụp ảnh chưa hỗ trợ; `filePickerProvider` ở release trả `LocalFilePickerService` (không null) còn ngoài release là bản giả; trên màn Tệp đính kèm: chọn xong tạo bản ghi với đường dẫn trong kho, quá 25 MB báo lý do và không tạo, hủy và từ chối quyền không tạo bản ghi và không ném. Các test đính kèm/ảnh cũ xanh.
