# Nhật ký cài đặt, Cài đặt nhanh, Tùy chỉnh lần đầu, Studio giao diện

> Nhánh: `feat/settings-more-2` · Ngày: 2026-12-07 · PR: xem PR của nhánh này

Mã màn hình: `SCR-SET-LOG` (Nhật ký cài đặt), `SCR-SET-QUICK` (Cài đặt nhanh), `SCR-SET-SETUP` (Tùy chỉnh lần đầu), `SCR-SET-PERSONALIZE` (Studio giao diện). Hàng đợi Q43, lát 5 của WP-15.

## Mục tiêu
Cho người dùng thấy và hoàn tác mọi thay đổi cài đặt, bật/tắt nhanh các mục hay dùng, thiết lập ban đầu trong vài bước (bỏ qua được), và chọn phong cách giao diện trong những gì bộ token cho phép.

## Cách hoạt động
- Lối vào: Cài đặt → Giao diện và ngôn ngữ → "Studio giao diện" (`/settings/studio`), "Cài đặt nhanh" (`/settings/quick`), "Tùy chỉnh lần đầu" (`/settings/setup`); Cài đặt → Dữ liệu và ngoại tuyến → "Nhật ký cài đặt" (`/settings/log`).
- Nhật ký: mọi thay đổi của kho cài đặt theo phạm vi (Máy này/Tài khoản/Không gian) tự được ghi: tên, phạm vi, giờ và giá trị cũ → mới. Cài đặt nhạy cảm (mã thư mục mặc định, danh sách không gian giữ sẵn) **chỉ ghi tên và giờ**, không ghi giá trị; không bao giờ có nội dung ghi chú. Tối đa 200 dòng, mới nhất trên cùng, lưu cục bộ. Chạm một dòng → "Quay về mốc này" (dòng che giá trị không hoàn tác được; ngoại tuyến chỉ hoàn tác được cài đặt Máy này). "Đặt lại về mặc định": hai bước xác nhận, liệt kê rõ những gì KHÔNG bị đụng tới, rồi nút Hoàn tác.
- Cài đặt nhanh (máy này): bốn ô Giao diện tối, Tiết kiệm dữ liệu, Chữ lớn (130%), Rung phản hồi. Chạm bật/tắt, nhấn giữ mở trang chi tiết, chấm màu khi khác mặc định, "Đặt lại về mặc định". Có nhãn trợ năng nêu trạng thái.
- Tùy chỉnh lần đầu: ba bước (ngôn ngữ, giao diện, cỡ chữ), mỗi lựa chọn áp dụng ngay; Quay lại, Bỏ qua bước này, Bỏ qua tất cả; kết thúc bằng tóm tắt và đánh dấu xong; "Làm lại từ đầu" đặt lại cờ.
- Studio giao diện: xem trước sống (thẻ ghi chú + nút +), bộ chủ đề đặt sẵn (Mặc định/Tập trung/Thoáng), màu nhấn chỉ chọn trong 8 màu của app (không nhập mã màu), mật độ, độ bo góc, vùng chạm 48/56/64dp, tay thuận. Hoàn tác và "Đặt lại Studio". Giá trị lạ trong dữ liệu lưu tự về mặc định.

## Ảnh chụp
![Nhật ký (sáng)](screenshots/log-light.png)
![Nhật ký (tối)](screenshots/log-dark.png)
![Cài đặt nhanh (sáng)](screenshots/quick-light.png)
![Cài đặt nhanh (tối)](screenshots/quick-dark.png)
![Tùy chỉnh lần đầu (sáng)](screenshots/setup-light.png)
![Tùy chỉnh lần đầu (tối)](screenshots/setup-dark.png)
![Studio (sáng)](screenshots/studio-light.png)
![Studio (tối)](screenshots/studio-dark.png)

## Kiểm thử
- Logic: `app/test/settings_more2/settings_log_test.dart` (diff, che giá trị nhạy cảm, lưu/đọc, hoàn tác theo không gian), `personalize_prefs_test.dart` (chỉ nhận giá trị trong token, bộ chủ đề), `setup_flow_test.dart`.
- Giao diện: `settings_log_page_test.dart`, `quick_settings_page_test.dart`, `setup_page_test.dart`, `studio_page_test.dart` (hoàn tác, hai bước xác nhận, ngoại tuyến, chữ 200% và giao diện tối không tràn, vùng chạm).
- Trang "Phạm vi cài đặt" nay có nhãn cho mọi cài đặt mới (dùng chung `settingLabel`); test của trang đó dùng khung cao hơn vì danh sách dài hơn.

## Ghi chú / việc còn lại
- Studio giao diện hiện lưu và xem trước sống; màu nhấn, mật độ, bo góc, vùng chạm, tay thuận **chưa áp dụng cho cả app** (cần nối vào theme/layout ở bước sau).
- Nhật ký chỉ thấy các thay đổi đi qua kho cài đặt theo phạm vi; giao diện sáng/tối, cỡ chữ app, ngôn ngữ và đồng bộ đang lưu riêng nên chưa vào nhật ký. Chưa có "Nạp nhật ký mẫu" và xác nhận bằng cách gõ chữ.
- Cài đặt nhanh chưa có ô "Tắt thông báo 1 giờ", "Ngoại tuyến thử", "Khóa app ngay", "Một tay", "Giảm chuyển động" và thanh trượt cỡ chữ. Tùy chỉnh lần đầu chưa tự hiện ở lần chạy đầu tiên (mới mở thủ công từ Cài đặt). Studio chưa có hiệu chỉnh vùng với tới.
- Cài đặt nhanh và Tùy chỉnh lần đầu là đề xuất CS-14; Studio là CS-02/CS-03 — đang chờ chủ dự án duyệt ở G1 (GQ-33).
