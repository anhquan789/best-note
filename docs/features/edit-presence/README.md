# Ai đang xem ghi chú (hiện diện)

> Nhánh: `feat/edit-presence` · Ngày: 2026-12-07 · PR: xem PR của nhánh này

Mã màn hình: `SCR-EDIT-PRESENCE`. Hàng đợi Q52, lát 3 của WP-07 (ưu tiên Must).

## Mục tiêu
Cho người đang soạn thấy ai cũng đang mở ghi chú (và ai đang gõ) mà không làm lộ tên ở nơi người xem chưa có quyền.

## Cách hoạt động
- **Cổng hiện diện** `PresenceGateway` (`app/lib/data/repositories/presence_gateway.dart`): luồng các mục `PresenceEntry(memberId, đang xem/đang gõ)` theo ghi chú. Bản giả `FakePresenceGateway` (điều khiển bằng `set`) cho debug/test; **bản release trả null** (`presenceGatewayProvider`) nên giao diện báo "chưa khả dụng", KHÔNG giả âm thầm. Bản thật chờ Firestore/RTDB presence (TODO M3/M4).
- **Logic thuần** (`app/lib/data/presence/presence.dart`): `resolveViewers` (mình luôn đứng đầu, rồi người đang gõ, rồi người đang xem; trùng chỉ lấy một lần, ưu tiên đang gõ; người không còn trong không gian bị bỏ), `summarize` (**tối đa 3 hình đại diện + "+N"**), `presenceVisible` (ngoại tuyến hoặc ghi chú đang khóa → không hiện ai), `presenceLabel` (nhãn Semantics gọn nêu tối đa 3 tên + số còn lại).
- **Màn "Đang xem · N"** (`/notes/presence/:id`): thanh tóm tắt (≤ 3 ảnh + "+N") và danh sách đủ tên kèm vai trò và trạng thái (gõ/xem), mọi hàng có nhãn Semantics. Người rời đi thì biến khỏi danh sách. Ngoại tuyến: ghi chú vàng "không hiện người đang xem và cũng không báo lỗi", vẫn đọc/sửa bình thường. **Ghi chú khóa ẩn xem trước (chưa mở khóa): không lộ tên ai, kể cả số người ở tiêu đề.**
- **Thanh hiện diện** ở đầu ghi chú (`PresenceBar` trong trình soạn thảo): ≤ 3 ảnh + "+N", chạm mở màn trên; ẩn khi ngoại tuyến, chưa có cổng hoặc chỉ có mình bạn. Chỉ nằm trong ghi chú đã mở khóa nên không lộ tên ở nơi chưa có quyền.

## Ảnh chụp
`default` (3 người) và `many` (6 người: 3 ảnh + "+3"), cùng trạng thái ghi chú khóa:
![Mặc định (sáng)](screenshots/default-light.png)
![Mặc định (tối)](screenshots/default-dark.png)
![Nhiều người (sáng)](screenshots/many-light.png)
![Nhiều người (tối)](screenshots/many-dark.png)
![Ghi chú khóa (sáng)](screenshots/locked-light.png)
![Ghi chú khóa (tối)](screenshots/locked-dark.png)

## Kiểm thử
- `app/test/edit_presence/presence_test.dart` (viết trước, đỏ rồi xanh): thứ tự, trùng lặp, người đã rời không gian, tối đa 3 + "+N", quyền hiển thị, nhãn đọc, bản giả phát đúng thay đổi.
- `presence_page_test.dart`: mặc định, nhiều người, nhãn Semantics, ngoại tuyến, release chưa khả dụng, rời đi biến mất, **ghi chú khóa không lộ tên**, chữ 200% tối không tràn, provider release/debug.
- `presence_bar_test.dart`: chỉ có mình thì ẩn, tên trong nhãn, +N, ngoại tuyến/release ẩn.

## Ghi chú / việc còn lại
- Chưa có bản thật của cổng (Firestore/RTDB, hạn dùng ngắn); hiện chỉ debug/test có dữ liệu. Chưa có "Tới con trỏ" (cần cộng tác thời gian thực) và con trỏ màu của người khác trong văn bản.
- Danh sách thành viên lấy từ kho thành viên mẫu; tên hiển thị thật theo `members/{uid}` khi nối Firebase.
