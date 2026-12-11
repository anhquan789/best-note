# Q80: trang "chưa có dữ liệu, cần mạng" khi mở app lần đầu ngoại tuyến

> Nhánh: `feat/wire-offline-no-data` · Ngày: 2026-12-11 · Gói: WP-12 · Màn: `SCR-SYNC-OFFLINE` (prototype `08-notifications-sync/sync-neednet.html`, `sync-offline.html`)

## Thay đổi
- Danh sách Ghi chú, khi **ngoại tuyến + không có ghi chú nào + chưa từng đồng bộ** (mở app lần đầu không có mạng), hiện `OfflineNoData` (gỡ dòng allowlist): nói rõ phần này chưa từng tải về máy, trang trống không có nghĩa là không có gì, kèm nút "Thử khi có mạng" (xóa bộ nhớ đệm danh sách rồi gọi đồng bộ ngay).
- Quy tắc thuần `showOfflineNoData` ở `data/sync/connectivity_states.dart`. Chưa biết trạng thái đồng bộ thì chưa kết luận (không hiện); đã từng đồng bộ mà rỗng là rỗng thật nên vẫn hiện trạng thái "Chưa có ghi chú" thường; có dữ liệu cục bộ thì hiện danh sách; có mạng thì như cũ.
- Không thêm chuỗi ARB mới (dùng lại `connectivityNoData*`).

## Kiểm thử (`test/notes/offline_no_data_test.dart`, viết trước)
Bảng chân trị của `showOfflineNoData`; ngoại tuyến + rỗng + chưa đồng bộ hiện trang và Thử lại gọi đồng bộ; có mạng / đã đồng bộ / có dữ liệu cục bộ / trạng thái đồng bộ chưa biết thì không hiện; chữ ja/en; 200% + nền tối không tràn.

## Ảnh chụp
Tab Ghi chú, iPhone 17 Pro, ngoại tuyến, máy chưa có dữ liệu:
| | Sáng | Tối |
|---|---|---|
| vi | ![vi sáng](screenshots/nodata-vi-light.png) | ![vi tối](screenshots/nodata-vi-dark.png) |
| ja | ![ja sáng](screenshots/nodata-ja-light.png) | ![ja tối](screenshots/nodata-ja-dark.png) |

## Giới hạn
Mới nối vào danh sách Ghi chú (màn đầu tiên người dùng thấy); các màn dữ liệu khác (Lịch, Thẻ, Thùng rác...) khi ngoại tuyến lần đầu vẫn dùng trạng thái rỗng riêng của chúng. "Chưa từng đồng bộ" dựa vào `lastSyncedAt` của bộ điều phối; hiện cổng máy chủ thật chưa kết nối nên bản chạy thật luôn ở trạng thái này cho tới khi có Firebase.
