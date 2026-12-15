# Xuất ghi chú ra tệp thật ở bản release

> Nhánh: `feat/export-file-sink` · Ngày: 2026-12-15 · PR: Q150 (ƯU TIÊN CAO) · R0 của `docs/REALITY-CHECK.md`

## Vấn đề
Ở release `noteFileSinkProvider` trả `null` nên màn Xuất (một ghi chú và cả không gian) báo "chưa khả dụng": không xuất được tệp nào.

## Thay đổi
- `FileShareGateway` (cổng tới bảng chia sẻ/lưu của hệ điều hành) + bản thật `SharePlusGateway` (`coverage:ignore-file`) + `FakeFileShareGateway` cho test.
- `LocalNoteFileSink`: mỗi lần chia sẻ ghi tệp vào một thư mục tạm riêng (hai lần cùng tên không đè nhau) theo kiểu `.part` rồi đổi tên (không bao giờ chia sẻ tệp dở), mở bảng chia sẻ, rồi xóa thư mục tạm dù thành công, hủy hay lỗi (không để nội dung ghi chú nằm lại).
- `safeExportFileName`: bỏ phần đường dẫn (`/`, `\`, `..`), ký tự cấm/điều khiển → `-`, không bắt đầu bằng `.`, tối đa 100 ký tự giữ đuôi, rỗng → `export`.
- Lỗi ghi/chia sẻ → `ExportFileException` với `ErrCode.exportWriteFailed` (ARB vi/en/ja `errExportWriteFailed`); cả hai màn xuất hiện thông báo đã dịch.
- Release dùng bản thật, debug/test giữ `FakeNoteFileSink`.

## Vì sao `share_plus`
Gói chia sẻ tệp chính thức của Flutter Community, một gói cho cả Android (FileProvider tự khai báo) và iOS (`UIActivityViewController`, có "Lưu vào Tệp"), không cần quyền lưu trữ. Đã cân `file_saver`/`flutter_file_dialog`: chỉ lưu, không chia sẻ sang ứng dụng khác.

## Giới hạn (nói thật)
- Chưa chạy trên Android/iPhone thật: phần plugin chỉ kiểm tĩnh; logic còn lại kiểm bằng cổng giả.
- iPad cần `sharePositionOrigin` cho bảng chia sẻ dạng popover; chưa truyền (iPhone không cần).
- `unavailable` của share_plus (nền tảng không báo người dùng chọn gì) được coi là đã chia sẻ.

## Ảnh chụp
Widget test 402×874 (font Roboto, chưa dùng simulator).

| Ảnh | Sáng | Tối |
|---|---|---|
| Xuất xong, chia sẻ thành công | ![](screenshots/export-shared-light.png) | |
| Lỗi ghi khi chia sẻ (thông báo đã dịch) | ![](screenshots/export-write-error-light.png) | ![](screenshots/export-write-error-dark.png) |

## Kiểm thử
`app/test/export/local_note_file_sink_test.dart`: tên an toàn (`/`, `..`, ký tự cấm, quá dài), ghi đúng tệp + gọi chia sẻ một lần, dọn thư mục tạm khi xong/hủy/lỗi, không đè nhau, lỗi ghi không để tệp dở và không gọi chia sẻ, release trả dịch vụ thật, debug trả bản giả. `export_write_error_ui_test.dart`: màn Xuất hiện lỗi đã dịch.
