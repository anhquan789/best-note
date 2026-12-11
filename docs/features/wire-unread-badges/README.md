# Q76: huy hiệu số chưa đọc trên chuông và nút chuyển không gian

> Nhánh: `feat/wire-unread-badges` · Ngày: 2026-12-11 · Gói: WP-11/WP-13 · Màn: `SCR-NOTIF-LIST` (chuông ở đầu trang), `SCR-WS-SWITCHER` (nút chuyển không gian; prototype `ws-switcher.html` có `.sw-badge`: số, `99+` khi quá 99)

## Thay đổi
- Widget dùng chung `UnreadBadge` (`core/widgets/unread_badge.dart`): 0 thì không dựng gì, quá 99 hiện "99+", màu `danger`/`onColor` theo token, kiểu `.sw-badge` (viên thuốc, chữ đậm nhỏ).
- Thanh trên của Ghi chú (`NotesAppBar`): **huy hiệu số chưa đọc trên chuông** (nối `inboxUnreadProvider`) và **huy hiệu tổng chưa đọc ở các không gian khác trên nút chuyển không gian** (nối `totalUnreadElsewhere` trên `workspacesProvider` và không gian hiện tại). Nhãn Semantics của hai nút nêu số thật: "Thông báo, 4 chưa đọc" / "Chuyển không gian làm việc, 3 chưa đọc ở không gian khác" (en: "Notifications, 4 unread", ja: "通知, 未読4件"); huy hiệu tự nó bị loại khỏi Semantics để không đọc lặp. Hai nút dùng `excludeSemantics` + `onTap` (không đọc nhãn hai lần, như Q75).
- ARB `unreadBadgeLabel` (số ít/nhiều ở en), `unreadElsewhereLabel` (vi/en/ja).
- Gỡ `inboxUnreadProvider` và `totalUnreadElsewhere` khỏi `tool/dead_code_allow.txt` (`--check --require-wp` xanh).
- Golden Q70 của màn Ghi chú (6 ảnh vi/en/ja × sáng/tối) cập nhật vì thanh trên đổi thật (xuất hiện hai huy hiệu của dữ liệu giả: 4 thông báo, 3 ở không gian khác); các golden khác không đổi.

## Kiểm thử (`test/notes/unread_badges_test.dart`, viết trước)
Quy tắc chữ (0, 1..99, >99); 0 ẩn hoàn toàn; chuông và nút không gian có huy hiệu khi >0, "99+" khi quá 99 nhưng nhãn đọc số thật (150, 120); nhãn vi/en (số ít, số nhiều)/ja; chữ 200% vi và ja sáng/tối không tràn; `NotesPage` nối đúng dữ liệu (chuông 5 theo `inboxUnreadProvider`, nút không gian 3 theo dữ liệu giả).

## Ảnh chụp
Màn Ghi chú, iPhone 17 Pro:
| | Sáng | Tối |
|---|---|---|
| vi | ![vi sáng](screenshots/notes-vi-light.png) | ![vi tối](screenshots/notes-vi-dark.png) |
| ja | ![ja sáng](screenshots/notes-ja-light.png) | ![ja tối](screenshots/notes-ja-dark.png) |

## Giới hạn
Bảng chuyển không gian giữ nguyên chữ "N chưa đọc" từng không gian như cũ (chưa đổi sang `.sw-badge`) và chưa có dòng tổng "N thông báo chưa đọc / Đã đọc hết" của prototype; huy hiệu chưa xuất hiện ở các màn khác ngoài Ghi chú.
