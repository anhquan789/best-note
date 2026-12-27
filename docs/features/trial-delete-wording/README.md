# Bản dùng thử: lời xóa tài khoản nói đúng (Q355)

> Nhánh: `fix/trial-delete-wording` · Ngày: 2026-12-28 · **Chữ mới chờ chủ dự án duyệt.**

Bản dùng thử (chưa nối Firebase, `accountDeleterProvider == null`) không xóa tài khoản nào nhưng kết thúc bằng "Tài khoản đã được xóa". Bản thật giữ nguyên.

## Rà từng câu: có đúng ở bản dùng thử không?
| Màn / câu | Bản dùng thử | Việc làm |
|---|---|---|
| Xong: tiêu đề "Tài khoản đã được xóa" | Sai | Bản thử: "Đã đăng xuất (bản thử)" (`authDelDoneTitleTrial`) |
| Xong: "Cảm ơn bạn đã dùng…" kèm "đăng xuất khỏi thiết bị" | Nửa đúng | Bản thử: "chưa có tài khoản nào bị xóa, chỉ đăng xuất" (`authDelDoneLeadTrial`) |
| Xong: "đăng ký lại sẽ là tài khoản mới, dữ liệu cũ không khôi phục" | Sai (chưa xóa gì) | Ẩn ở bản thử |
| Xong: hai dòng "Bản thử: chưa xóa gì thật…" | Đúng | Giữ |
| "Trước khi xóa" (5 mục: hồ sơ bị xóa, bị loại khỏi không gian…) | Mô tả bản thật | Thêm dòng cảnh báo bản thử ở đầu (`authDelTrialBefore`: nói điều sẽ xảy ra) |
| Xác nhận xóa ("Xóa tài khoản vĩnh viễn") | Nút nói quá | Thêm cùng dòng cảnh báo ở đầu |
| Đăng xuất (sheet): "không xóa dữ liệu trên máy" | Đúng | Giữ |

## Test
`app/test/auth/trial_delete_wording_test.dart`: cả hai bản × vi/en/ja × sáng/tối (30 ca), kể cả ảnh. Ảnh trong `screenshots/` (`done-trial`, `done-real`, `info-trial`).
