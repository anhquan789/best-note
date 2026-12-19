# Q60: gộp ba bên không mất chữ (kiểm an toàn cho tự gộp)

> Nhánh: `test/sync-merge-no-loss` · Ngày: 2026-12-11 · PR: xem PR của nhánh này

Nối #213. Vì `ConflictResolver.tryAutoMerge` gộp và gửi lên **không hỏi người dùng**, cần chứng minh không mất chữ. Chỉ thêm test; không có thay đổi mã ứng dụng và không có giao diện nên không có ảnh.

## Test: `app/test/data/sync/merge_no_loss_test.dart`
Ngẫu nhiên **có hạt giống cố định** (`Random(seed*7919+13)`), tổng **1.000 ca**:
- **800 ca thuần** (`mergeThreeWay` + `applyMerge`, hạt giống 0..799) và **200 ca qua bộ đồng bộ thật** (`SyncEngine` + `ConflictResolver.tryAutoMerge` + DB Drift trong bộ nhớ + `FakeRemoteGateway`, hạt giống 10000..10199).
- Mỗi ca: bản gốc 1–6 khối (đoạn, việc, tiêu đề); bản máy và bản máy chủ sinh từ 1–5 phép **sửa chữ/đổi trạng thái xong, xóa, thêm khối mới ở vị trí ngẫu nhiên, đổi thứ tự**; mỗi bên đổi tiêu đề với xác suất 1/5.
- Kỳ vọng được tính **độc lập** với mã gộp (theo từng id khối so với bản gốc), rồi so với kết quả:
  1. mọi khối chỉ một bên sửa hoặc thêm đều còn trong kết quả;
  2. khối một bên xóa một bên sửa luôn được giữ; hai bên sửa khác nhau thì giữ cả hai (lựa chọn mặc định); khối một bên xóa còn bên kia không đụng thì bị xóa thật;
  3. `conflictCount` khớp kỳ vọng; qua bộ đồng bộ: **chỉ tự gộp khi `conflictCount == 0`**, ngược lại còn đúng một xung đột và bản của tôi không bị đổi; bản tự gộp không mất chữ nào;
  4. gộp hai lần cho cùng kết quả (tất định; và gộp tiếp bản đã gộp với bản máy chủ không đổi gì khi không còn chỗ trùng);
  - thêm: không có khối lạ, id khối duy nhất, tiêu đề đúng (bên nào đổi thì lấy; xung đột thì ghép cả hai).
- Ca thất bại in `seed=N`, bản gốc/máy/máy chủ và tiêu đề; dựng lại bằng `_Case(N)`.
- Bộ sinh phải tạo đủ hai loại ca (có kiểm: ≥ 20 ca tự gộp và ≥ 20 ca xung đột; thực tế 158 và 42 trong 200 ca qua bộ đồng bộ).

## Kết quả
**Không phát hiện lỗi**: cả 1.000 ca đều đạt cả bốn tính chất, nên không sửa mã ứng dụng.

## Kiểm chứng bài test bắt được lỗi (đột biến tạm thời, đã hoàn tác)
- Sửa `mergeThreeWay` để khối một bên xóa **kể cả khi bên kia đã sửa** (`if (fromOneSide && orig != null) continue;`): test đỏ với `MẤT CHỮ "b1@m1"`, `MẤT CHỮ "b0@t1"`… kèm hạt giống.
- Bỏ điều kiện `conflictCount != 0` ở `tryAutoMerge`: test đỏ với "không được tự gộp (còn N chỗ trùng): autoMerged=1" và "bản của tôi bị đổi khi chưa gộp".

## Phạm vi và giới hạn
Bộ sinh dùng khối đoạn/việc/tiêu đề (chữ, trạng thái xong); chưa sinh khối bảng và màu tô sáng, và `done` của hai bên cùng sửa chữ giống nhau được hợp nhất theo OR bởi `applyMerge` (hành vi đã có, không kiểm ở đây). Thời gian chạy khoảng 1–2 giây.
