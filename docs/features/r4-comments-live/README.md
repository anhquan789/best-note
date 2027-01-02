# Bình luận tự hiện và đọc được lúc mất mạng

> Nhánh: `feat/r4-comments-live` · Ngày: 2026-12-25 · Q206 (nối tiếp `docs/features/r4-comments/`)

## Mục tiêu
Đang mở màn bình luận thì thấy ngay lời người khác viết; mở app lúc mất mạng vẫn đọc được bình luận đã tải.

## Cách hoạt động
- **Nghe trực tiếp** chỉ khi màn danh sách hoặc màn luồng đang mở. Đóng màn thì hủy đăng ký. Trình soạn (chip số bình luận) không nghe.
- **Bản lưu** ở bảng `comment_cache` trong DB máy (lược đồ v16); tải được thì thay toàn bộ, mất mạng thì đọc bản lưu cộng lời đang chờ gửi.
- **Quá 500 bình luận:** tải tiếp cho đủ, không bỏ bớt.
- **Khóa ghi chú** hoặc **mất quyền** (bị đuổi, máy chủ từ chối đọc): ngừng nghe và xóa bản lưu.

## Ảnh chụp
![Mở lại lúc mất mạng (sáng)](screenshots/comments-offline-light.png)
![Mở lại lúc mất mạng (tối)](screenshots/comments-offline-dark.png)

## Kiểm thử
- `app/test/data/comments/comments_live_test.dart` (đếm số người nghe và số tài liệu đã nhận), `app/test/data/db/migration_v16_test.dart`.
- `app/test/data/comments/cloud_comments_emulator_test.dart`: hai người với Rules thật. Emulator REST không có luồng nghe nên test hỏi lại mỗi 100 ms; **listener thật của plugin (`PluginDocStore.watch`) chưa được chạy**, cần thử trên máy thật.

## Việc còn lại
- Ghi chú bị xóa hẳn thì bản lưu bình luận của nó còn trong DB tới khi rời không gian (không hiện ở đâu).
- Mỗi lần mở màn đọc lại toàn bộ bình luận của ghi chú (một lượt tải và một lượt đăng ký nghe).
