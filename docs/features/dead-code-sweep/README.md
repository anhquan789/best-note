# Q69: quét mã chết trong app/lib

> Nhánh: `chore/dead-code-sweep` · Ngày: 2026-12-11 · Gói: WP-19 (nối phát hiện `attachmentMessage` ở #265)

## Công cụ
`python3 tool/dead_code_scan.py` (không cần Flutter; `--check` thoát 1 nếu còn mã chết hoặc ngoại lệ cũ; chạy trong `bash tool/tests/run_all.sh`). Xét lớp, enum, mixin, typedef, hàm, hằng cấp cao, hàm/hằng `static` và khóa ARB; bỏ qua tên `_`, `main`, mã sinh, khai báo có `@visibleForTesting`/`@override`, và extension có tên (dùng ngầm qua lời gọi phương thức nên không đếm được bằng tên). Chú thích `//` không tính là tham chiếu. Phân loại: `unused` (không tham chiếu ở đâu), `test_only`, `unused_arb`, `test_only_arb`, `file_internal` (chỉ thông tin: 315 biểu tượng chỉ dùng trong chính tệp, có thể đổi sang private), `allowed`.
Ngoại lệ ở `tool/dead_code_allow.txt`: `tên  # lý do`; thiếu lý do hoặc tên không còn tồn tại là lỗi.
Test: `tool/tests/dead_code_scan_test.py` (12 ca trên cây mẫu).

## Kết quả lần quét đầu
- `unused` thật: 1 lớp `NoteList` (`notes/widgets/note_row.dart`, thay bằng `NoteListSliver` từ trước) → **xóa**.
- `unused_arb`: 29 khóa ARB không còn nơi dùng (`calShareSoon`, `calNoteSoon`, `calOngoing`, `calDeletedNoUndo`, `dayOfflineBanner`, `meetingQuickLabel`, `taskDoneDocTitle`, `shareChangeRoles`, `linkShareCancel`, `linkShareCreating`, `linkShareUnsupported`, `settingsReachSaved`, `settingsReachResetDone`, `settingsMoreBack`, `settingsSecBack`, `settingsSecDoneButton`, `settingsPrefsNotesTextSizeLink`, `settingsPrefsGestSwapped`, `settingsPrefsKeysMetaLabel`, `settingsPrefsKeysShiftLabel`, `settingsPrefsExportEstimate`, `wsAdminRetry`, `wsAdminMyRole`, `wsAdminWillBeAbleTo`, `membersPageOnline`, `membersPageSoon`, `connectivityBack`, `wsDangerErrorGeneric`, `attachmentRemove`) → **xóa ở cả vi/en/ja** và sinh lại localizations. Bộ test lặp theo khóa ARB chạy ít hơn 29 ca (số ca giảm 10177 → 10148 + 2 ca mới của `arb_no_dead_keys_test`), không test nào có khẳng định riêng về các khóa này bị xóa hay sửa.
- `test_only` (44) và `test_only_arb` (1): **giữ**, ghi vào ngoại lệ kèm lý do theo nhóm: lớp giả debug/test; bộ chuyển đổi nhập/xuất và tiện ích đã có test, màn tương ứng chưa nối; quy tắc/chính sách thuần đã có test, chưa gọi từ giao diện; provider/widget/chỉ mục đã có test, chưa có màn dùng; `knownMessages` (đối chiếu bảng thông báo); `aboutVersionLine` (khóa mẫu của test l10n runtime). Không xóa vì mỗi mục có test hành vi thật và là logic của chức năng đang trên lộ trình; nếu chủ dự án muốn dọn nhóm nào thì xóa cả mã lẫn test của nhóm đó ở PR riêng.

## Kiểm tra
`flutter analyze` sạch; toàn bộ test Flutter đạt; `bash tool/tests/run_all.sh` đạt.
