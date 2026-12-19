# Khóa ứng dụng

> Nhánh: `feat/app-lock` · Ngày: 2026-12-03 · PR: sẽ ghi sau khi mở

## Mục tiêu
Người dùng bật khóa app bằng xác thực của hệ điều hành (Face ID / vân tay / mật mã máy); app che nội dung khi vào màn hình đa nhiệm và hỏi xác thực lại sau khoảng thời gian chờ họ chọn.

## Cách hoạt động
- Luồng chính: Cài đặt › Tài khoản › **Khóa ứng dụng** → bật công tắc (cần xác thực thành công trước) → chọn "Khóa lại sau" (Ngay lập tức / 1 / 5 / 15 phút). Tắt khóa cũng cần xác thực.
- Khi vào nền: lớp che phủ kín nội dung ngay (trước khi hệ điều hành chụp ảnh đa nhiệm). Quay lại trong thời gian chờ → bỏ che; quá thời gian chờ → khóa và tự hỏi xác thực; nút **Mở khóa** để hỏi lại. Mở app lần sau khi đã bật thì bắt đầu ở trạng thái khóa.
- An toàn: chỉ xác thực thành công mới mở; hủy/lỗi/đồng hồ chỉnh lùi đều giữ khóa; sai 5 lần thì chờ tăng dần (tối đa 15 phút).
- Trạng thái: chưa bật, đã bật, đang khóa (lỗi/đợi), không khả dụng (bản release chưa nối `local_auth`: công tắc bị khóa, và cờ "đã bật" cũ bị bỏ qua để không tự khóa chết người dùng).
- Dữ liệu: chỉ lưu cục bộ (`shared_preferences`, khóa `pref.appLock`: đã bật + thời gian chờ); không đi qua outbox, không gửi lên máy chủ.

## Ảnh chụp
![Khóa ứng dụng đã bật (sáng)](screenshots/app-lock-settings-light.png)
![Khóa ứng dụng đã bật (tối)](screenshots/app-lock-settings-dark.png)

## Kiểm thử
- `app/test/security/app_lock_provider_test.dart` (lưu bền, khóa khi mở, thời gian chờ, chờ sau thất bại, không có dịch vụ), `app/test/security/app_lock_gate_test.dart` (lớp che, vòng đời app), `app/test/settings/app_lock_page_test.dart` (màn cài đặt, 44dp, 200%). Logic thuần `AppLockController` đã có test riêng từ trước.
- Ca biên: dữ liệu lưu hỏng; nhấn Mở khóa hai lần; không có dịch vụ xác thực; quay lại đúng ranh giới thời gian chờ.

## Ghi chú / việc còn lại
- Khác prototype `set-applock.html`: prototype dùng mã 6 số riêng của app; bản này dùng xác thực hệ điều hành (theo TASKS-TDD E5), nên không có các bước tạo/đổi mã.
- Chưa nối `local_auth` thật cho release (`appLockServiceProvider` trả null ở release → "chưa khả dụng"); Android cần `FLAG_SECURE` để che ảnh đa nhiệm thật (iOS che bằng lớp phủ khi `inactive`).
