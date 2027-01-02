# Kéo về cho thẻ, mẫu, sự kiện, việc và liên kết sự kiện–ghi chú

> Nhánh: `feat/sync-pull-all-entities` · Ngày: 2026-12-19 · PR: (xem PR) · Q164 (hoàn thiện lát 5 của `docs/SYNC-DESIGN.md`: trước đây kéo về chỉ có thư mục và ghi chú)

## Mục tiêu
Máy thứ hai thấy **đủ** dữ liệu của tài khoản: thêm thẻ, mẫu, sự kiện, việc và liên kết sự kiện–ghi chú vào `PullEngine`, cùng cơ chế với ghi chú (con trỏ `sync_cursors` riêng cho từng loại, tombstone, `sync_deferred`, một giao dịch Drift mỗi trang).

## Thứ tự kéo (theo khóa ngoại)
`folders` → `tags` → `templates` → `notes` → `events` → `tasks` → `eventNotes`.
- Thẻ kéo **trước** ghi chú, nên ghi chú giữ được thẻ của nó.
- **Liên kết** cuối cùng vì cần cả sự kiện lẫn ghi chú đã có ở máy này; chưa có thì **hoãn** (ghi vào `sync_deferred`, lượt kéo sau thử lại, không mất).

## Quy tắc cho từng loại
- **Thẻ, mẫu** (không có revision): người ghi sau thắng; tombstone (`purged`) xóa bản cục bộ (xóa thẻ gỡ luôn khỏi ghi chú nhờ khóa ngoại). Mẫu giữ thứ tự theo `index`.
- **Sự kiện, việc** (có revision): bỏ qua khi cùng revision (tiếng vọng của chính mình); tombstone xóa (xóa sự kiện cũng xóa liên kết ghi chú của nó); tài liệu thiếu `revision`/`title` bị bỏ qua có đếm.
- **Mọi loại**: bản cục bộ còn thao tác chờ trong outbox **không bị ghi đè**: được nhớ để thử lại, và để so sánh-và-đặt / gộp theo trường (Q161) quyết định khi đẩy.
- Không đổi Rules (đã cho đọc), không đổi giao diện, không đổi schema.

## Lỗi thật tìm ra khi làm
Ngày thuần `yyyy-MM-dd` ở payload sự kiện cả ngày và việc chỉ-có-ngày được đọc ra là **nửa đêm theo giờ máy** rồi đổi sang UTC, nên ở múi giờ dương (như Việt Nam) lệch **một ngày về trước**. Lỗi này có từ Q161 ở đường gộp theo trường và sẽ lộ ra ngay khi kéo về. Đã sửa ở `payloads.dart` (`_dt`: chuỗi dài 10 ký tự là ngày UTC); test hai máy kiểm ngày đúng.

## Ảnh
Không có màn hình nào đổi. Ảnh dưới là **minh họa kết quả test hai máy** (dựng bằng widget từ số liệu thật của một lượt kéo, không phải màn hình ứng dụng) để đáp ứng cổng tài liệu:

![Máy B sau khi kéo về (sáng)](screenshots/pull-two-devices-light.png)
![Máy B sau khi kéo về (tối)](screenshots/pull-two-devices-dark.png)

## Kiểm thử
- `test/data/sync/pull_entities_test.dart` (bộ nhớ): hai máy cho từng loại (tạo, sửa, xóa; sự kiện có giờ và cả ngày; việc chỉ ngày và có giờ; mẫu có khối nội dung); thao tác chờ không bị ghi đè rồi áp dụng; liên kết hoãn rồi áp dụng; **thứ tự** bộ sưu tập và con trỏ riêng; mất mạng giữa chừng rồi kéo tiếp đúng chỗ; tài liệu hỏng bị bỏ qua; kéo lần hai không có gì.
- `test/data/sync/emulator_pull_entities_test.dart` (job `emulator`): cùng hành trình trên Firestore Emulator với trang nhỏ.
- `pull_engine_test.dart`, `pull_deferred_test.dart` và các test đồng bộ cũ vẫn xanh.

## Ghi chú / việc còn lại
- **Chưa kiểm Firebase thật** (Rules do chủ dự án deploy; `PluginDocStore` chỉ kiểm bằng biên dịch).
- Liên kết trỏ tới ghi chú/sự kiện **không bao giờ** xuất hiện ở máy này (ví dụ ghi chú đã xóa hẳn nhưng liên kết còn) sẽ ở trạng thái hoãn và được đọc lại mỗi lượt kéo (một lần đọc/liên kết); cần dọn bằng tombstone ở phía ghi, chưa làm.
- Thứ tự thẻ ở máy mới theo thời điểm cập nhật chứ không theo thứ tự tạo ban đầu (thẻ chưa có trường thứ tự trên máy chủ).
