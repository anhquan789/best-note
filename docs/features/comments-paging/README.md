# Tải bình luận theo con trỏ và báo mất quyền

> Nhánh: `feat/comments-paging` · Ngày: 2026-12-25

## Mục tiêu
Ghi chú nhiều bình luận tốn ít lượt đọc hơn; người bị gỡ quyền thấy đúng lý do thay vì "Thử lại".

## Cách hoạt động
- Tải: đọc từng trang theo mã tài liệu, trang sau bắt đầu sau mã cuối của trang trước, nên mỗi bình luận đọc một lần.
- Nghe khi màn mở: một người nghe duy nhất, không mở lại khi vượt một trang. Trần 10.000 bình luận mỗi ghi chú (Firestore từ chối `limit` lớn hơn).
- Mất quyền (lúc tải hoặc đang nghe): xóa bản lưu trên máy, hiện khối "Không có quyền truy cập".
- Ngoại tuyến: như trước, đọc bản đã lưu và lời đang chờ gửi.

## Ảnh chụp
![Mất quyền (sáng)](screenshots/comments_no_access_light.png)
![Mất quyền (tối)](screenshots/comments_no_access_dark.png)

## Kiểm thử
- `app/test/data/comments/comments_live_test.dart`: trang 3 không đọc lại trang 1 và 2; bình luận mới vẫn tự hiện; lỗi mất quyền không bị lần tải đến muộn đè; bản lưu giữ tiếng Nhật, emoji, giờ UTC.
- `app/test/comments/comments_cloud_page_test.dart`: khối mất quyền, ảnh sáng/tối.

## Ghi chú / việc còn lại
- Lần mở màn vẫn đọc một lượt khi tải và một lượt khi bắt đầu nghe.
- Truy vấn theo trang của `PluginDocStore` chưa chạy với Firestore thật (plugin không chạy trong test); cùng truy vấn đó đã có trong hợp đồng chạy trên Emulator qua REST.
