# Lịch sử, xem và khôi phục phiên bản ghi chú

> Nhánh: `feat/note-versions-ui` · Ngày: 2026-12-04 · PR: xem PR

## Mục tiêu
WP-06 lát 1: xem lịch sử phiên bản của ghi chú (`SCR-VER-LIST`), xem một bản cũ và so sánh với bản hiện tại (`SCR-VER-VIEW`, gộp `SCR-VER-COMPARE`), khôi phục bản cũ bằng cách tạo bản mới, không ghi đè lịch sử (`SCR-VER-RESTORE`). Nối vào logic `data/versions` đã có (`restoreVersion`, `compareVersions`, `diffDocuments`).

## Cách hoạt động
- Chip "Lịch sử" trong trình soạn thảo → `/notes/edit/:id/versions`: danh sách mới nhất lên đầu, mỗi dòng có thời điểm (múi giờ người xem), tác giả, tóm tắt thay đổi so với bản liền trước ("thêm 1, sửa 1", "đổi tiêu đề", "Bản đầu tiên"), dấu "Bản hiện tại" và "Khôi phục từ …" cho bản tạo bằng khôi phục.
- Chạm một dòng → `/notes/edit/:id/versions/:vid`: nội dung chỉ đọc, tab "So với hiện tại" (chữ thêm xanh gạch chân, chữ xóa đỏ gạch ngang, khối thêm/xóa, đổi kiểu/trạng thái, đổi tiêu đề). Nút "Khôi phục bản này" chỉ hiện với người chỉnh sửa trở lên và khi không phải bản hiện tại.
- `/notes/edit/:id/versions/:vid/restore`: xác nhận "Khôi phục = tạo một bản mới", ba thẻ (hiện tại → bản sẽ khôi phục → bản mới), sau khi khôi phục báo "Đã tạo bản mới từ …" và nhắc bản trước vẫn nằm trong lịch sử. Khóa khi: chỉ xem/bình luận (giải thích), ngoại tuyến (cần mạng, D-48), đã là bản hiện tại.
- Dữ liệu: `VersionsRepository` (interface) + `FakeVersionsRepository` (lịch sử mẫu 5 bản, khôi phục dùng `restoreVersion`). Providers: `versionHistoryProvider` (mới nhất lên đầu), `versionRestoreProvider` (kiểm quyền → kiểm mạng → khôi phục → làm mới lịch sử, người khôi phục là người dùng hiện tại).

## Quyết định
- Bản release chưa có kho thật (TODO nối máy chủ/Firestore): màn lịch sử báo "Không tải được lịch sử phiên bản" kèm Thử lại thay vì dùng dữ liệu giả.
- Khôi phục hiện chỉ ghi vào kho phiên bản; trình soạn thảo chưa tự nạp lại nội dung khi có bản mới từ máy chủ (sẽ làm cùng đồng bộ thật).
- Đặt tên phiên bản (`SCR-VER-NAME`) và thanh trượt dòng thời gian (`SCR-VER-SCRUB`) thuộc lát sau.

## Ảnh chụp
Sáng/tối đủ cặp trong `screenshots/`: `list`, `view`, `diff`, `restore`, `restored`, `list-restored`.

| Lịch sử | Xem | So sánh |
|---|---|---|
| ![](screenshots/list-light.png) | ![](screenshots/view-light.png) | ![](screenshots/diff-light.png) |
| ![](screenshots/list-dark.png) | ![](screenshots/view-dark.png) | ![](screenshots/diff-dark.png) |

| Xác nhận khôi phục | Đã khôi phục | Lịch sử sau khôi phục |
|---|---|---|
| ![](screenshots/restore-light.png) | ![](screenshots/restored-light.png) | ![](screenshots/list-restored-light.png) |
| ![](screenshots/restore-dark.png) | ![](screenshots/restored-dark.png) | ![](screenshots/list-restored-dark.png) |

## Kiểm thử
- `test/versions/fake_versions_repository_test.dart` (lịch sử mẫu, khôi phục không mất lịch sử, liên tiếp, không có bản, tách theo ghi chú), `versions_providers_test.dart` (quyền, ngoại tuyến, người khôi phục, release), `note_versions_pages_test.dart` (3 màn: xem, người xem, ngoại tuyến, hiện tại, Hủy, 200%, lỗi).
- Logic nền đã có test ở `test/data/versions`.

## Ghi chú / việc còn lại
- Trạng thái ngoại tuyến/chỉ xem của màn khôi phục có test nhưng chưa chụp ảnh.
- Nối kho thật, nạp lại trình soạn thảo sau khôi phục, đặt tên bản, thanh trượt thời gian.
