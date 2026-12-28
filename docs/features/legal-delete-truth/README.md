# "Trước khi xóa" nói đủ, điều khoản không còn nút giả (Q371)

> Nhánh: `fix/legal-delete-truth` (dựa trên #772) · Ngày: 2026-12-28 · **Chữ mới (vi/en/ja) chờ chủ dự án duyệt.**

## (1) "Trước khi xóa" nói phần cá nhân trên máy chủ bị xóa
`AccountDeletionService` xóa thật ghi chú, sự kiện, việc, thẻ, mẫu, thư mục và ghi chú sự kiện trong không gian cá nhân, nhưng màn không nói. Nay có mục đầu tiên, trước mục hồ sơ: **"Ghi chú, lịch và việc của riêng bạn bị xóa"** (`authDelInfo0Title/Text`, vi/en/ja), kèm lời nhắc chọn "Xuất dữ liệu trước". Bộ đếm theo số mục (`0/6`). **Bản dùng thử không có mục này** (không có máy chủ, không xóa gì) và giữ dòng riêng của Q355.

## (2) Màn điều khoản
| Nút / câu | Trước | Sau |
|---|---|---|
| Quả địa cầu "Mở bản web" | Chỉ hiện "(giả lập)" | **Bỏ** (chưa có trang web); khoảng trống giữ cân đối thanh tiêu đề |
| "Gửi email" | Chỉ hiện "(giả lập)" | **"Sao chép email"**: chép địa chỉ như màn Về ứng dụng (`aboutCopiedMail`); ẩn khi prod chưa có email |
| "Sao chép phiên bản: v1.0.0 (100)" | Chép chữ cứng `v1.0.0 (100)` | Chép và hiển thị `appInfoProvider.label` (nay 0.1.0 (1)) |
| Hỗ trợ › Xóa tài khoản "…hoặc qua trang web" | Hứa cách chưa có | Nói đúng: xóa trong app; không còn thiết bị thì cài lại app, đăng nhập rồi xóa; gửi yêu cầu qua web chưa mở (`authLegalS3Text`) |

## Rà mọi nút chỉ hiện thông báo
| Chỗ | Kết luận |
|---|---|
| Điều khoản: 3 nút trên | Sửa như bảng trên |
| Ảnh ghi chú: hộp thoại quyền, nút **"Mở Cài đặt"** chỉ hiện gợi ý "hãy bật quyền…" (không có plugin mở Cài đặt) | Đổi nhãn thành **"Xem cách bật"** (`imageHowToEnable`) cho khớp việc nút làm |
| Địa điểm sự kiện: "Liên kết web sẽ hỏi xác nhận trước khi mở" | App không mở liên kết nào → đổi thành "App chưa mở được liên kết web, nên liên kết chỉ được lưu lại" (`calLocationNote`) |
| Thông báo: "Mở Cài đặt" ở màn bị từ chối | Gọi `openSettings` của cổng thông báo, giữ |
| `notifFlowOsNote` "hộp thoại hệ điều hành mô phỏng" | Chỉ dựng ở debug (`SimulatedPromptService`); ghi vào danh sách ngoại lệ của test kèm lý do |
| Các snackbar còn lại (lưu, hoàn tác, cần mạng, hết quyền…) | Báo kết quả của thao tác có thật; giữ |

## Kiểm thử
`app/test/auth/legal_delete_truth_test.dart` (đỏ trước): quét mọi chuỗi vi/en/ja chặn "giả lập / simulated / シミュレーション" (trừ `notifFlowOsNote`), mục "Trước khi xóa" (vi/en/ja × sáng/tối, bản thật và bản dùng thử), điều khoản (không quả địa cầu, email chép đúng, phiên bản lấy từ `appInfoProvider`), không hứa mở Cài đặt/xác nhận liên kết/xóa qua web. Cập nhật `legal_support_email_test.dart` theo nhãn mới.

## Ảnh chụp
`screenshots/delete-info-{light,dark}.png`, `screenshots/legal-support-{light,dark}.png`.
