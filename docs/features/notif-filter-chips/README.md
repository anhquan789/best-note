# Thông báo: chip lọc "Tất cả" và "Chưa đọc · N"

> Nhánh: `feat/notif-filter-chips` · Ngày: 2026-12-13 · PR: Q132 · Gói: WP-19 · Màn: `SCR-NOTIF-LIST` (prototype `screens/08-notifications-sync/notif-list.html`), mục #12 của `docs/features/parity-audit-2/README.md`

## Mục tiêu
Prototype có hàng chip "Tất cả" và "Chưa đọc · N" ở đầu hộp thông báo; app không có.

## Thay đổi
- Hai chip ở đầu danh sách (khóa `notif-filter-all`, `notif-filter-unread`), mặc định "Tất cả". N là số chưa đọc thật (`unreadCount`, gồm cả mục đã mất quyền xem vì chúng cũng chưa đọc).
- "Chưa đọc" chỉ hiện các dòng chưa đọc, vẫn gom theo Hôm nay / Hôm qua / Trước đó. Đọc một dòng (chạm chấm, vuốt, chạm dòng) thì N giảm và dòng rời khỏi danh sách đang lọc.
- Khi không còn dòng chưa đọc, "Chưa đọc" hiện trạng thái rỗng riêng "Bạn đã đọc hết / Thông báo mới sẽ hiện ở đây."; hộp thông báo rỗng thật vẫn là "Chưa có thông báo nào" và không có chip.
- Chip: vùng chạm ≥ 44dp, Semantics là nút có trạng thái chọn, token sẵn có. ARB vi/en/ja: `notifFilterAll`, `notifFilterUnread(n)`, `notifCaughtUpTitle`, `notifCaughtUpText`.
- `NotificationsPage` đổi từ `ConsumerWidget` sang `ConsumerStatefulWidget` để giữ trạng thái chip; không đổi dữ liệu hay điều hướng. Bộ lọc không lưu qua lần mở lại (như prototype).

## Ảnh chụp
Dựng bằng widget test ở 402×874 (chưa dùng simulator iPhone 17 Pro).

| Ảnh | Sáng | Tối |
|---|---|---|
| Tất cả (mặc định) | ![](screenshots/notif-all-light.png) | ![](screenshots/notif-all-dark.png) |
| Chưa đọc · 4 | ![](screenshots/notif-unread-light.png) | ![](screenshots/notif-unread-dark.png) |
| Đã đọc hết (lọc Chưa đọc) | ![](screenshots/notif-caught-up-light.png) | |

## Kiểm thử
`app/test/notifications/notif_filter_chips_test.dart` (9 ca): mặc định Tất cả và N khớp; lọc Chưa đọc đúng dòng; đọc một dòng thì N giảm và dòng rời; đọc hết ra trạng thái rỗng riêng; hộp rỗng thật không có chip; nhãn vi/en/ja; vùng chạm, tối và chữ 200% không tràn. Các test thông báo cũ xanh.
