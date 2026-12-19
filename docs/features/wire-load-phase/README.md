# Q82: màn mở app đọc pha tải thật

> Nhánh: `feat/wire-load-phase` · Ngày: 2026-12-11 · Gói: WP-12 · Màn: `SCR-SYNC-LOADING` (prototype `08-notifications-sync/sync-loading.html`)

## Thay đổi
- Danh sách Ghi chú tính **pha tải thật** bằng `loadPhase(hasCache, loading, offline, error)` (gỡ dòng allowlist) và truyền cho khung chờ `AppOpenSkeleton(phase)`; dòng chú thích dưới khung xương không còn là một câu cố định mà theo pha: lần đầu "Đang tải dữ liệu lần đầu…", đã có dữ liệu mà đang tải lại "Đang cập nhật dữ liệu…".
- Mới `loadPhaseText` và `LoadPhaseAnnouncer` (`core/widgets/load_phase.dart`): một vùng **liveRegion** không nhìn thấy ở đầu màn Ghi chú, đọc chữ của pha mỗi khi pha đổi: lần đầu → cập nhật → "Đã tải xong"; ngoại tuyến có dữ liệu → "Đang dùng dữ liệu đã lưu trên máy"; pha lỗi không đọc gì (khối lỗi tự nói).
- ARB mới (vi/en/ja): `loadPhaseUpdating`, `loadPhaseCachedOffline`, `loadPhaseDone`; pha lần đầu dùng lại `connectivityFirstLaunchCaption`.
- Hình ảnh pha lần đầu không đổi so với trước (cùng khung xương và chú thích), nên golden Ghi chú vẫn khớp trong ngưỡng dung sai.

## Kiểm thử (`test/notes/load_phase_test.dart`, viết trước)
Chữ từng pha theo vi/en/ja và pha lỗi không có chữ; `AppOpenSkeleton` theo pha; `LoadPhaseAnnouncer` có `liveRegion` và nhãn đúng cho từng pha; trên `NotesPage`: đang tải lần đầu → "tải lần đầu", xong → "Đã tải xong"; tải lại khi đã có dữ liệu → "Đang cập nhật dữ liệu…"; ngoại tuyến có dữ liệu → "dữ liệu đã lưu"; lỗi → không có vùng thông báo; ja/en và 200% nền tối không tràn.

## Ảnh chụp
Tab Ghi chú lúc mở app lần đầu (pha tải lần đầu, sau 1,2 giây hiện thêm lời giải thích), iPhone 17 Pro:
| | Sáng | Tối |
|---|---|---|
| vi | ![vi sáng](screenshots/loading-vi-light.png) | ![vi tối](screenshots/loading-vi-dark.png) |
| ja | ![ja sáng](screenshots/loading-ja-light.png) | ![ja tối](screenshots/loading-ja-dark.png) |

## Giới hạn
Danh sách Ghi chú tải lại (`skipLoadingOnRefresh: false`) vẫn thay danh sách bằng khung xương khi làm mới nên pha "đang cập nhật" cũng hiện dưới dạng khung xương chứ chưa phải danh sách cũ kèm dòng báo; việc đổi hành vi đó nằm ngoài Q82. Mới nối vào Ghi chú; các màn dữ liệu khác chưa đọc pha. Ảnh chỉ chụp pha lần đầu (các pha khác phủ bằng test).
