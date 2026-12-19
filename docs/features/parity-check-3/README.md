# Kiểm các mục "cần kiểm lại" của parity-audit-2

> Nhánh: `docs/parity-check-3` · Ngày: 2026-12-14 · PR: Q135 · Gói: WP-19 · **Chỉ ghi nhận, không sửa `app/lib`.** Tech Lead chuyển các mục "cần làm" thành task riêng. Nối tiếp `docs/features/parity-audit-2/README.md` (Q128), các mục 5, 10 và trạng thái `error` của Hồ sơ.

## Cách làm
- **Mã**: đọc `profile_page.dart` và `ws_settings_page.dart`, đối chiếu với `auth-profile.html`.
- **Ảnh app**: chạy `BestNoteApp` thật bằng widget test ở 402×874 (x2), vai trò chủ sở hữu, `viewerTzProvider` đặt `Asia/Tokyo` (khác múi giờ mặc định `Asia/Ho_Chi_Minh`) cho phần (a) và (c); ảnh Cài đặt không gian lấy lại từ `docs/features/ws-settings-header-card/screenshots` (cùng nguồn dựng). Ảnh prototype: Chrome không đầu, `auth-profile.html` mặc định và `?state=error`.
- **Giới hạn**: không phải simulator iPhone 17 Pro; phông thử nghiệm chỉ có Roboto nên chữ Nhật hiện ô vuông (không phải lỗi app).

## Kết luận
| Mục | Câu hỏi | Kết luận | Mức đề xuất |
|---|---|---|---|
| (a) mục 5 | Thẻ so sánh giờ ở Hồ sơ có hiện khi múi giờ khác múi giờ máy, hay chưa làm? | **Không có, cần làm.** Thẻ không phụ thuộc việc có khác múi giờ máy hay không. Ở prototype nó luôn hiện, so múi giờ đang chọn với Tokyo (giờ hai nơi và "Tokyo hơn N giờ"). App không có thẻ này ở bất kỳ trạng thái nào. | Should |
| (b) mục 10 | Hàng "Liên kết mời" mờ là do vai trò hay chưa làm? | **Chưa làm, không do vai trò.** Hàng được cố ý đặt `disabled: true`: mờ (độ đục .6) và bấm chỉ hiện "Màn này sẽ có ở bước sau". Vai trò chỉ quyết định hàng có hiện hay không (`if (canEdit)`). Màn đích đã có: `/settings/members/invite` (`InviteLinkPage`). Hàng "Xuất dữ liệu" bên dưới cùng tình trạng, màn đích `/settings/export` đã có. | Should (nối hai hàng tới màn có sẵn) |
| (c) `error` | Trạng thái lỗi của Hồ sơ có hiện được không? | **Không.** Prototype `?state=error` đặt tên rỗng thì hiện "Vui lòng nhập tên hiển thị", viền đỏ, avatar "?" và rung ô khi Lưu. App không kiểm tên (chỉ giới hạn 40 ký tự): tên rỗng vẫn cho Lưu, không có thông báo. | Should (kiểm tên) |

## Chi tiết

### (a) Thẻ so sánh giờ
- Prototype: dưới ô múi giờ có hàng `pf-clocks`: "Hà Nội 02:38 → 東京 04:38 · Tokyo hơn 2 giờ"; đổi múi giờ thì giờ và chênh lệch đổi theo (`clocks()` trong `auth-profile.html`).
- App (`features/auth/profile_page.dart`): ô múi giờ là một hàng chạm để **xoay vòng** 4 giá trị cố định (`_tz = (_tz + 1) % _tzs.length`), không phải danh sách chọn; không đọc `viewerTzProvider`; không có hàng giờ. Với `viewerTzProvider = Asia/Tokyo` ô vẫn hiện "Hà Nội" mặc định (ảnh `app-profile-tokyo-*`); sau một lần chạm chỉ đổi chữ sang Tokyo, không có thẻ giờ (ảnh `app-profile-tz-changed-*`).
- Cần làm: thêm thẻ giờ + chênh lệch với Tokyo và chuyển ô múi giờ thành danh sách chọn gắn với múi giờ người xem thật.

### (b) Hàng "Liên kết mời" mờ
- `features/workspace_admin/ws_settings_page.dart`: `if (canEdit) row('invite-links', …, disabled: true)` và `row('export', …, disabled: true)`; `disabled` làm `Opacity(.6)` và đổi `onTap` thành thông báo `wsAdminSoon`.
- Ảnh: chủ sở hữu (hai hàng mờ, hàng "Vai trò và quyền" bình thường), người chỉnh sửa (không có hàng "Liên kết mời", "Xuất dữ liệu" vẫn mờ). Hàng mờ ở cả hai vai trò nên không phải do vai trò.
- Cần làm: nối `invite-links` tới `/settings/members/invite` (chỉ vai trò sửa được) và `export` tới `/settings/export`, bỏ `disabled`.

### (c) Trạng thái lỗi của Hồ sơ
- Prototype: `validate()` bắt tên rỗng (và quá 40 ký tự), hiện lỗi, tô viền, rung ô khi Lưu.
- App: `LengthLimitingTextInputFormatter(40)` chặn quá dài nhưng không có kiểm tên rỗng; ảnh `app-profile-empty-name-*` cho thấy "0/40", nút Lưu vẫn bật, tên tiêu đề vẫn "Quân Phạm", không thông báo.

## Phát hiện thêm (ngoài ba câu hỏi, cần Tech Lead xem)
Trang Hồ sơ hiện là **bản nháp cục bộ chưa nối dữ liệu**, phát hiện khi đọc mã cho (a) và (c):
- Nút **Lưu** có `onTap: _dirty ? () {} : null`: bật khi có thay đổi nhưng không làm gì. Theo định nghĩa mức ở audit ("nút trông có mà không làm gì") đây là **Must**.
- Tên, email, avatar và tiêu đề lấy từ chuỗi demo (`authDemoUserName`, `'quan@example.com'`), không phải hồ sơ người dùng.
- Ô **Ngôn ngữ** ghi "Cùng một giá trị với Cài đặt › Ngôn ngữ" nhưng chỉ đổi biến cục bộ `_lang`, không đổi ngôn ngữ app.
Đề xuất: một task nối Hồ sơ với dữ liệu hồ sơ thật (tên, múi giờ, ngôn ngữ dùng chung với Cài đặt, lưu thật), gộp (a) và (c) vào; nên xếp sau khi có kho hồ sơ.

## Ảnh
| Ảnh | Sáng | Tối |
|---|---|---|
| Hồ sơ: prototype mặc định | ![](screenshots/proto-profile-light.jpg) | ![](screenshots/proto-profile-dark.jpg) |
| Hồ sơ: app với `viewerTzProvider` = Tokyo | ![](screenshots/app-profile-tokyo-light.png) | ![](screenshots/app-profile-tokyo-dark.png) |
| Hồ sơ: app sau khi chạm ô múi giờ | ![](screenshots/app-profile-tz-changed-light.png) | ![](screenshots/app-profile-tz-changed-dark.png) |
| Hồ sơ: prototype `?state=error` | ![](screenshots/proto-profile-error-light.jpg) | ![](screenshots/proto-profile-error-dark.jpg) |
| Hồ sơ: app, tên rỗng | ![](screenshots/app-profile-empty-name-light.png) | ![](screenshots/app-profile-empty-name-dark.png) |
| Cài đặt không gian: app, chủ sở hữu | ![](screenshots/app-wssettings-owner-light.png) | ![](screenshots/app-wssettings-owner-dark.png) |
| Cài đặt không gian: app, người chỉnh sửa | ![](screenshots/app-wssettings-member-light.png) | |

## Kiểm thử
Chỉ thêm tài liệu và ảnh; không đổi `app/lib` (`git diff origin/staging -- app/lib` rỗng).
