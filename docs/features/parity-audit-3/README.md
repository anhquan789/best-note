# Đối chiếu prototype và app, đợt 3 (soạn thảo cộng tác, lịch gắn ghi chú, Google Calendar, cài đặt mở rộng)

> Nhánh: `docs/parity-audit-3` · Ngày: 2026-12-14 · PR: Q136 · Gói: WP-19 · **Chỉ ghi nhận, không sửa `app/lib`.** Tech Lead chuyển các mục Must/Should thành task riêng. Nối tiếp `docs/features/parity-audit-1/README.md` (Q115) và `docs/features/parity-audit-2/README.md` (Q128); không làm lại các màn đã audit ở hai đợt đó.

## Phạm vi và cách làm
Mỗi nhóm trong BACKLOG lấy các màn dùng nhiều nhất (10 màn): `04-editor-collab` (danh sách bình luận, lịch sử phiên bản), `06-calendar-notes` (ghi chú hằng ngày, họp và ghi chú), `07-google-calendar` (kết nối, lớp Google), `12-settings-more` (tài khoản, khóa app, lịch, đồng bộ). Cách dựng như parity-audit-2:
- **Prototype**: `screens/<...>.html?raw=1&embed=1&theme=light|dark` trong Chrome không đầu, khung 402×874; `proto-<màn>-<light|dark>.jpg`.
- **App**: `BestNoteApp` thật bằng widget test 402×874 (x2), vai trò chủ sở hữu, đồng hồ cố định 26/10/2026 10:40, dữ liệu giả có sẵn (riêng danh sách bình luận thêm hai luồng mẫu, riêng Tài khoản đặt người dùng Google); `app-<màn>-<light|dark>.png`.
- **Giới hạn**: không phải simulator iPhone 17 Pro; phông thử nghiệm chỉ có Roboto nên chữ Nhật hiện ô vuông (không phải lỗi app); dữ liệu giả của app khác dữ liệu minh họa của prototype (số lượng, người, ngày) nên chỗ lệch do dữ liệu ghi riêng; chỉ chụp trạng thái mặc định (trạng thái khác liệt kê ở mục "Trạng thái", chưa chụp).

Mức: **Must** = thiếu chức năng cốt lõi hoặc nút trông có mà không làm gì; **Should** = lệch bố cục/chức năng phụ rõ rệt; **Could** = khác nhỏ hoặc do dữ liệu; **khớp** = giống.

## Bảng khác biệt
| # | Màn | Chỗ lệch | Mức | Prototype | Mã app |
|---|---|---|---|---|---|
| 1 | Danh sách bình luận | Bộ chuyển "Đang mở · 5 / Đã xử lý · 1" có **số đếm** và thêm bộ lọc "Tôi đã viết", "@ Nhắc tôi", "Mất neo"; app gộp "Đang mở / Đã xử lý / Tất cả" thành ba chip không số, không có ba bộ lọc còn lại | Should | `04-editor-collab/cmt-list.html` | `features/comments/comments_list_page.dart` |
| 2 | Danh sách bình luận | Thẻ luồng: prototype có trích dẫn đầu thẻ, chồng avatar người tham gia, "N bình luận · thời gian", nhãn "Mất neo" và gạch ngang đoạn đã xóa, mũi tên mở rộng; app hiện trích dẫn thành dải riêng rồi thẻ chỉ có tên, giờ, nội dung và "Chưa có trả lời" (một phần do dữ liệu mẫu chỉ có một bình luận mỗi luồng) | Should | cùng trên | `features/comments/comments_widgets.dart` |
| 3 | Danh sách bình luận | Prototype có nút "⋮" ở thanh tiêu đề; app không có, nhưng có nút "Thêm bình luận" cố định ở dưới (prototype tạo bình luận từ đoạn chữ trong ghi chú) | Could | cùng trên | `features/comments/comments_list_page.dart` |
| 4 | Lịch sử phiên bản | **Dạng dòng thời gian**: prototype gom theo ngày ("Hôm nay · 25/10"), mỗi bản là thẻ trên trục có chấm, kèm avatar người sửa, bộ đếm thêm/xóa (+99), nhãn "Bản hiện tại", biểu tượng sao cho bản đặt tên, nút "⋮"; app là một thẻ liệt kê phẳng (giờ, người sửa, tóm tắt) có mũi tên, không avatar, không bộ đếm, không nhóm ngày | Should | `04-editor-collab/ver-list.html` | `features/editor/note_versions_page.dart` |
| 5 | Lịch sử phiên bản | Prototype có ghi chú giải thích "Phiên bản được lưu tự động…" và chip lọc "Tất cả / Bản đặt tên"; app không có hai thứ này | Should | cùng trên | cùng trên |
| 6 | Lịch sử phiên bản | Lối vào so sánh và phát lại: prototype là hai biểu tượng ở thanh trên (▷, so sánh); app là hai nút to "So sánh" và "Dòng thời gian" dưới thanh tiêu đề (cùng chức năng) | Could | cùng trên | cùng trên |
| 7 | Ghi chú hằng ngày | **Không so được trực tiếp**: ảnh app là `/calendar/date/26-10` (lịch ngày: dải tuần, "Ghi chú hằng ngày" chỉ là một ô "Chưa có — chạm để viết", việc đến hạn, sự kiện), còn prototype `day-daily.html` là màn soạn ghi chú hằng ngày (banner "Một ghi chú chung cho cả không gian", nội dung, "Chèn mẫu theo ngày", vuốt ngang đổi ngày, "Việc từ ghi chú này"). Không thấy trong `app_router.dart` đường dẫn riêng cho màn này; cần kiểm lại xem ô "chạm để viết" mở màn nào | Should (cần kiểm lại) | `06-calendar-notes/day-daily.html` | `features/calendar/calendar_date_page.dart` |
| 8 | Họp và ghi chú | Dải tuần, chip lọc có số ("Tất cả", "Có ghi chú", "Chưa có ghi chú") và nhóm theo ngày khớp. Prototype thêm dòng "Quyết định: …", chip "1 việc mở" và avatar người dự trên thẻ họp; app chỉ có "Chưa ghi" và nút "Ghi nhanh" (dữ liệu giả chưa có ghi chú cuộc họp nên chưa thấy các phần này; chưa rõ app có hay chưa) | Could (cần kiểm lại) | `06-calendar-notes/meet-marks.html` | `features/editor/meeting_mode_page.dart`, `features/calendar` (họp) |
| 9 | Kết nối Lịch Google | Prototype là luồng có hình minh họa (G → app, nhãn "Chỉ đọc"), chấm tiến độ, danh sách ba bước có bước hiện tại tô sáng, nút "Tiếp tục tới Google" và "Để sau"; app là trang tĩnh: chú thích một dòng, tiêu đề, danh sách ba bước (không tô bước hiện tại), hộp "App sẽ" và "App sẽ không"; thiếu hình minh họa và chấm tiến độ | Could | `07-google-calendar/gcal-connect.html` | `features/gcal/gcal_page.dart` |
| 10 | Lớp Lịch Google | Ảnh app ở trạng thái **chưa kết nối** ("Chưa kết nối Lịch Google" kèm nút kết nối) còn prototype là trạng thái **đã kết nối** (lưới tháng, công tắc "Lịch Google", sự kiện Google viền đứt "Chỉ mình bạn"). Không so được bố cục; trạng thái đã kết nối của app **chưa chụp** (cần đặt `gcal` đã kết nối trong dữ liệu giả) | Could (cần kiểm lại) | `07-google-calendar/gcal-overlay.html` | `features/gcal/gcal_overlay_page.dart` |
| 11 | Tài khoản | **Thẻ hồ sơ và "Sức khỏe tài khoản"**: prototype có thẻ nền chuyển sắc (avatar, chấm trạng thái, tên, email, nhãn "Chủ sở hữu" và không gian, nút "Sửa hồ sơ") rồi khối "Sức khỏe tài khoản 1/4 · Còn 3 việc nhỏ" (email xác minh, khóa app, kiểm tra thiết bị, rà quyền riêng tư); app chỉ có thẻ tên/email/"Đăng nhập bằng Google" và một ghi chú về mật khẩu. Mã app ghi rõ `TODO: sức khỏe tài khoản, phiên đăng nhập, liên kết thêm nhà cung cấp, xóa tài khoản` | Should | `12-settings-more/set-account.html` | `features/settings/account_page.dart` |
| 12 | Tài khoản | Tên màn: prototype "Tài khoản", app "Tài khoản và đăng nhập"; app có mũi tên quay lại | Could | cùng trên | cùng trên |
| 13 | Khóa ứng dụng | Prototype ở trạng thái tắt là màn giới thiệu: hình ổ khóa, "Khóa app bằng mã 6 số", ba ý lợi ích, hộp "Hãy biết giới hạn", nút "Tạo mã 6 số" và "Để sau". App ở trạng thái tắt là thẻ công tắc "Khóa ứng dụng" rồi hộp giới hạn (bốn ý, ngắn hơn); không có hình minh họa, ba ý lợi ích và nút "Tạo mã 6 số" (bật công tắc mới vào bước tạo mã, chưa chụp) | Could (cần kiểm lại luồng tạo mã) | `12-settings-more/set-applock.html` | `features/settings/app_lock_page.dart` |
| 14 | Cài đặt lịch | **"Kiểu xem mặc định"**: prototype có bốn ô chọn Tháng / Tuần / Ngày / Danh sách và chip "Tài khoản" (phạm vi cài đặt); app không có cài đặt này (chỉ "Thời lượng mặc định" và "Hiện số tuần"). Prototype ở ảnh đang mờ (trạng thái `suspended`/đang tải) nên chưa thấy hết các mục còn lại | Should | `12-settings-more/set-calendar.html` | `features/settings/calendar_settings_page.dart` |
| 15 | Đồng bộ | Hai công tắc "Chỉ đồng bộ qua Wi-Fi" và "Tiết kiệm dữ liệu" cùng có; prototype hiện thêm chip phạm vi "Máy này" và thẻ "Trạng thái hiện tại · Đã đồng bộ lần cuối 14:32" (kèm công cụ giả lập mạng và hàng đợi, chỉ để thử trong prototype); app thêm nút "Tạm dừng 1 giờ", danh sách "Quy tắc đang áp dụng" và lối vào "Trung tâm đồng bộ" | Could | `12-settings-more/set-sync.html` | `features/settings/sync_settings_page.dart` |
| 16 | Đồng bộ | Prototype thanh tiêu đề có nút "⋮"; app có mũi tên quay lại, không có "⋮" | Could | cùng trên | cùng trên |

## Ảnh (cặp prototype / app)
Tên tệp trong `screenshots/`: `proto-<màn>-<light|dark>.jpg` và `app-<màn>-<light|dark>.png`.

| Màn | Prototype sáng | App sáng | Prototype tối | App tối |
|---|---|---|---|---|
| Danh sách bình luận (`cmtlist`) | ![](screenshots/proto-cmtlist-light.jpg) | ![](screenshots/app-cmtlist-light.png) | ![](screenshots/proto-cmtlist-dark.jpg) | ![](screenshots/app-cmtlist-dark.png) |
| Lịch sử phiên bản (`verlist`) | ![](screenshots/proto-verlist-light.jpg) | ![](screenshots/app-verlist-light.png) | ![](screenshots/proto-verlist-dark.jpg) | ![](screenshots/app-verlist-dark.png) |
| Ghi chú hằng ngày / lịch ngày (`daydaily`) | ![](screenshots/proto-daydaily-light.jpg) | ![](screenshots/app-daydaily-light.png) | ![](screenshots/proto-daydaily-dark.jpg) | ![](screenshots/app-daydaily-dark.png) |
| Họp và ghi chú (`meetmarks`) | ![](screenshots/proto-meetmarks-light.jpg) | ![](screenshots/app-meetmarks-light.png) | ![](screenshots/proto-meetmarks-dark.jpg) | ![](screenshots/app-meetmarks-dark.png) |
| Kết nối Lịch Google (`gcalconnect`) | ![](screenshots/proto-gcalconnect-light.jpg) | ![](screenshots/app-gcalconnect-light.png) | ![](screenshots/proto-gcalconnect-dark.jpg) | ![](screenshots/app-gcalconnect-dark.png) |
| Lớp Lịch Google (`gcaloverlay`) | ![](screenshots/proto-gcaloverlay-light.jpg) | ![](screenshots/app-gcaloverlay-light.png) | ![](screenshots/proto-gcaloverlay-dark.jpg) | ![](screenshots/app-gcaloverlay-dark.png) |
| Tài khoản (`setaccount`) | ![](screenshots/proto-setaccount-light.jpg) | ![](screenshots/app-setaccount-light.png) | ![](screenshots/proto-setaccount-dark.jpg) | ![](screenshots/app-setaccount-dark.png) |
| Khóa ứng dụng (`setapplock`) | ![](screenshots/proto-setapplock-light.jpg) | ![](screenshots/app-setapplock-light.png) | ![](screenshots/proto-setapplock-dark.jpg) | ![](screenshots/app-setapplock-dark.png) |
| Cài đặt lịch (`setcalendar`) | ![](screenshots/proto-setcalendar-light.jpg) | ![](screenshots/app-setcalendar-light.png) | ![](screenshots/proto-setcalendar-dark.jpg) | ![](screenshots/app-setcalendar-dark.png) |
| Đồng bộ (`setsync`) | ![](screenshots/proto-setsync-light.jpg) | ![](screenshots/app-setsync-light.png) | ![](screenshots/proto-setsync-dark.jpg) | ![](screenshots/app-setsync-dark.png) |

## Trạng thái rỗng / lỗi / đang tải
Trạng thái prototype có (dò theo từ khóa `state`/`st` trong mã prototype và các tệp `.js` dùng chung của thư mục, nên có thể dư vài giá trị của màn lân cận), **chưa chụp đợt này**:

| Màn | Trạng thái của prototype |
|---|---|
| Danh sách bình luận, Lịch sử phiên bản | mặc định, đang gõ, chỉ xem (`d`, `typing`, `view`) |
| Ghi chú hằng ngày, Họp và ghi chú | `empty` |
| Kết nối / lớp Lịch Google | chưa thấy tham số `state` riêng; còn có màn `gcal-error`, `gcal-disconnect` chưa đối chiếu |
| Tài khoản | `empty`, `single`, `alert`, `suspended` |
| Khóa ứng dụng | `set`, `confirm`, `wrong`, `forgot`, `locked`, `success`, `suspended` |
| Cài đặt lịch | `empty`, `suspended` |
| Đồng bộ | `offline`, `paused`, `sending`, `sent`, `wait`, `wifiwait`, `empty`, `suspended` |

## Tổng hợp cho Tech Lead (chỉ gợi ý, không tự chuyển thành task)
- **Must**: không có trong 10 màn đã chụp. Chưa kiểm luồng tạo mã khóa app (mục 13) và trạng thái đã kết nối của lớp Google (mục 10).
- **Should**:
  - (4, 5) dạng dòng thời gian của Lịch sử phiên bản (nhóm theo ngày, avatar, bộ đếm thêm/xóa, chip "Bản đặt tên", ghi chú giải thích).
  - (1, 2) bộ lọc và số đếm của Danh sách bình luận, thẻ luồng đầy đủ hơn (avatar, "Mất neo").
  - (11) thẻ hồ sơ và "Sức khỏe tài khoản" ở Tài khoản (mã đã ghi TODO).
  - (14) "Kiểu xem mặc định" ở Cài đặt lịch.
  - (7) màn ghi chú hằng ngày: cần kiểm lại xem có màn riêng chưa.
- **Cần kiểm lại / chụp thêm** (một task kiểm riêng như Q135): (7), (8), (10), (13).
- **Could**: còn lại (khác nhỏ, do dữ liệu mẫu, hoặc chi tiết trình bày).

## Kiểm thử
Chỉ thêm tài liệu và ảnh; không đổi `app/lib` (`git diff origin/staging -- app/lib` rỗng). Ảnh app dựng lại bằng `BestNoteApp` ở 402×874 (x2) với `currentRoleProvider` là chủ sở hữu, phiên đã đăng nhập, `clockProvider` cố định, đi tới: `/notes/edit/n1/comments`, `/notes/edit/n1/versions`, `/calendar/date/2026-10-26`, `/calendar/meetings`, `/settings/gcal`, `/calendar/google`, `/settings/account` (đặt `currentAccountProvider`), `/settings/applock`, `/settings/calendar`, `/settings/sync`.
