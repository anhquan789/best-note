# Chia sẻ liên kết: mời qua liên kết, chia sẻ sự kiện, mở liên kết, thẻ xem trước

> Nhánh: `feat/share-links` · Ngày: 2026-12-05 · Gói WP-14 lát 1 (Q32) · PR: sẽ ghi sau khi mở

## Mục tiêu
Gửi liên kết mời vào không gian và liên kết sự kiện qua Zalo/LINE mà không lộ nội dung ra ngoài: token khó đoán, chỉ lưu băm, có hạn/lượt dùng/thu hồi, thẻ xem trước trong chat luôn chung.
Màn: `SCR-SHARE-INVITE`, `SCR-SHARE-EVENT`, `SCR-LINK-OPEN`, `SCR-LINK-PREVIEW`.

## Cách hoạt động
- **Logic thuần** `app/lib/data/share/share_links.dart` (+ `core/utils/sha256.dart`, SHA-256 tự cài, test bằng vector chuẩn):
  - Token = `newSecureCode()` (22 ký tự base62 ≈ 131 bit, nguồn `Random.secure()`); `hashLinkToken` = SHA-256.
  - `LinkVault` (bản giả của máy chủ) **chỉ giữ băm**, không có token gốc; `redeem` tăng lượt chỉ khi hợp lệ; `revoke` có hiệu lực ngay.
  - `statusOf`: thu hồi > hết hạn (đúng hạn là hết) > hết lượt; lượt dùng −1/đúng/+1.
  - Lời mời chỉ cấp xem/bình luận/chỉnh sửa (không Quản trị viên, không Chủ sở hữu); liên kết sự kiện giữ đúng lần họp của chuỗi lặp.
  - `parseShareLink`: chỉ https, đúng tên miền, `/i/` (lời mời), `/e/` (sự kiện), `/n/` (ghi chú), mã ≥ 22 ký tự; từ chối tên miền giả mạo, mã ngắn, đường dẫn thừa.
  - `chatPreview`: thẻ chung "Team Calendar Notes + tên miền", như nhau cho mọi loại, không có chỗ để lộ tiêu đề/giờ/địa điểm/tên không gian. `messageLeaksWorkspace`: chặn lời nhắn nêu tên không gian (không phân biệt hoa thường, dấu).
- **Cổng** `ShareLinkGateway` + `SharePort` (bản giả cho debug/test). Release không có tên miền thật hoặc chưa nối cổng ⇒ cổng là null ⇒ **ẩn chia sẻ** (biểu tượng liên kết ở sự kiện không hiện, màn mời báo "chưa khả dụng").
- **UI**:
  - Mời qua liên kết `/settings/members/invite` (nút Mời ở Thành viên): chọn vai trò (không có Quản trị viên), hạn 24 giờ/7 ngày/30 ngày, lời nhắn, Sao chép/Gửi…, thẻ xem trước, quản lý và thu hồi. Chỉ Chủ sở hữu/Quản trị viên, cần mạng; liên kết chỉ hiện **một lần** lúc tạo (danh sách chỉ có bản ghi, không có token).
  - Chia sẻ sự kiện (biểu tượng liên kết ở chi tiết sự kiện): liên kết `/e/…` mang đúng lần họp, không chứa tiêu đề/giờ; người nhận cần đăng nhập và là thành viên.
  - Mở liên kết `/i/:code`, `/e/:code`: hợp lệ dẫn tới `/join/:code` hoặc lịch; hết hạn, thu hồi, hết lượt, không tìm thấy nói rõ lý do; mã đúng nhưng sai loại đường dẫn coi như không tìm thấy (không lộ loại thật). Màn này không hiện tiêu đề/mã mục tiêu.
  - Xem trước trong chat: thẻ Zalo và LINE cùng giải thích cái gì hiện, cái gì không.
- Sửa kèm: chip lọc vai trò co theo chữ trong `Wrap`; mục "Thành viên" trong Cài đặt có lối vào `/settings/members`.

## Ảnh chụp (iPhone 17 Pro, bản debug với dữ liệu giả)
| | Sáng | Tối |
|---|---|---|
| Gửi liên kết mời (đã tạo liên kết) | ![](screenshots/invite-light.png) | ![](screenshots/invite-dark.png) |
| Chia sẻ sự kiện | ![](screenshots/event-light.png) | ![](screenshots/event-dark.png) |
| Xem trước trong chat | ![](screenshots/preview-light.png) | ![](screenshots/preview-dark.png) |

`SCR-LINK-OPEN` chưa có ảnh: app chưa đăng ký được địa chỉ liên kết trên máy (cần cấu hình native ở M4), nên không mở được từ bên ngoài trên simulator; được kiểm bằng test widget đủ trạng thái.

## Kiểm thử
- `test/share/sha256_test.dart`, `share_links_test.dart` (đỏ trước): vector SHA-256; token (≥128 bit, 2000 token không trùng, tất định khi truyền nguồn ngẫu nhiên); chỉ lưu băm; hạn/lượt/thu hồi tại mốc −1/đúng/+1 và thứ tự ưu tiên; redeem; vai trò; phân tích liên kết (tên miền giả mạo…); thẻ xem trước; chặn lời nhắn nêu tên.
- `test/share/share_links_ui_test.dart`: quyền, ngoại tuyến, thu hồi, sao chép/gửi, thẻ xem trước, các trạng thái mở liên kết, chữ 200% tối.

## Ghi chú / việc còn lại
- Chưa làm `SCR-LINK-PUBLIC`, `SCR-LINK-WEB` (trang web công khai) và đăng ký địa chỉ liên kết (universal link/app link) ở native.
- Bản thật chờ Cloud Function (token băm ở máy chủ, thu hồi tức thì). Chuỗi tiếng Việt cứng (chờ i18n).
