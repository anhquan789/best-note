# Gộp thao tác outbox `update` liên tiếp

> Nhánh: `feat/outbox-coalesce` · Ngày: 2026-12-16 · PR: (xem PR) · Q155 = lát 7 của `docs/SYNC-DESIGN.md` §3.3 và §6

## Mục tiêu
Một phiên gõ dài không sinh hàng nghìn lần ghi lên máy chủ (hạn mức Spark 20.000 ghi/ngày): các lần sửa liên tiếp, chưa gửi, của cùng một bản ghi gộp thành **một** thao tác trong hàng đợi. **Không có giao diện mới** (ảnh là kết quả thật của bộ test, không phải ảnh màn hình).

## Cách hoạt động
- `OutboxRecorder.record` gọi `OutboxDao.coalesceUpdate` trước khi xếp hàng. Gộp khi thao tác MỚI là `update` và thao tác CUỐI CÙNG của cả hàng đợi: cùng `entity` + `entityId`, đang `pending`, là `update` hoặc `create`, không nằm trong lượt đang gửi, và cả hai payload là JSON đối tượng.
- Thao tác gộp giữ `opId`, `baseRevision`, `baseDoc`, `seq` của thao tác cũ; payload gộp theo trường (trường mới ghi đè, kể cả `null`). `create` + `update` vẫn là `create`.
- Không gộp: qua thao tác khác xen giữa (đổi thứ tự), `delete`, `create` mới, thao tác `conflict`/`rejected`, thao tác đang gửi.
- **Revision:** mỗi lần lưu tăng revision cục bộ (giữ nguyên so sánh-và-đặt cục bộ của trình soạn/lịch/việc). Để revision máy chủ vẫn bằng cục bộ sau khi gửi, thao tác gộp mang `OutboxOp.bumps` (số lần sửa đã gánh) và cổng đặt revision = `baseRevision + bumps`; `FakeRemoteGateway` đã theo. `bumps` được nhớ trong payload đã lưu bằng khóa riêng `_bumps` (không đổi lược đồ DB) và `OutboxDao` tách nó ra khi đọc, nên mọi nơi khác thấy payload sạch.
- `SyncEngine` đánh dấu cả lượt đang gửi (`beginPush`/`endPush`) để lần ghi mới trong lúc đang bay không sửa thao tác đang gửi (nếu không, thao tác bị xóa khi gửi xong và mất lần sửa mới).

## Ảnh chụp
![Kết quả test gộp outbox (sáng)](screenshots/coalesce-tests-light.png)
![Kết quả test gộp outbox (tối)](screenshots/coalesce-tests-dark.png)

## Kiểm thử
- `app/test/data/sync/outbox_coalesce_test.dart` (16 ca): gõ 50 lần còn 1 op; giữ base/baseDoc đầu; payload theo trường và `null`; create+update; không gộp qua thực thể khác, khác loại, với delete, xung đột/bị từ chối, đang gửi, payload không phải đối tượng; `bumps` và revision máy chủ khớp cục bộ; hai ca với `SyncEngine`.
- Các test cũ đếm số thao tác trong outbox đã sửa kỳ vọng (commit `test(fix)` riêng, có lý do): create+update nay là một create; kiểm tra revision cục bộ == máy chủ ở e2e vẫn giữ nguyên và vẫn đạt.

## Ghi chú / việc còn lại
- `RemoteGateway` (giao diện) không đổi; `OutboxOp` thêm trường `bumps` (mặc định 1) và hợp đồng "revision mới = base + bumps" ghi ở `remote_gateway.dart`. **Lát đẩy ghi chú (Q158) phải tôn trọng `bumps`** (Rules CAS cho phép nhảy revision > +1) và coi payload của `create` đã gộp như payload cập nhật theo trường (có thể chứa `tagIds`, `deletedAt`...).
- **Chưa kiểm:** gửi thật lên Firestore (chưa có cổng cho ghi chú). Chạy thủ công trên máy/simulator chưa làm: logic nằm ở tầng dữ liệu, kiểm bằng test.
