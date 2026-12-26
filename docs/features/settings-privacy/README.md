# Quyền riêng tư: trung tâm, báo lỗi không lộ nội dung, tính năng tạm tắt (WP-15 lát 1)

> Nhánh: `feat/settings-privacy` · Ngày: 2026-12-05 · PR: xem PR của nhánh này

## Mục tiêu
Người dùng thấy rõ app gửi gì, đổi/rút lại đồng ý, xem một báo lỗi gồm những gì (không bao giờ có nội dung ghi chú), và biết khi nào một tính năng bị người vận hành tạm tắt từ xa.

## Cách hoạt động
- **SCR-SET-PRIVACY** (`/settings/privacy`, mục "Quyền riêng tư và dữ liệu của tôi" trong Cài đặt): trạng thái đồng ý (chưa chọn / đang chia sẻ / không chia sẻ / chính sách đổi), lối vào Chia sẻ dữ liệu sử dụng (`/settings/usage`, có sẵn), Báo lỗi, Chính sách và điều khoản, Xem lại giới thiệu. Hàng "Tính năng tạm tắt" chỉ hiện khi có tính năng bị tắt. Lựa chọn của thiết bị: không cần đăng nhập, ngoại tuyến vẫn đọc và đổi được.
- **SCR-PRIV-CRASH** (`/settings/privacy/crash`): "Có gửi" / "Không bao giờ gửi", trạng thái (chưa đồng ý → chỉ lưu trên máy; đã đồng ý → gửi khi có mạng; người vận hành tạm dừng → chỉ lưu trên máy), "Chạy bộ lọc" cho xem lỗi thô và báo lỗi sau lọc, xem một báo lỗi trên máy, xóa báo lỗi trên máy.
- **SCR-PRIV-KILLSWITCH** (`/settings/privacy/features`): tính năng đang tắt (Lịch Google, Đồng bộ), phần còn dùng bình thường (ghi chú và lịch của không gian luôn còn), "Kiểm tra lại" (cần mạng; lỗi thì giữ trạng thái cũ). Tắt Đồng bộ thì báo dữ liệu và thay đổi đang chờ vẫn an toàn trên máy.
- Báo lỗi: `buildCrashReport` chỉ giữ phiên bản app, hệ điều hành, mẫu máy, TÊN kiểu lỗi, tên hàm + dòng mã, giờ, mã ẩn danh. Thông điệp lỗi (có thể chứa tiêu đề/nội dung/email/token) không bao giờ được giữ; chuỗi riêng tư đã biết bị che. Hàng đợi trên máy tối đa 20; chỉ gửi khi đã chọn ở phiên bản chính sách hiện hành, đồng ý chia sẻ, bật báo lỗi, người vận hành chưa tắt và có mạng (`canSendCrashReports`).
- Cờ từ xa: `RemoteFlagsGateway` (bản giả ở debug; release chưa có cổng nên mọi tính năng bật). Tải một lần khi mở app; lỗi/ngoại tuyến giữ mặc định bật. `FeatureOffNotice` (core/widgets) là thông báo dùng chung cho màn của tính năng bị tắt.
- Dữ liệu: không đi qua outbox; lựa chọn đồng ý lưu bằng shared_preferences (có sẵn).

## Ảnh chụp
![Trung tâm (sáng)](screenshots/privacy-light.png)
![Trung tâm (tối)](screenshots/privacy-dark.png)
![Báo lỗi (sáng)](screenshots/crash-light.png)
![Báo lỗi (tối)](screenshots/crash-dark.png)
![Tính năng tạm tắt (sáng)](screenshots/features-light.png)
![Tính năng tạm tắt (tối)](screenshots/features-dark.png)

## Kiểm thử
- Logic: `app/test/privacy/crash_report_test.dart` (không lộ nội dung/email/token, chuỗi riêng tư, hàng đợi, công tắc từ xa).
- Cổng và trạng thái: `app/test/privacy/privacy_center_providers_test.dart` (cờ, tải khi mở app, hàng đợi báo lỗi, đồng ý/ngoại tuyến/release).
- UI ba màn và `FeatureOffNotice`: `app/test/privacy/privacy_ui_test.dart` (chữ 200% và giao diện tối không tràn).

## Ghi chú / việc còn lại
- TODO M4: cổng thật (Firebase Remote Config; Crashlytics hoặc máy chủ nhận báo lỗi), bắt lỗi toàn cục (`FlutterError.onError`) gọi `record`, lưu bền hàng đợi báo lỗi (hiện ở bộ nhớ).
- Chưa nối `FeatureOffNotice` vào màn Lịch Google và Đồng bộ: Lịch Google nằm ở PR #161 (chưa merge), sẽ nối sau khi #161 vào staging.
- Phần "Dữ liệu của tôi" (xuất/xóa) là đề xuất sau 1.0, chưa làm.
