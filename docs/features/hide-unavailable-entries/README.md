# Q262: ẩn lối vào dẫn tới "chưa khả dụng ở bản này"

Mọi lối vào đọc `entryAvailableProvider` (`app/lib/data/providers/entry_providers.dart`), suy ra từ cổng phía sau. Khi có cổng thật, lối vào tự hiện lại, không phải sửa giao diện. Mở thẳng địa chỉ vẫn hoạt động và báo "chưa khả dụng".

## Cổng không dùng được ở bản phát hành và lối vào

| Provider | Khi nào không dùng được | Lối vào bị ẩn |
|---|---|---|
| `planGatewayProvider` | release | Cài đặt: chip nhanh, hàng hồ sơ, mục và kết quả tìm "Gói" |
| `gcalGatewayProvider` | release | Cài đặt: Google Calendar |
| `devicesGatewayProvider` | release | Cài đặt: Thiết bị; Bảo mật: hàng thiết bị |
| `versionsRepositoryProvider` | release | Trình soạn › Thêm › lịch sử phiên bản |
| `inboxRepositoryProvider` | release | Chuông ở Ghi chú, mục Thông báo ở thanh điều hướng, lựa chọn thanh 4 mục ở Bố cục |
| `commentsRepositoryProvider` | release chưa đăng nhập; không gian cá nhân | Trình soạn: nút và chip Bình luận |
| `shareRepositoryProvider` (`Unavailable…`) | release | Trình soạn: nút Chia sẻ |
| `shareLinkGatewayProvider` | release | Sự kiện: nút Chia sẻ |
| `inviteLinkGatewayProvider` | release chưa đăng nhập; không gian cá nhân | Thành viên: nút Mời; Cài đặt không gian: Liên kết mời |
| `releaseModeProvider` | release | Cài đặt: hai màn thử nghiệm (gõ, gộp ngoại tuyến) |
| `reportGatewayProvider` | release | **Giữ nguyên** lối vào Báo cáo nội dung (chủ dự án quyết) |
| `presenceGatewayProvider`, `remoteFlagsGatewayProvider`, `crashSinkProvider` | release | Không có lối vào riêng |

## Ảnh (chế độ phát hành; chữ Nhật hiện ô vuông do phông của test)

| Màn | Sáng | Tối |
|---|---|---|
| Cài đặt | ![](screenshots/cai-dat-sang.png) | ![](screenshots/cai-dat-toi.png) |
| Trình soạn, menu Thêm | ![](screenshots/trinh-soan-sang.png) | ![](screenshots/trinh-soan-toi.png) |
| Sự kiện (Lịch) | ![](screenshots/su-kien-sang.png) | ![](screenshots/su-kien-toi.png) |
| Ghi chú | ![](screenshots/ghi-chu-sang.png) | ![](screenshots/ghi-chu-toi.png) |

## Màn Thành viên khi chưa mời được

Không gian chỉ có mình bạn hiện câu `membersPageAloneSoloText` (chờ chủ dự án duyệt chữ) thay cho câu rủ mời.
