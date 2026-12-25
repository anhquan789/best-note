# Hồ sơ: luôn thấy email của chính mình

> Nhánh: `fix/profile-own-email` · Ngày: 2026-12-25 · PR: Q213, issue #584

## Mục tiêu
Người có vai Người xem, Người bình luận hoặc Người chỉnh sửa mở Hồ sơ vẫn thấy email của mình (trước đây ô trống dù dòng dưới ghi "Lấy từ tài khoản Google").

## Cách hoạt động
- Nguyên nhân: `MembersNotifier` xóa email mọi thành viên khi người dùng không phải quản trị, kể cả bản ghi của mình (chuỗi rỗng, không phải `null`), nên `me?.email ?? account?.email` không bao giờ dùng email tài khoản.
- Sửa: Hồ sơ ưu tiên email của **tài khoản đang đăng nhập**; chỉ khi tài khoản không có email mới dùng bản ghi thành viên. Chính sách "không thấy email thành viên khác" không đổi (vẫn ở `MembersNotifier`).
- Dòng ghi nguồn theo cách đăng nhập: Google → "Lấy từ tài khoản Google…" (có sẵn); Apple → `authProfileEmailApple` (nhắc có thể là email ẩn do Apple tạo); mật khẩu → `authProfileEmailPassword`; chế độ cục bộ → như cũ.

## Ảnh chụp
![Người xem, Google (sáng)](screenshots/profile-viewer-email-light.png)
![Người xem, Google (tối)](screenshots/profile-viewer-email-dark.png)

## Kiểm thử
- `app/test/profile/profile_own_email_test.dart`: cả năm vai thấy email của mình và không thấy email năm thành viên khác; dòng nguồn Google/Apple/mật khẩu.

## Ghi chú / việc còn lại
- 4 ảnh golden `app/test/golden/profile_*` **chưa sinh lại, vẫn trong `golden_legacy.json`**: workflow `golden-regen` chưa có trên nhánh mặc định (`main`) nên `gh workflow run` trả 404; cần chạy khi workflow có trên nhánh mặc định hoặc do chủ dự án chạy từ giao diện GitHub, rồi chép ảnh và xóa 4 khóa `golden/profile_*` khỏi `golden_legacy.json`.
