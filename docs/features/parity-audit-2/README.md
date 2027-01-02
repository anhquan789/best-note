# Đối chiếu prototype và app, đợt 2 (5 nhóm màn: đăng nhập, không gian, thông báo/đồng bộ, chia sẻ, gói)

> Nhánh: `docs/parity-audit-2` · Ngày: 2026-12-13 · PR: Q128 · Gói: WP-19 · **Chỉ ghi nhận, không sửa `app/lib`.** Tech Lead chuyển các mục Must/Should thành task riêng. Nối tiếp `docs/features/parity-audit-1/README.md` (Q115).

## Phạm vi và cách làm
Mỗi nhóm trong BACKLOG lấy **2 màn dùng nhiều nhất** (10 màn), mỗi màn một cặp ảnh sáng và tối: prototype cạnh app.
- **Prototype**: mở `design/prototype/screens/<...>.html?raw=1&embed=1&theme=light|dark` trong Chrome không đầu, đặt trong khung 402×874; lưu `proto-<màn>-<light|dark>.jpg`.
- **App**: chạy `BestNoteApp` thật (router, theme như app) bằng widget test ở 402×874 (x2), vai trò chủ sở hữu, dữ liệu giả có sẵn, rồi chụp lớp dựng; lưu `app-<màn>-<light|dark>.png`. Riêng "Chia sẻ ghi chú" là bảng dưới nên dựng `ShareNoteSheet` trực tiếp.
- **Giới hạn**: (1) không phải simulator iPhone 17 Pro; (2) phông thử nghiệm chỉ có Roboto nên chữ Nhật hiện ô vuông và chữ đơn cách (mono) của liên kết chia sẻ hiện thành thanh đen trong ảnh app, đó không phải lỗi app; (3) dữ liệu giả của app khác dữ liệu minh họa của prototype (ví dụ số thay đổi chờ gửi), nên chỗ lệch do dữ liệu được ghi riêng; (4) chỉ chụp trạng thái mặc định, các trạng thái khác của prototype liệt kê ở mục "Trạng thái" bên dưới và **chưa chụp**.

Mức: **Must** = thiếu chức năng cốt lõi hoặc nút trông có mà không làm gì; **Should** = lệch bố cục/chức năng phụ rõ rệt; **Could** = khác nhỏ hoặc prototype chưa chốt; **khớp** = giống.

## Bảng khác biệt
| # | Màn | Chỗ lệch | Mức | Prototype | Mã app |
|---|---|---|---|---|---|
| 1 | Đăng nhập | Nút Google/Apple, lời giải thích, điều khoản khớp. App để dòng "Chính sách quyền riêng tư" xuống dòng ngay sau "Điều khoản và" (nối liền câu), prototype tách thành dòng riêng ở giữa | Could | `01-onboarding-auth/auth-login.html` | `features/auth/login_page.dart` |
| 2 | Đăng nhập | Khung "GIẢ LẬP (CHỈ PROTOTYPE)" chỉ có ở prototype (công cụ thử), app không cần | khớp (cố ý) | cùng trên | cùng trên |
| 3 | Chọn cách bắt đầu | Thẻ "Tạo không gian làm việc", thẻ "Tôi có lời mời" (ô dán + nút), "Để sau" và dòng chú thích khớp về nội dung và thứ tự; app dùng khoảng cách hơi chật hơn và thu gọn mô tả "Dán liên kết mời…" còn một dòng | Could | `01-onboarding-auth/auth-welcome-choice.html` | `features/auth/choose_page.dart` |
| 4 | Hồ sơ | Avatar, tên, nhãn "Chủ sở hữu" và "Google", tên hiển thị, email khóa, ngôn ngữ, múi giờ, thanh "Hoàn tác / Lưu" khớp | khớp | `01-onboarding-auth/auth-profile.html` | `features/auth/profile_page.dart` |
| 5 | Hồ sơ | Prototype có thẻ so sánh giờ "Hà Nội 19:39 → Tokyo 21:39 · Tokyo hơn 2 giờ" dưới múi giờ; ở ảnh app (múi giờ hồ sơ trùng múi giờ máy) thẻ này không hiện. Chưa rõ app chỉ ẩn khi trùng hay chưa làm, cần kiểm lại trước khi coi là thiếu | Could | cùng trên | cùng trên |
| 6 | Hồ sơ | App có mũi tên quay lại ở thanh tiêu đề (màn đẩy lên); prototype không có | Could | cùng trên | cùng trên |
| 7 | Thành viên | Thanh phân bố vai trò, chip lọc theo vai trò, mục "Đang chờ phản hồi" và "Thành viên · 6", nút nổi "Mời" khớp. App thêm mũi tên quay lại; ô tìm của app có viền, prototype nền phẳng | Could | `02-workspace-members/ws-members.html` | `features/members/members_page.dart` |
| 8 | Thành viên | Dòng lời mời đang chờ: prototype hiện email, "Gửi 2 giờ trước" và nhãn vai trò cùng hàng; app co chữ phụ nhỏ hơn và rút gọn email dài "…" sớm hơn | Could | cùng trên | cùng trên |
| 9 | Cài đặt không gian | **Thẻ đầu trang**: prototype có thẻ lớn (avatar "S", tên "Studio Hoa Mai", "6 thành viên", nhãn "Chủ sở hữu") chứa luôn ô tên và bảng màu; app dùng một ô chuyển không gian ở trên rồi ô tên và bảng màu rời nhau, không có nhãn vai trò và số thành viên ở đầu | Should | `02-workspace-members/ws-settings.html` | `features/workspace_admin/ws_settings_page.dart` |
| 10 | Cài đặt không gian | Nút "Hủy / Lưu thay đổi" nằm ngay dưới bảng màu ở app, prototype đặt cuối form; hàng "Liên kết mời" của app trông mờ hơn hai hàng cùng nhóm (chưa rõ do trạng thái hay kiểu hiển thị, cần kiểm) | Could | cùng trên | cùng trên |
| 11 | Cài đặt không gian | Nhóm "Mọi người" và "Dữ liệu" khớp về hàng và thứ tự; app thêm nhóm "Quyền sở hữu" (chuyển quyền, xóa không gian) ở cuối, có ở prototype ở màn riêng | Could | cùng trên | cùng trên |
| 12 | Thông báo | **Chip lọc "Tất cả / Chưa đọc · N"** có ở prototype, app không có | Should | `08-notifications-sync/notif-list.html` | `features/notifications/notifications_page.dart` |
| 13 | Thông báo | **Dạng dòng**: prototype có avatar người gửi kèm biểu tượng loại ở góc, nhãn "Mới" và chấm chưa đọc, gom nhóm trong thẻ bo góc theo "Hôm nay / Trước đó"; app dùng biểu tượng loại phẳng, giờ ở bên phải, dòng chưa đọc tô nền xanh đặc cả bề ngang (rõ hơn trong chế độ tối) | Should | cùng trên | cùng trên |
| 14 | Thông báo | Thanh trên: prototype có dấu ✓ (đánh dấu đã đọc) và biểu tượng cài đặt; app có ✓ và mũi tên quay lại, không có nút vào cài đặt thông báo | Could | cùng trên | cùng trên |
| 15 | Thông báo | App hiện khung "Thông báo đẩy đang tắt trên máy" kèm nút "Cách bật" ở mặc định (do dữ liệu giả để quyền bị từ chối); prototype chỉ hiện ở trạng thái `denied`. Không phải lệch bố cục | khớp (do dữ liệu) | cùng trên | cùng trên |
| 16 | Trung tâm đồng bộ | Vòng trạng thái, câu mô tả, nút hành động, "Thay đổi đang chờ" khớp về khung. Prototype minh họa "5 thay đổi chờ gửi" với danh sách; app ở dữ liệu giả hiện "Đã đồng bộ" (trạng thái khác nhau do dữ liệu, không phải lỗi) | khớp (do dữ liệu) | `08-notifications-sync/sync-status.html` | `features/sync/sync_status_page.dart` |
| 17 | Trung tâm đồng bộ | App thêm nhóm "Cần xem" (Hàng đợi chưa đồng bộ, Xung đột cần gộp, Thay đổi bị từ chối, mỗi hàng có số) ở dưới; prototype dẫn tới các màn này từ mục khác | Could | cùng trên | cùng trên |
| 18 | Chia sẻ ghi chú | Thẻ ghi chú: prototype có dòng phụ "Họp hằng tuần · Linh Trần sửa 14:20", app chỉ có tiêu đề | Could | `10-share-links/share-note.html` | `core/widgets/share_note_sheet.dart` |
| 19 | Chia sẻ ghi chú | "Ai có thể mở": hai lựa chọn, mô tả và thẻ "Liên kết không cấp thêm quyền" với ba lựa chọn vai trò khớp; app dùng mô tả ngắn hơn ("Mỗi người mở với đúng vai trò của mình") và không có dòng "Đổi vai trò ở Thành viên >" trong ảnh | Could | cùng trên | cùng trên |
| 20 | Chia sẻ ghi chú | Phần "Liên kết", nút "Sao chép liên kết" và "Gửi…" cùng có; ảnh app hiện thanh đen thay chữ mono (giới hạn phông thử nghiệm, không phải lỗi) | khớp | cùng trên | cùng trên |
| 21 | Gói hiện tại | Prototype: banner vàng "Chờ G1", thẻ gói hiện tại có nền chuyển sắc xanh, huy hiệu vương miện. App: banner xanh thông tin, thẻ phẳng nền xanh nhạt không có huy hiệu | Could | `09-settings-plans/plan-current.html` | `features/plans/plan_current_page.dart` |
| 22 | Gói hiện tại | Giới hạn gói: prototype gộp Thành viên và Dung lượng trong **một thẻ** kèm dòng lịch sử phiên bản; app tách **ba thẻ** (thêm "Không gian làm việc 2 / 3") và để lịch sử ở dòng chữ nhỏ dưới. App thêm hàng "Quản lý đăng ký" | Could | cùng trên | cùng trên |
| 23 | Nâng cấp gói | **Công tắc "Theo tháng / Theo năm −17%"** và công tắc "Thẻ / Bảng so sánh" ở prototype; app chỉ có bảng so sánh, không có chuyển chu kỳ | Should (liên quan G1: giá chưa chốt) | `09-settings-plans/plan-upgrade.html` | `features/plans/plan_upgrade_page.dart` |
| 24 | Nâng cấp gói | Prototype hiện giá "99.000 đ/tháng" và chân dính "Team · hằng tháng … [Tiếp tục]"; app ghi "Giá chưa công bố" và nút "Chọn gói Team" đúng với quyết định chờ G1, nên đây là khác biệt có chủ đích | Could (chờ G1) | cùng trên | cùng trên |

## Ảnh (cặp prototype / app)
Tên tệp trong `screenshots/`: `proto-<màn>-<light|dark>.jpg` và `app-<màn>-<light|dark>.png`.

| Màn | Prototype sáng | App sáng | Prototype tối | App tối |
|---|---|---|---|---|
| Đăng nhập (`login`) | ![](screenshots/proto-login-light.jpg) | ![](screenshots/app-login-light.png) | ![](screenshots/proto-login-dark.jpg) | ![](screenshots/app-login-dark.png) |
| Chọn cách bắt đầu (`choose`) | ![](screenshots/proto-choose-light.jpg) | ![](screenshots/app-choose-light.png) | ![](screenshots/proto-choose-dark.jpg) | ![](screenshots/app-choose-dark.png) |
| Hồ sơ (`profile`) | ![](screenshots/proto-profile-light.jpg) | ![](screenshots/app-profile-light.png) | ![](screenshots/proto-profile-dark.jpg) | ![](screenshots/app-profile-dark.png) |
| Thành viên (`members`) | ![](screenshots/proto-members-light.jpg) | ![](screenshots/app-members-light.png) | ![](screenshots/proto-members-dark.jpg) | ![](screenshots/app-members-dark.png) |
| Cài đặt không gian (`wssettings`) | ![](screenshots/proto-wssettings-light.jpg) | ![](screenshots/app-wssettings-light.png) | ![](screenshots/proto-wssettings-dark.jpg) | ![](screenshots/app-wssettings-dark.png) |
| Thông báo (`notiflist`) | ![](screenshots/proto-notiflist-light.jpg) | ![](screenshots/app-notiflist-light.png) | ![](screenshots/proto-notiflist-dark.jpg) | ![](screenshots/app-notiflist-dark.png) |
| Trung tâm đồng bộ (`syncstatus`) | ![](screenshots/proto-syncstatus-light.jpg) | ![](screenshots/app-syncstatus-light.png) | ![](screenshots/proto-syncstatus-dark.jpg) | ![](screenshots/app-syncstatus-dark.png) |
| Chia sẻ ghi chú (`sharenote`) | ![](screenshots/proto-sharenote-light.jpg) | ![](screenshots/app-sharenote-light.png) | ![](screenshots/proto-sharenote-dark.jpg) | ![](screenshots/app-sharenote-dark.png) |
| Gói hiện tại (`plancurrent`) | ![](screenshots/proto-plancurrent-light.jpg) | ![](screenshots/app-plancurrent-light.png) | ![](screenshots/proto-plancurrent-dark.jpg) | ![](screenshots/app-plancurrent-dark.png) |
| Nâng cấp gói (`planupgrade`) | ![](screenshots/proto-planupgrade-light.jpg) | ![](screenshots/app-planupgrade-light.png) | ![](screenshots/proto-planupgrade-dark.jpg) | ![](screenshots/app-planupgrade-dark.png) |

## Trạng thái rỗng / lỗi / đang tải
Các trạng thái prototype có (đọc từ mã trong `design/prototype/screens/...`), **chưa chụp ảnh đợt này**; cột app ghi nơi mã app có xử lý tương ứng (chỉ dò theo từ khóa trong mã, chưa mở thử):

| Màn | Trạng thái của prototype | Mã app tương ứng |
|---|---|---|
| Đăng nhập | `denied` (từ chối quyền), `error` | `login_page.dart` có xử lý lỗi/từ chối |
| Chọn cách bắt đầu | `invited` (có lời mời) | `choose_page.dart` có nhánh lời mời |
| Hồ sơ | `error`, `other` | không thấy từ khóa lỗi trong `profile_page.dart`; cần kiểm |
| Thành viên | `empty` | `members_page.dart` có trạng thái rỗng |
| Thông báo | `denied` | khung "Thông báo đẩy đang tắt" đã thấy trong ảnh |
| Chia sẻ ghi chú | `noaccess`, `trash`, `nolink` | `share_note_sheet.dart` có các nhánh này |
| Gói hiện tại | `over` (vượt giới hạn) | `plan_current_page.dart` có nhánh vượt giới hạn |

## Tổng hợp cho Tech Lead (chỉ gợi ý, không tự chuyển thành task)
- **Must**: không có. Không thấy màn nào thiếu chức năng cốt lõi hay nút trông có mà không làm gì trong 10 màn đã chụp.
- **Should**:
  - (12) chip lọc "Tất cả / Chưa đọc" của Thông báo.
  - (13) dạng dòng thông báo theo prototype (avatar người gửi kèm biểu tượng loại, nhãn "Mới", gom nhóm trong thẻ), và giảm độ đậm của nền dòng chưa đọc.
  - (9) thẻ đầu trang của Cài đặt không gian (avatar, tên, số thành viên, nhãn vai trò).
  - (23) công tắc chu kỳ thanh toán và công tắc Thẻ/Bảng so sánh ở Nâng cấp gói, chỉ nên làm sau khi chốt G1 (giá).
- **Cần kiểm lại trước khi giao** (không đủ chắc từ ảnh): (5) thẻ so sánh giờ ở Hồ sơ có hiện khi múi giờ khác múi giờ máy hay chưa làm; (10) hàng "Liên kết mời" mờ ở Cài đặt không gian; trạng thái `error` của Hồ sơ.
- **Could**: còn lại, gồm mũi tên quay lại (có ở app, không có ở prototype) lặp lại ở nhiều màn đẩy lên (6, 7, 14); khoảng cách và độ dài mô tả (3, 8, 19); hai khác biệt cố ý theo G1 (24).

## Kiểm thử
Chỉ thêm tài liệu và ảnh; không đổi `app/lib` (`git diff origin/staging -- app/lib` rỗng). Ảnh app dựng lại được bằng cách chạy `BestNoteApp` ở 402×874 (x2) với `currentRoleProvider` là chủ sở hữu, phiên đã đăng nhập (trừ màn đăng nhập) và `routerProvider.go(<đường dẫn>)` đến: `/login`, `/choose`, `/settings/profile`, `/settings/members`, `/settings/workspace`, `/notifications`, `/notes/sync`, `/settings/plan`, `/settings/plan/upgrade`; bảng chia sẻ dựng từ `ShareNoteSheet(noteId: 'n1')` với `FakeShareRepository`. Ảnh prototype chụp bằng Chrome không đầu như mô tả ở trên.
