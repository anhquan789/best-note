# Dev/staging dùng dữ liệu thật kể cả ở debug; Trung tâm đồng bộ nêu lý do lỗi thật

> Nhánh: `feat/real-data-in-debug-flavors` · Ngày: 2026-12-19 · Việc gấp từ chủ dự án (qua phiên "ý tưởng và design")

## Vấn đề
Chủ dự án chạy `flutter run --flavor staging -t lib/main_staging.dart` (debug, iOS Simulator; Flutter không chạy `--release` trên Simulator). `useLocalDataProvider` mặc định `kReleaseMode`, nên ở debug **mọi repository là bản giả trong bộ nhớ**: ghi chú không lưu, không có outbox, không có đồng bộ (hàng đợi luôn 0), và còn hiện dữ liệu mẫu ("Studio Hoa Mai"). Lỗi đồng bộ thì chỉ hiện "Chưa đồng bộ được", mọi chi tiết bị nuốt.

## Thay đổi
1. **Chế độ dữ liệu** (`database_providers.dart`, `bootstrap.dart`): `realDataFor(env)` = release **hoặc** (dev/staging và không đặt `--dart-define=FAKE_DATA=true`). `bootstrap` ghi đè qua `dataModeOverrides(env)`: `useLocalDataProvider` (Drift + outbox + đồng bộ), `dbOnDiskProvider` (SQLite trên đĩa, riêng từng `uid`, nên khởi động lại vẫn còn), `releaseModeProvider` (các cổng chưa có bản thật như hộp thư, bình luận, phiên bản, chia sẻ báo "chưa khả dụng", không còn dữ liệu mẫu; Firebase lỗi thì dùng phiên cục bộ thay vì tài khoản giả).
   - **Prod ở debug** và **mặc định của test** giữ nguyên bản giả; **release** luôn thật (kể cả khi lỡ đặt `FAKE_DATA`).
   - Bản giả có cờ rõ ràng: `--dart-define=FAKE_DATA=true`.
2. **Lý do lỗi thật**:
   - `SyncStatus.errorDetail` (kiểu lỗi + thông điệp, cắt 280 ký tự); `SyncReport.error` mang lỗi thật ra khỏi `SyncEngine` (trước đây nuốt vào `markFailed`). Trung tâm đồng bộ hiện khung "Chi tiết kỹ thuật" (chọn được để sao chép).
   - Chưa có tài khoản thật vì Firebase không khởi tạo được: lời giải thích riêng ("Firebase chưa khởi tạo được…") kèm lỗi khởi tạo (`firebaseInitErrorProvider`), không còn câu chung.
3. **Log**: `initFirebase` lỗi in ra console (`[initFirebase] staging: … + ngăn xếp`) và vào nhật ký cục bộ; mỗi lỗi đồng bộ in `[sync] lỗi đồng bộ: …` và ghi nhật ký cục bộ (chỉ kiểu lỗi, theo quy tắc riêng tư của `ErrorLog`).

## Ảnh
`screenshots/sync-error-*.png` (đồng bộ lỗi kèm chi tiết; mẫu: bị từ chối quyền) và `sync-no-firebase-*.png` (Firebase chưa khởi tạo được), sáng/tối, tiếng Việt.

## Kiểm thử
- `test/data/providers/real_data_flavors_test.dart`: bảng điều kiện `realDataFor`, `dataModeOverrides`, và staging debug tạo việc là ghi Drift + xếp outbox.
- `test/data/sync/sync_coordinator_error_detail_test.dart`: chi tiết lỗi từ chuẩn bị/kéo về/đẩy, `onError`, cắt ngắn, xóa khi thành công.
- `test/sync/sync_error_reason_ui_test.dart`: hai trạng thái trên màn hình và ba ngôn ngữ.
- Commit `test:` (đỏ) đi trước commit mã.

## Đã / chưa kiểm
- **Đã kiểm** bằng test đơn vị/widget như trên; nhánh dữ liệu thật vốn đã được `release_boot_smoke_test` kiểm trên DB trong bộ nhớ.
- **Chưa kiểm trên iOS Simulator + Firebase thật**: cần đăng nhập tài khoản thật vào `teamnotes-dev` (agent không dùng tài khoản thật) và app chưa trỏ tới Emulator. Chủ dự án chạy lại `flutter run --flavor staging -t lib/main_staging.dart`, đăng nhập, tạo ghi chú, mở Trung tâm đồng bộ; nếu còn lỗi thì khung "Chi tiết kỹ thuật" và console sẽ nói nguyên nhân.
- Đồng bộ vẫn cần: đăng nhập thật + đã đồng ý + bật "Đồng bộ lên tài khoản" (mặc định tắt, hỏi một lần) + Rules đã deploy.
