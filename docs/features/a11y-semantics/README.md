# Trợ năng: kiểm toán Semantics, công tắc giảm chuyển động và chữ đậm

> Nhánh: `chore/a11y-semantics` · Ngày: 2026-12-07 · PR: xem PR của nhánh này

Hàng đợi Q45, WP-19 lát 2. Màn liên quan: `SCR-SET-TEXT` (Cỡ chữ và trợ năng), Lịch tháng.

## Mục tiêu
Bảo đảm các màn chính (Ghi chú, Lịch, Soạn thảo, Cài đặt) đọc được bằng trình đọc màn hình, vùng chạm không nhỏ hơn `AppTokens.touchMin` (44dp), thứ tự đọc từ trên xuống; thêm công tắc Giảm chuyển động và Chữ đậm trong app.

## Cách hoạt động / thay đổi
- Bộ test kiểm toán `app/test/a11y/semantics_audit_test.dart` duyệt cây Semantics của 20 màn (Ghi chú, Lịch, Soạn thảo, Cài đặt): mọi nút chạm được phải ≥ 44dp ở cả hai chiều và thứ tự đọc không nhảy ngược lên trên. Bộ `semantics_labels_test.dart` có sẵn vẫn bảo đảm mọi nút có tên. Ngoại lệ có chủ đích: phần bị cắt ở mép/ dưới thanh điều hướng (cuộn dở) và khối giờ của sự kiện (cao theo thời lượng).
- Sửa lỗi kiểm toán tìm ra: ô ngày của lưới tháng cao 41dp → nay ≥ 44dp (hàng không thấp hơn `touchMin` + khoảng hở; màn thấp thì lưới cuộn được) và ô lấp đầy cả hàng nên vùng chạm bằng đúng vùng tô sáng; hàng công tắc của Cài đặt (`SmSwitchRow`) gộp hàng và công tắc thành MỘT nút cho trình đọc màn hình thay vì hai nút trùng nhau.
- Công tắc mới trong Cài đặt → Cỡ chữ và trợ năng → "Trợ năng": **Giảm chuyển động** và **Chữ đậm** (`reduceMotionProvider`, `boldTextProvider`, lưu cục bộ, mặc định tắt). `A11yScope` áp lên `MediaQuery` (`disableAnimations`, `boldText`) cho cả app và CỘNG với cài đặt của hệ thống: hệ thống đã bật thì luôn bật, công tắc trong app chỉ bật thêm. Hoạt ảnh dùng `context.motion` nên thời lượng về 0 và hoàn tất ngay.

## Ảnh chụp
![Trợ năng (sáng)](screenshots/a11y-light.png)
![Trợ năng (tối)](screenshots/a11y-dark.png)
![Lịch tháng, ô ≥ 44dp (sáng)](screenshots/month-light.png)
![Lịch tháng, ô ≥ 44dp (tối)](screenshots/month-dark.png)

## Kiểm thử
- `app/test/a11y/semantics_audit_test.dart` (vùng chạm và thứ tự đọc, 20 màn).
- `app/test/a11y/motion_bold_toggle_test.dart`: mặc định/lưu lại, bật giảm chuyển động thì hoạt ảnh xong ngay (khung đầu), tắt thì chạy bình thường, hệ thống bật thì vẫn tắt hoạt ảnh, chữ đậm cộng với hệ thống, màn Cài đặt có hai công tắc và không tràn ở 200% tối.

## Ghi chú / việc còn lại
- Kiểm toán chưa phủ mọi màn phụ (chỉ 20 màn chính) và chưa kiểm hộp thoại/sheet đang mở; đọc thứ tự dựa trên thứ tự duyệt mặc định của Flutter, chưa dùng `sortKey` riêng.
- Nhãn hai công tắc mới nằm trong `SettingsStrings` (tiếng Việt), chờ lát i18n cho nhóm Cài đặt.
