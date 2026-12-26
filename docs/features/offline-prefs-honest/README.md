# Màn "Dùng khi không có mạng" chỉ nói điều app làm thật (Q255)

**Lỗi:** màn cho chọn không gian giữ sẵn và số tháng lịch, nhưng không nơi nào dùng lựa chọn đó.

**Đồng bộ thật sự giữ gì:** khi đồng bộ chạy, app kéo về toàn bộ thư mục, thẻ, mẫu, ghi chú, sự kiện, việc và ghi chú sự kiện của mọi không gian đang tham gia (`workspace_hub.dart`, `pull_engine.dart`), không lọc theo không gian hay tháng. Đồng bộ chưa chạy thì dữ liệu chỉ nằm trên máy.

**Sửa:**
- Bỏ công tắc không gian, lựa chọn số tháng, nút đặt lại; hai dòng tương ứng ở "Phạm vi cài đặt" cũng ẩn.
- Lựa chọn đã lưu vẫn đọc được, không gây lỗi. Không thêm cơ chế tải mới.
- Đổi tên và mô tả mục trong Cài đặt (không còn hứa "tải sẵn", "chọn").

**Kiểm:** `app/test/settings/offline_prefs_honest_test.dart`.

## Chữ đổi, chờ chủ dự án duyệt

| Khóa | vi | en | ja |
| --- | --- | --- | --- |
| `settingsMoreOfflineLead` | Khi đồng bộ, app tải về máy toàn bộ ghi chú, sự kiện và việc của mọi không gian bạn tham gia. Phần đã tải đọc và sửa được khi không có mạng; có mạng lại thì thay đổi tự gửi đi. | While syncing, the app downloads all notes, events and tasks from every workspace you belong to. What has been downloaded can be read and edited offline; your changes are sent when you are back online. | 同期中、参加しているすべてのワークスペースのノート、予定、タスクがこの端末にダウンロードされます。ダウンロード済みの内容はオフラインでも閲覧・編集でき、再接続すると変更が送信されます。 |
| `settingsMoreOfflineLeadLocal` | Ghi chú, sự kiện và việc của bạn nằm trên máy này nên đọc và sửa được khi không có mạng. | Your notes, events and tasks are stored on this device, so you can read and edit them offline. | ノート、予定、タスクはこの端末に保存されているため、オフラインでも閲覧・編集できます。 |
| `settingsCatItemOfflineTitle` | Dùng khi không có mạng | Offline use | オフライン利用 |
| `settingsCatItemOfflineDesc` | Dữ liệu nào có sẵn trên máy | What is available on this device | この端末で使えるデータ |
| `settingsCatGroupDataDesc` | Dung lượng, dùng ngoại tuyến, chỉ Wi-Fi, trạng thái đồng bộ | Storage, offline use, Wi-Fi only, sync status | ストレージ、オフライン利用、Wi-Fiのみ、同期状況 |

| Sáng | Tối |
| --- | --- |
| ![](screenshots/khong-co-mang-sang.png) | ![](screenshots/khong-co-mang-toi.png) |
