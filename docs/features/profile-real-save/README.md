# Hồ sơ: nối dữ liệu thật, Lưu ghi thật, kiểm tên

> Nhánh: `feat/profile-real-save` · Ngày: 2026-12-14 · PR: Q138 (MUST) · Gói: WP-19 · Màn: `SCR-AUTH-PROFILE` (prototype `screens/01-onboarding-auth/auth-profile.html`, kể cả `?state=error`), phát hiện ở `docs/features/parity-check-3/README.md`

## Vấn đề
Hồ sơ là bản nháp cục bộ: nút Lưu bật rồi `onTap: () {}` không làm gì; tên, email, avatar là chuỗi demo; ô Ngôn ngữ chỉ đổi biến `_lang` dù ghi "cùng giá trị với Cài đặt"; không kiểm tên.

## Thay đổi
- **Tên**: đọc từ thành viên của mình (`membersProvider`, cùng nguồn với thẻ hồ sơ ở Cài đặt) và ghi qua kho thành viên: thêm `MembersRepository.setDisplayName` (bản giả đổi tên và chữ cái đầu; bản Drift ghi dòng cục bộ và xếp thao tác `update` vào outbox, offline-first, không gọi mạng) và `MembersNotifier.renameMe` (cập nhật lạc quan, hoàn lại khi lỗi). Lưu xong, thẻ hồ sơ ở Cài đặt đổi theo.
- **Email, vai trò, nhà cung cấp**: email lấy từ thành viên (hoặc tài khoản đăng nhập), nhãn vai trò theo vai trò thật (`roleName`), nhãn Google/Apple chỉ hiện khi có tài khoản đăng nhập. Không còn email cứng hay tên demo ở trang này.
- **Kiểm tên** (`data/profile/profile_name.dart`): rỗng/chỉ khoảng trắng hoặc quá 40 ký tự hiển thị thì ô viền `danger`, dòng lỗi "Vui lòng nhập tên hiển thị" (hoặc "Tên quá dài (tối đa 40 ký tự)"), avatar "?", Lưu bị khóa. Ô nhập vẫn chặn gõ quá 40 ký tự nên lỗi "quá dài" chỉ xảy ra với giá trị dán/đặt trực tiếp.
- **Ngôn ngữ**: ba nút Tiếng Việt / English / 日本語 đặt thẳng `languageChoiceProvider` (chung với Cài đặt › Ngôn ngữ), áp dụng ngay như prototype; "Hoàn tác" trả về lựa chọn ban đầu.
- **Múi giờ**: chọn mới (vẫn là ô chạm để xoay vòng bốn múi giờ) chỉ ghi khi Lưu vào `profileTzProvider` (lưu trên máy, `pref.viewerTz`); `viewerTzProvider` nay đọc từ đó nên đổi múi giờ ở Hồ sơ đổi giờ hiển thị ở khắp app (mặc định vẫn `Asia/Ho_Chi_Minh`).
- **Lưu** ghi thật rồi báo "Đã lưu hồ sơ"; nút chỉ bật khi có thay đổi hợp lệ chưa lưu. **Hoàn tác** bỏ thay đổi chưa lưu (tên, múi giờ, ngôn ngữ).
- ARB vi/en/ja: `authProfileSaved`, `authProfileNameEmpty`, `authProfileNameTooLong`; bỏ khóa `authProfileOwnerBadge` không còn dùng. Trang viết lại bằng token (avatar, ô nhập, nút), nên trần `Container` số cứng của `profile_page.dart` hạ về 0 (commit `test(fix)`).

## Không gộp / còn lại
- Thẻ so sánh giờ Tokyo (mục 5 của audit) và danh sách chọn múi giờ thật làm ở task sau, theo BACKLOG.
- `authDemoUserName` vẫn còn ở `choose_page.dart` (tên ở màn chọn cách bắt đầu), ngoài phạm vi task này.

## Ảnh chụp
Dựng bằng widget test ở 402×874 (chưa dùng simulator iPhone 17 Pro).

| Trạng thái | Sáng | Tối |
|---|---|---|
| Mặc định | ![](screenshots/profile-default-light.png) | ![](screenshots/profile-default-dark.png) |
| Đã sửa tên (Lưu bật) | ![](screenshots/profile-edited-light.png) | ![](screenshots/profile-edited-dark.png) |
| Tên rỗng (lỗi, Lưu khóa) | ![](screenshots/profile-error-light.png) | ![](screenshots/profile-error-dark.png) |

## Kiểm thử
- `app/test/profile/profile_data_test.dart` (kiểm tên, chữ cái đầu, ghi tên ở kho giả, `Member.copyWith`) và `profile_drift_test.dart` (kho Drift đổi tên và xếp outbox; không có người thì ném lỗi).
- `app/test/profile/profile_real_save_test.dart` (7 ca): mặc định lấy tên/email thật; sửa tên rồi Lưu thì thành viên và thẻ hồ sơ ở Cài đặt đổi theo; tên rỗng/khoảng trắng hiện lỗi, avatar "?", Lưu khóa; Hoàn tác khôi phục tên, ngôn ngữ, múi giờ; đổi ngôn ngữ ở Hồ sơ đổi ngôn ngữ app; Lưu ghi `viewerTzProvider`; chữ 200% không tràn và nút ≥ 44.
