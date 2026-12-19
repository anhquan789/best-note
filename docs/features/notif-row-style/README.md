# Thông báo: dạng dòng theo prototype (avatar kèm biểu tượng loại, nhãn "Mới", thẻ theo nhóm)

> Nhánh: `feat/notif-row-style` · Ngày: 2026-12-14 · PR: Q133 · Gói: WP-19 · Màn: `SCR-NOTIF-LIST` (prototype `screens/08-notifications-sync/notif-list.html`), mục #13 của `docs/features/parity-audit-2/README.md`

## Mục tiêu
Dòng thông báo của app là biểu tượng phẳng, giờ ở cột phải và nền chưa đọc tô đặc. Prototype: avatar người gửi kèm biểu tượng loại ở góc, dòng phụ có giờ + nhãn "Mới" (+ "Không có quyền"), gom từng nhóm ngày trong một thẻ bo góc, nền chưa đọc nhạt dần.

## Thay đổi
- **Avatar + huy hiệu loại**: avatar tròn chữ cái đầu của người gửi (`SheetAvatar`, màu theo tên) và huy hiệu tròn 22dp ở góc dưới (biểu tượng loại, màu theo loại: mời = primary, đổi giờ = warn, nhắc = accent, nhắc đến = info, việc = success, trả lời = ink2). Khóa `row-avatar-<id>`, `row-badge-<id>`.
- Thông báo không có người gửi (hệ thống) và **mục đã mất quyền xem** (không được lộ tên) dùng vòng tròn trung tính với biểu tượng loại, không huy hiệu.
- **Dòng phụ**: giờ, nhãn "Mới" (`row-new-<id>`, chỉ dòng chưa đọc), nhãn "Không có quyền" kèm ổ khóa (`row-noaccess-<id>`, chỉ mục mất quyền). Giờ không còn ở cột phải.
- **Thẻ theo nhóm**: mỗi nhóm Hôm nay / Hôm qua / Trước đó nằm trong một thẻ bo góc có viền (`notif-card-today|yesterday|earlier`), các dòng ngăn bằng đường kẻ mảnh.
- **Nền chưa đọc**: dải `primarySoft → surface` nhạt dần (điểm dừng `AppTokens.notifUnreadFade`, thêm cả `--notif-unread-fade` trong `tokens.css`), thay màu đặc; dòng đã đọc không tô, chữ tiêu đề `ink2`.
- Semantics: dòng chưa đọc đọc "…, <giờ>, Mới" (`notifNew`). Chấm đọc/vuốt/chạm dòng giữ nguyên, không đổi điều hướng.
- Dữ liệu: thêm trường tùy chọn `InboxItem.actorName` (mặc định null) vì mô hình chưa có người gửi; dữ liệu giả có sẵn được điền tên. Kho thật chưa có nguồn nên phần điền tên khi có là việc của lát nối Firebase.
- ARB vi/en/ja: `notifNew`, `notifNoAccess`.

## Ảnh chụp
Cặp prototype / app ở 402×874. Prototype: Chrome không đầu; app: widget test (chưa dùng simulator iPhone 17 Pro). Dữ liệu minh họa hai bên khác nhau (người gửi, số mục).

| Ảnh | Prototype | App |
|---|---|---|
| Sáng | ![](screenshots/proto-notif-light.jpg) | ![](screenshots/app-notif-light.png) |
| Tối | ![](screenshots/proto-notif-dark.jpg) | ![](screenshots/app-notif-dark.png) |

## Kiểm thử
`app/test/notifications/notif_row_style_test.dart` (12 ca): nhãn Mới và chấm chỉ ở dòng chưa đọc; avatar chữ cái đầu và huy hiệu, mục mất quyền không lộ tên; nhãn Không có quyền; giờ nằm dòng phụ; nhóm trong thẻ đúng theo ngày; nền chưa đọc là dải màu; Semantics đọc Mới; chạm dòng và chấm vẫn hoạt động; nhãn vi/en/ja; tối và chữ 200% không tràn. Các test thông báo cũ xanh.
