# Sửa ghi chú cũ rồi tắt app ngay (Q387)

Bài kiểm: `app/test/release/edit_then_killed_test.dart` (vi/en/ja, khoảng 12 giây mỗi ngôn ngữ). Nền là bộ chạy hành trình Q375: DB SQLite thật trên đĩa, prefs giữ qua các lần mở. "Tắt hẳn" là gỡ cây widget (bỏ `ProviderContainer`, đóng DB) rồi mở lại trên cùng tệp DB.

## Kịch bản
Ghi chú cũ gồm đoạn chữ, việc, bảng, nằm ở thư mục A. Mở màn sửa, sửa **chữ + tick việc + ô bảng** cùng lúc rồi cho app xuống nền đúng thứ tự hệ điều hành (inactive → hidden → paused), tắt ở năm mốc:

| Mốc | Tắt khi nào |
|---|---|
| ngay-sau-khi-gõ | không chờ gì sau khi xuống nền (lần lưu chưa bắt đầu xong) |
| một-khung-sau | một khung hình sau |
| đang-lưu | vài mili giây sau (lần lưu đang chạy) |
| hẹn-giờ-vừa-chạy | hẹn giờ tự lưu vừa chạy, chưa xong; không qua nền |
| sau-khi-lưu | đã lưu xong (đối chứng) |

Thư mục và thẻ (đổi từ danh sách ghi chú, ghi xong mới trả về) đổi qua lại rồi tắt, mở lại.

Mở lại phải: còn đúng một ghi chú (không nhân đôi), chữ, tick việc, ô bảng đúng bản vừa sửa, không thay đổi nào bị từ chối trong hàng đợi, không ngoại lệ lúc tắt hay lúc mở.

## Kết quả
Cả năm mốc **đạt**, không tìm ra lỗi. Đã thử phá: bỏ dòng lưu khi app xuống nền ở `editor_page.dart` thì mốc ngay-sau-khi-gõ đỏ (mất chữ), nên bài có hiệu lực.

## Không kiểm / hạn chế
- Tắt đột ngột không qua nền (hỏng máy, hết pin, bị hệ điều hành giết) trong 0,6 giây sau chữ cuối: tự lưu chưa chạy nên mất chữ ở khoảng đó. Ghi chú không có "nháp để khôi phục" như BACKLOG nhắc; đây là thiết kế hiện tại, không phải lỗi mới, cần chủ dự án quyết nếu muốn thêm nháp.
- "Đang gửi" (đồng bộ lên máy chủ) không có ở bộ chạy hành trình cục bộ; phần đó nằm ở `shared_both_open_test.dart` (Q386) và bài đồng bộ ở `test/sync`.
- Đổi thư mục/thẻ ngay trong lúc màn sửa đang mở (từ máy khác) làm lần lưu kế tiếp báo xung đột (đúng thiết kế, người dùng thấy báo); không thử tắt giữa chừng ở trường hợp này.
- Chạy bằng hệ thống đồng hồ giả, DB trong cùng tiến trình: giữa "lệnh ghi đã gửi" và "SQLite đã ghi" không bị cắt thật bằng kill của hệ điều hành.
