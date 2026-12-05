# Cài đặt: tải sẵn ngoại tuyến, bố cục và xoay màn hình, phạm vi cài đặt (WP-15 lát 2)

> Nhánh: `feat/settings-offline-layout` · Ngày: 2026-12-05 · PR: xem PR của nhánh này

## Mục tiêu
Người dùng chọn nơi app giữ sẵn dữ liệu cho lúc mất mạng, thấy app đổi bố cục theo bề rộng cửa sổ (kể cả khi xoay ngang) mà không mất việc đang làm, chọn thanh điều hướng 3 hay 4 mục, và biết mỗi cài đặt có hiệu lực ở phạm vi nào.

## Cách hoạt động
- **SCR-SET-OFFLINE** (`/settings/offline`, mục "Tải sẵn để dùng ngoại tuyến"): chọn không gian giữ sẵn (không gồm nơi đã gỡ) và số tháng lịch (1/3/6/12; số lạ về giá trị gần nhất). Cài đặt của MÁY này, ngoại tuyến vẫn chọn được và có ghi chú "việc tải xuống sẽ chờ đến khi có mạng". "Đặt lại nhóm Dữ liệu", "Xem dữ liệu đã tải" (sang Dung lượng trên máy). Release chưa có danh sách không gian thì báo chưa khả dụng, số tháng vẫn chỉnh được.
- **SCR-SET-LAYOUT** (`/settings/layout`, mục "Bố cục và xoay màn hình"): hiện lớp bố cục thật của cửa sổ (Compact < 600dp, Medium 600–839dp, Expanded ≥ 840dp), vùng thử "gõ rồi xoay máy" (chữ đang gõ và hộp thoại đang mở không mất khi xoay), chọn 3 hay 4 mục điều hướng. Lựa chọn áp dụng thật cho `AppShell`: 4 mục thêm Thông báo giữa Lịch và Cài đặt (mở `/notifications`); cửa sổ không còn compact thì thanh nằm bên trái (né vết cắt màn hình khi xoay ngang), nội dung và tab đang mở giữ nguyên.
- **SCR-SET-SCOPES** (`/settings/scopes`, mục "Phạm vi cài đặt"): ba thẻ Tài khoản / Máy này / Không gian đang mở (có tên), giá trị hiện tại, danh sách cái đã khác mặc định, "Đặt lại cài đặt Máy này", ghi chú ngoại tuyến và quy tắc "quy tắc của không gian được ưu tiên".
- Dữ liệu: `ScopedValues` (logic thuần) lưu theo phạm vi; cài đặt không gian khóa theo mã không gian nên KHÔNG rò sang không gian khác; đọc khoan dung (khóa lạ/sai kiểu/JSON hỏng về mặc định). Lưu cục bộ bằng shared_preferences (`pref.scoped`).
- Token mới: `--nav-rail` / `AppTokens.navRail` (bề rộng thanh bên).

## Ảnh chụp
![Tải sẵn (sáng)](screenshots/offline-light.png)
![Tải sẵn (tối)](screenshots/offline-dark.png)
![Bố cục (sáng)](screenshots/layout-light.png)
![Bố cục (tối)](screenshots/layout-dark.png)
![Phạm vi (sáng)](screenshots/scopes-light.png)
![Phạm vi (tối)](screenshots/scopes-dark.png)
![Xoay ngang: thanh bên (tối)](screenshots/layout-landscape-dark.png)

## Kiểm thử
- Logic: `app/test/settings_scopes/settings_logic_test.dart` (phạm vi, không rò giữa không gian, lớp bố cục, tải sẵn).
- Trạng thái: `scoped_settings_providers_test.dart` (lưu bền, hỏng, đặt lại, không có kho lưu).
- Màn hình: `settings_pages_test.dart` (ba màn, xoay giữ chữ và hộp thoại, 200% tối); thanh điều hướng 3/4 mục và thanh bên: `nav_shell_test.dart`.

## Ghi chú / việc còn lại
- TODO(M1): tải thật theo lựa chọn ngoại tuyến; đồng bộ phạm vi Tài khoản và Không gian khi có mạng; quy tắc không gian ghi đè (`resolve`) mới có logic và test, chưa nối vào cài đặt thật (ví dụ ghi chú hằng ngày).
- "Dùng như máy khác" và "Nhật ký cài đặt" của prototype chưa làm.
- Ngôn ngữ và giao diện tối vẫn nằm ở kho riêng của chúng; trang Phạm vi chỉ đọc giá trị từ đó.
