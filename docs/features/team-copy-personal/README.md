# Câu "cả team" chỉ ở không gian chung đang đồng bộ (Q249)

**Lỗi:** màn trống hứa "cả team cùng xem" cả khi đang ở không gian cá nhân hoặc đồng bộ chưa chạy.

**Sửa:** một hàm chọn câu `teamCopy()` (`sync_text.dart`): câu cũ chỉ khi là không gian chung **và** đồng bộ đang chạy; còn lại dùng câu mới.
Áp cho màn trống Ghi chú, Lịch, Thư mục, Tệp đính kèm, Ảnh và ghi chú hằng ngày chưa tạo.

**Kiểm:** `app/test/core/team_copy_truth_test.dart` (có test quét: không màn nào dùng thẳng câu cũ).

## Chữ mới, chờ chủ dự án duyệt

| Khóa | vi | en | ja |
| --- | --- | --- | --- |
| `notesEmptyTextSolo` | Ghi lại ý tưởng, biên bản họp, danh sách việc. | Capture ideas, meeting minutes and to-do lists. | アイデア、議事録、やることリストを記録できます。 |
| `calEmptyTextSolo` | Tạo cuộc họp đầu tiên để thấy trên lịch. | Create your first meeting to see it on the calendar. | 最初の会議を作成すると、カレンダーに表示されます。 |
| `foldersEmptyTextSolo` | Gom ghi chú theo chủ đề hoặc khách hàng để dễ tìm. | Group notes by topic or client so they are easy to find. | トピックや顧客ごとにノートをまとめると、見つけやすくなります。 |
| `attachmentEmptyTextSolo` | Đính kèm PDF, Word, Excel, ảnh… (tối đa 25 MB mỗi tệp). | Attach PDF, Word, Excel, images… (up to 25 MB per file). | PDF、Word、Excel、画像などを添付できます（1ファイル最大25 MB）。 |
| `imageEmptyTextSolo` | Thêm ảnh từ thư viện hoặc chụp mới (tối đa 25 MB mỗi ảnh). | Add an image from the library or take a new photo (up to 25 MB per image). | ライブラリから画像を追加するか、新しく撮影できます（1枚最大25 MB）。 |
| `dailyGhostTextSolo` | Bắt đầu gõ hoặc chạm bên dưới để tạo. | Start typing or tap below to create it. | 下をタップして作成します。 |

| Màn | Sáng | Tối |
| --- | --- | --- |
| Ghi chú | ![](screenshots/ghi-chu-trong-sang.png) | ![](screenshots/ghi-chu-trong-toi.png) |
| Lịch | ![](screenshots/lich-trong-sang.png) | ![](screenshots/lich-trong-toi.png) |
