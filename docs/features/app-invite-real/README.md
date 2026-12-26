# Mời bằng mã và tham gia không gian chung (lát A4)

> Nhánh: `feat/app-invite-real` · Ngày: 2026-12-24 · PR: Q188 · Phụ thuộc: F3 (Functions lời mời), A3 (Q187)

## Mục tiêu
Chủ sở hữu, quản trị viên tạo mã mời; người nhận dán mã, xem tên không gian và vai, rồi tham gia.

## Cách hoạt động
- **Mời:** ở không gian chung, chọn vai và hạn, tạo mã (`createInvite`). Mã chỉ hiện một lần, dùng cho một người; danh sách chỉ có băm; thu hồi qua `revokeInvite`.
- **Chưa có tên miền** (chủ dự án chốt sau): không dựng liên kết, chỉ sao chép/gửi mã. Dán ở bảng chuyển không gian › "Có lời mời".
- **Tham gia:** `previewInvite` rồi `acceptInvite`; xong thì đồng bộ để kéo không gian về, và không gian hiện trong bảng chuyển. Sai, hết hạn, thu hồi cho cùng một thông báo.
- Chưa đăng nhập: chỉ mời đăng nhập (máy chủ không cho xem trước).
- Màn tham gia chỉ hiện điều máy chủ trả (tên, vai), không bịa người mời hay số thành viên.
- Mã không ghi vào nhật ký lỗi (`/join/<mã>` được che) và không nằm trong thông báo lỗi.

## Ảnh chụp
Ảnh golden do `test/workspace/cloud_invite_ui_test.dart` sinh ra.

![Tạo mã (sáng)](screenshots/invite-code-light-golden.png)
![Tạo mã (tối)](screenshots/invite-code-dark-golden.png)
![Tham gia (sáng)](screenshots/join-code-light-golden.png)
![Tham gia (tối)](screenshots/join-code-dark-golden.png)

## Kiểm thử
- `test/data/workspace/cloud_invites_test.dart`, `test/workspace/cloud_invite_ui_test.dart`
- `test/data/firebase/invite_emulator_test.dart` (hai người dùng, Functions + Rules thật)

## Ghi chú / việc còn lại
- Liên kết sâu `/join/<mã>` cần tên miền và cấu hình iOS/Android (chủ dự án).
- Bấm "Mở ghi chú" sau khi tham gia thì chuyển sang không gian đó (nội dung theo không gian: Q189); không tải được danh sách thì giữ nguyên nơi đang mở.
- Chưa thử với Functions đã deploy.
