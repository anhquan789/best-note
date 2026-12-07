# Gộp ba bên khi đồng bộ (Q55, WP-07 lát 4)

> Nhánh: `feat/sync-three-way` · Ngày: 2026-12-08 · PR: xem PR của nhánh này

Nối phần còn dở của Q51: `mergeThreeWay` (gộp theo khối có bản gốc chung, SCR-EDIT-OFFLINE) trước đây chỉ chạy ở màn thử; nay là đường gộp thật khi đồng bộ.

Màn hình liên quan: SCR-SYNC-CONFLICT (xung đột sẵn có, không đổi giao diện), SCR-EDIT-OFFLINE (màn thử gộp, dùng làm ảnh minh họa).

## Mục tiêu
Lưu bản gốc chung (base) trong outbox khi sửa ghi chú; `conflict_resolver` dùng `mergeThreeWay` thay cho `mergeDocuments` hai bên; hai khối khác nhau tự gộp không hỏi; cùng khối thì vẫn hiện màn xung đột sẵn có; xóa mã `data/editing` chưa có chỗ dùng.

## Cách hoạt động
- **Lược đồ v11:** bảng `outbox` thêm cột `base_doc` (rỗng được). Bước `from10To11` thêm cột; thao tác cũ giữ nguyên với `base_doc` rỗng.
- **Lưu bản gốc:** `DriftNoteDocumentsRepository.save` ghi vào thao tác `update` bản ngay TRƯỚC lần sửa chưa đồng bộ đầu tiên. Sửa tiếp khi còn thao tác chờ thì giữ bản gốc của thao tác sớm nhất (`OutboxDao.pendingBaseDoc`); đồng bộ xong thì lần sửa kế tiếp lấy bản vừa đồng bộ làm gốc.
- **Gộp ba bên:** `ConflictResolver.load` dùng `mergeThreeWay(base, mine, theirs)` khi thao tác có bản gốc; không có (thao tác cũ) thì rơi về `mergeDocuments` hai bên như trước. Sau khi người dùng gộp, thao tác `update` mới mang bản gốc là bản máy chủ nguyên văn.
- **Tự gộp:** `SyncEngine` nhận hàm `autoMerge` (nối ở `syncCoordinatorProvider` tới `ConflictResolver.tryAutoMerge`). Khi một thao tác ghi chú vừa xung đột mà có bản gốc và KHÔNG còn chỗ trùng nào (kể cả tiêu đề), bản gộp được xếp lại và gửi ở vòng kế; `SyncReport.autoMerged` đếm số lần. Còn chỗ trùng hoặc thiếu bản gốc thì thành xung đột chờ người dùng như cũ.
- **Một bên xóa, một bên sửa:** giữ khối đã sửa (không mất chữ); bên kia không đụng tới thì khối bị xóa thật.
- **Hai provider đổi sang khai báo kiểu tường minh** (`outboxRecorderProvider`, `syncCoordinatorProvider`, `conflictResolverProvider`) vì nay chúng tham chiếu vòng nhau qua closure.

## `data/editing`: nối hay xóa
Trình soạn thật không có hoàn tác riêng và không tự định dạng `[]`; lưu tự động đã tự hoãn lúc đang soạn qua `EditorNotifier.setText(composing:)`. Nên `UndoHistory`, `allowAutoFormat`, `allowAutosave` chưa có chỗ dùng ở đâu ngoài test và đã bị **xóa** cùng test của chúng. Còn lại `Composing`, `TextEdit`, `RemoteApply`, `applyRemoteEdit` (dùng ở màn thử gõ). Một test mới (`editing_public_api_test.dart`) giữ quy tắc này: mọi khai báo công khai trong `data/editing` phải có chỗ gọi ngoài tệp.

## Ảnh chụp
Ảnh minh họa là màn thử gộp ở `ja`, sáng/tối, kịch bản "sửa hai khối khác nhau" (logic gộp ba bên giống đường đồng bộ thật). Đường đồng bộ thật không có giao diện mới; hành vi được kiểm bằng test ở dưới.
![Thử gộp (ja, sáng)](screenshots/merge-lab-ja-light.png)
![Thử gộp (ja, tối)](screenshots/merge-lab-ja-dark.png)

## Kiểm thử
- `test/data/sync/three_way_wiring_test.dart`: bản gốc được lưu (lần sửa đầu, sửa tiếp, sau khi đồng bộ); hai khối khác nhau tự gộp và máy chủ có cả hai thay đổi; cùng khối thì xung đột; một bên xóa một bên sửa giữ khối; bên kia không đụng thì xóa thật; thao tác không có bản gốc rơi về gộp hai bên; engine không truyền `autoMerge` giữ hành vi cũ.
- `test/data/db/migration_v11_test.dart`: nâng cấp v10 → v11 giữ thao tác outbox cũ (base rỗng) và dùng được ngay; file schema v11 khớp DB (`migration_test`).
- `test/data/editing_public_api_test.dart`: hàm công khai của `data/editing` đều có chỗ dùng.
- Cập nhật: các test cũ giả lập DB cũ thêm bước bỏ cột `base_doc`; `conflict_resolver_test` đặt bản gốc của khối `a` khác bản của tôi (nếu không, gộp ba bên đúng đắn coi đó là chỉ Linh sửa); các lớp `OutboxRecorder` giả trong test nhận thêm tham số `baseDoc`.

## Việc còn lại
Thao tác `update` của việc và sự kiện chưa có bản gốc (gộp ba bên chỉ cho ghi chú, như phạm vi Q55). Bản gốc lưu cả nội dung ghi chú nên outbox lớn hơn khi sửa ghi chú rất dài; chưa đo mức tăng.
