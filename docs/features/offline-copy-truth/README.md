# Báo mất mạng không hứa đồng bộ khi đồng bộ chưa chạy

> Nhánh: `fix/offline-copy-truth` · Ngày: 2026-12-25

## Mục tiêu
Đồng bộ mặc định tắt, nên câu "sẽ đồng bộ khi có mạng" là hứa sai với đa số người dùng mới.

## Cách hoạt động
- Một hàm chung `offlineCopy` (`core/widgets/sync_text.dart`): đồng bộ chạy được (`syncBlockProvider == none`) thì giữ câu cũ; chưa chạy được thì chỉ nói đã lưu trên máy này.
- Áp dụng cho thanh ngoại tuyến (Ghi chú, ghi nhanh, sự kiện, thẻ, thư mục, chuỗi họp, trình soạn, tệp đính kèm, cài đặt) và thông báo "đã lưu".
- Test quét chặn màn mới dùng thẳng các khóa này.

## Câu chữ mới (chờ chủ dự án duyệt)
| Khóa | vi | en | ja |
| --- | --- | --- | --- |
| `offlineLocalOnly` | Ngoại tuyến — thay đổi lưu trên máy này | Offline — changes are saved on this device | オフライン — 変更はこの端末に保存されます |
| `savedLocalOnly` | Đã lưu trên máy này. | Saved on this device. | この端末に保存しました。 |
| `connectivityResultNowLocal` | Làm được ngay. Thay đổi lưu trên máy này. | Works right away. The change is saved on this device. | すぐにできます。変更はこの端末に保存されます。 |
| `settingsSyncRuleNoneLocal` | Giữ lại trên máy này. | Keep on this device. | この端末に保持します。 |
| `settingsMoreOfflineLeadLocal` | Phần dẫn cũ của màn Ngoại tuyến, bỏ câu "Khi có mạng lại, mọi thay đổi tự gộp." | tương tự | tương tự |

## Ảnh chụp (đồng bộ đang tắt, ngoại tuyến)
![Thẻ (sáng)](screenshots/tags-light.png)
![Thẻ (tối)](screenshots/tags-dark.png)
![Thư mục (sáng)](screenshots/folders-light.png)
![Thư mục (tối)](screenshots/folders-dark.png)

## Kiểm thử
`app/test/sync/offline_copy_truth_test.dart`: test quét, và thẻ/thư mục/thanh kết nối theo vi/en/ja.

## Ghi chú / việc còn lại
Không đổi: câu "Thử lại khi có mạng" (lỗi tải), thông báo, báo lỗi, thu hồi quyền Google, màn thử gộp (mô phỏng).
