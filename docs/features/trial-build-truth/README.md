# Bản dùng thử: rà mọi lời "đã xong" (Q360)

> Nhánh: `test/trial-build-truth` · Ngày: 2026-12-28 · **Chữ mới chờ chủ dự án duyệt.**

"Bản dùng thử" = bản release chưa nối Firebase: phiên cục bộ (`LocalAuthRepository`), mọi cổng đám mây (`docStore`, `functions`, báo cáo, thiết bị, Lịch Google, gói, quyền riêng tư) là `null` hoặc "chưa khả dụng". Q355 đã rà luồng xóa tài khoản; Q360 rà phần còn lại.

## Cách rà
Dựng bản dùng thử (`releaseModeProvider = true`, không Firebase) rồi mở **mọi route** của app (hơn 100), thu mọi chữ hiện ra, lọc câu khẳng định đã làm xong ("Đã …", "thành công", "đã gửi/đồng bộ/xong"). Từng câu được truy về mã để xem có xảy ra thật không.

## Bảng: câu nào có xảy ra thật ở bản dùng thử?
| Màn / câu | Thật? | Kết luận |
|---|---|---|
| `/choose` "Đăng nhập thành công" + "Người dùng trên máy này" | **Không**: không có đăng nhập nào, chỉ có phiên cục bộ | **Sửa** → "Đang dùng trên máy này (chưa đăng nhập tài khoản)" |
| `/choose` "Tôi có lời mời: Dán liên kết mời…" | Bấm vào chỉ ra "chưa khả dụng ở bản này" | **Sửa** gợi ý: nói rõ bản thử chưa mở được lời mời, vẫn tạo được không gian trên máy |
| Trung tâm đồng bộ, hàng đợi, viên "Đã đồng bộ" (Ghi chú, Lịch ngoại tuyến) | Đã có `SyncBlock` (#626): bản thử hiện "Chưa bật đồng bộ / Chỉ trên máy này" | Đúng, giữ |
| Hồ sơ → Lưu | Lưu vào máy, đúng | Giữ |
| Đăng xuất (sheet) | Đăng xuất phiên cục bộ thật; chữ riêng cho "chỉ trên máy này" | Giữ |
| Xóa tài khoản (4 màn) | Đã sửa ở Q355 | Giữ |
| Mời thành viên, liên kết mời | Ẩn bởi `entryAvailable`; `/join/…` báo "chưa khả dụng" | Đúng, giữ |
| Chia sẻ ghi chú/lịch | `UnavailableShareRepository`, nút bị ẩn | Đúng, giữ |
| Báo cáo lạm dụng | "Báo cáo chưa khả dụng ở bản này" (không có "Đã gửi tới hỗ trợ") | Đúng, giữ |
| Thiết bị đã đăng nhập, đăng xuất máy khác | "Danh sách thiết bị chưa khả dụng ở bản này" | Đúng, giữ |
| Lịch Google, Gói, Quyền riêng tư (cờ từ xa, báo lỗi) | "chưa khả dụng ở bản này" hoặc chỉ ghi lựa chọn trên máy ("App chưa gửi gì") | Đúng, giữ |
| Đổi mật khẩu | Không có màn này ở bản dùng thử | Không áp dụng |
| `/welcome`, `/intro`: thẻ minh họa có "Đã đồng bộ", "Studio Hoa Mai" | Là ảnh minh họa dữ liệu mẫu của giới thiệu, giống ở mọi bản | Giữ, ghi nhận (không phải báo cáo trạng thái) |
| Xuất dữ liệu "xong" | Ghi tệp trên máy thật | Giữ |

Kết quả: chỉ một chỗ nói sai (`/choose`). Còn lại đã trung thực nhờ #626, Q262 và Q355.

## Test
`app/test/auth/trial_build_truth_test.dart` (16 ca: bản thử / bản thật × vi/en/ja × sáng/tối, kèm ảnh). Test đỏ trước khi sửa. Ảnh: `screenshots/choose-{trial,real}-{light,dark}.png`.
