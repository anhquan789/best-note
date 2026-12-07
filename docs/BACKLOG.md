# BACKLOG — hàng đợi việc do Tech Lead giao (nguồn sự thật duy nhất)

Mục tiêu: hoàn thiện **mọi chức năng đã thiết kế trong `design/prototype/`** (trừ nhóm họp trực tiếp `11-live-meeting`, thuộc 1.1), chạy trên dữ liệu thật trong máy (offline-first), chờ Firebase ở phía sau các giao diện trừu tượng.

## 1. Cách giao tiếp (vòng lặp Tech Lead ↔ Dev)
- **Tech Lead (reviewer, cloud)** là người duy nhất sửa file này (tránh xung đột). Mỗi vòng: review PR, merge PR đạt, cập nhật mục "3. Hàng đợi hiện tại" và đánh dấu gói đã xong, qua PR `chore/backlog-<ngày>` do Tech Lead tự merge.
- **Dev (agent local)** mỗi lượt: (1) sửa theo comment review trên PR của mình; (2) nếu không còn PR cần sửa, lấy **task đầu tiên chưa làm** trong mục 3 (không tự chọn task khác, không làm trước thứ tự); (3) mở PR base `staging`, trong mô tả ghi `Gói: WP-xx` và danh sách mã `SCR-*` đã làm; (4) không sửa `docs/BACKLOG.md`.
- Phản hồi, câu hỏi, quyết định thiết kế: **comment trên PR** (hoặc issue có nhãn `tech-lead`). Dev gặp điểm mơ hồ thì chọn phương án an toàn, ghi quyết định vào mô tả PR rồi tiếp tục, không dừng chờ.
- Tech Lead được phép **tự sửa** lỗi nhỏ trên nhánh PR (commit `fix(review): ...`) hoặc yêu cầu sửa bằng comment; PR đạt và CI xanh thì merge ngay vào `staging` (merge commit, truyền head SHA). Không bao giờ merge vào `main`; PR release `staging → main` do chủ dự án duyệt.

## 2. Quy tắc cho mọi task
- Nhánh `feat/<tên>` cắt từ `origin/staging`; test trước (commit `test:` đỏ), rồi `feat:`, `refactor:`; coverage ≥90% dòng mới ở `app/lib/data/**` và `app/lib/core/utils/**`.
- Dựng đúng prototype `design/prototype/screens/<nhóm>/<màn>.html` (mọi trạng thái trong `states` của `manifest.js`); mọi giá trị giao diện từ token (CLAUDE.md, skill `theme-consistency`); không import chéo feature.
- Ghi mã `SCR-*` của màn vào chú thích đầu widget và vào `docs/features/<tên>/README.md` (công cụ `python3 tool/screen_coverage.py --todo` dựa vào đó để biết màn nào đã làm). README theo `_TEMPLATE.md` + ảnh sáng/tối ≤ 800 KB, chụp **đủ mọi trạng thái chính** (mặc định, rỗng, lỗi, ngoại tuyến nếu có).
- Một PR = một lát nhỏ (1–3 màn hoặc một khối logic), tối đa 2 PR mở cùng lúc. Lát lớn hơn thì tách và ghi trong mô tả PR phần còn lại.
- Chuỗi chữ giao diện đặt trong lớp `*Strings` của feature (để sau chuyển ARB ở WP-18); a11y: nhãn `Semantics`, vùng chạm ≥ 44, chạy ở cỡ chữ 200% không overflow.
- Việc cần Firebase (đăng nhập thật, Firestore, FCM, thanh toán, Google Calendar): làm giao diện + logic + giao diện trừu tượng + bản giả có test; bản release trả "chưa khả dụng" rõ ràng, không dùng bản giả âm thầm.

## 3. Hàng đợi hiện tại (làm từ trên xuống)
| # | Nhánh | Nội dung | Nghiệm thu |
|---|---|---|---|
| Q56 | `feat/i18n-rest` | WP-18 (lát 4, sau lát 3 đã xong ở #207; **đã xong đợt 1, #215: quản trị không gian, thành viên, sheet giao việc; đợt 2, #216: Tìm kiếm, Thùng rác, Thẻ, Thư mục; đợt 3, #218: chuyển quyền/xóa/rời không gian, trạng thái kết nối, luồng xin quyền thông báo, các lần họp**; còn lại: `attachments`, `auth`, `comments`, `editor`, `gcal`, `privacy`, `sync`, `workspace`, thanh điều hướng dưới, `repeat_text.dart` và chuỗi ở tầng `data/`): chuyển chuỗi mọi feature còn lại sang ARB vi/en/ja: `attachments`, `auth`, `comments`, `editor`, `folders`, `gcal`, `links`, `members`, `privacy`, `search`, `sync`, `tags`, `trash`, `workspace`, `workspace_admin`, cộng thanh điều hướng dưới và chuỗi hiển thị ở tầng `data/` (nhãn vai trò, lý do lỗi); gộp `repeat_text.dart` vào ARB | Test quét **toàn bộ** `app/lib/features/**` và `core/widgets/**` không còn chuỗi cứng (không còn ngoại lệ, trừ chuỗi lưu vào dữ liệu có nêu lý do); mọi khóa đủ vi/en/ja cùng tham số; đổi ngôn ngữ ở Cài đặt đổi chữ ở mọi tab chính; ảnh `ja` sáng/tối cho Trình soạn, Tìm kiếm, Đồng bộ |
| Q57 | `test/i18n-ja-all-routes` | WP-18 (kiểm cuối, sau Q56): rà toàn bộ route sau khi i18n xong | Một test duyệt mọi route trong `router` ở `ja` và `en`, cỡ chữ 200%, sáng/tối: không overflow, không còn chuỗi tiếng Việt lọt vào cây widget (so với ARB `vi`); danh sách route lấy từ `router`, không gõ tay; báo cáo các màn tràn trong PR |
| Q58 | `chore/perf-lazy-lists-rest` | WP-19 (lát 6, nối #209): các danh sách dài còn lại dựng lười: kết quả Tìm kiếm, Thùng rác, ghi chú theo Thư mục và Thẻ, danh sách Lịch (agenda), danh sách công việc | Mỗi màn có một bài đo trong `app/test/perf/` (5.000 mục, ngưỡng số dòng dựng và thời gian ghi trong PR, cùng kiểu `perf_budget_test.dart`); bố cục sáng/tối không đổi (golden hiện có vẫn qua); test cũ chuyển sang `scrollUntilVisible` giữ nguyên khẳng định (không đổi `findsOneWidget` thành chỉ cuộn tới); PR nêu rõ màn nào đã lazy từ trước |
| Q59 | `chore/font-size-ts-helper` | WP-19 (lát 7, nối #211): #211 chỉ dọn tham số `fontSize:`; còn khoảng 560 chỗ gọi `ts(màu, <số>)` (hàm `ts` ở `core/widgets/app_widgets.dart:8`) truyền cỡ chữ là số cứng, nhiều nhất ở `tags_page`, `folders_page`, `calendar_event_edit_page`, `calendar_date_page`, `templates_page`, `calendar_event_page`, `intro_page`, `workspace/create_page`. Đổi toàn bộ sang `AppTokens.t*` (thiếu giá trị thì thêm token ở cả CSS và Flutter, giữ nguyên giá trị); có thể làm theo từng thư mục feature, mỗi PR một lát | Mở rộng `features_no_magic_font_size_test.dart` bắt thêm số cứng ở tham số thứ hai của `ts(` (bộ dò có test dương/âm); test quét `features/**` và `core/widgets/**` xanh; golden và ảnh sáng/tối các màn đổi không lệch (giá trị token = số cũ); không đổi hành vi hay bố cục |
| Q60 | `test/sync-merge-no-loss` | WP-07 (kiểm an toàn, nối #213): vì tự gộp gửi lên không hỏi người dùng, cần chứng minh không mất chữ | Test ngẫu nhiên có hạt giống cố định (ít nhất 500 ca) cho `mergeThreeWay` và `ConflictResolver.tryAutoMerge`: sinh bản gốc, bản máy và bản máy chủ từ các phép sửa, xóa, thêm, đổi thứ tự khối; khẳng định (1) mọi khối chỉ một bên sửa hoặc thêm đều còn trong kết quả, (2) khối một bên xóa một bên sửa luôn được giữ, (3) chỉ tự gộp khi `conflictCount == 0`, (4) gộp hai lần cho cùng kết quả (idempotent); ca nào thất bại in hạt giống để dựng lại; nếu phát hiện lỗi thì sửa ở cùng PR và nêu trong mô tả |

## 4. Gói công việc (thứ tự ưu tiên; Tech Lead đưa dần vào mục 3)
Trạng thái: `[ ]` chưa, `[~]` đang làm, `[x]` xong (Tech Lead đánh dấu sau khi merge). Mã `SCR-*` lấy từ `design/prototype/assets/js/manifest.js`.

### Pha A — Phát hành 0.1 an toàn
- [x] **WP-00** Q1–Q6 xong (#106, #108, #109, #110, #112, #114); blocker release v0.1.0 đã gỡ, `legacy` import chéo đã rỗng.

### Pha B — Ghi chú hoàn chỉnh (R1, R4)
- [x] **WP-01** (xong, #115) Menu hành động, ghi nhanh, ghim/gần đây: `SCR-NOTE-ACTIONS`, `SCR-NOTE-QUICK`, `SCR-NOTE-PINNED`
- [~] **WP-02** (xong `SCR-NOTE-ATTACH`, `SCR-NOTE-IMAGE`, #121; còn `SCR-NOTE-SHARE-IN`) Tệp đính kèm và ảnh (lưu cục bộ, giới hạn cỡ/loại/tên): `SCR-NOTE-ATTACH`, `SCR-NOTE-IMAGE`, `SCR-NOTE-SHARE-IN`
- [x] **WP-03** (xong, #118, #126, #135) Đọc và điều hướng ghi chú dài: `SCR-EDIT-READONLY`, `SCR-EDIT-LONG`, `SCR-NOTE-OUTLINE`, `SCR-NOTE-COLLAPSE`, `SCR-NOTE-FIND`
- [x] **WP-04** (xong, #130, #137) Định dạng và liên kết: `SCR-NOTE-TEXTSTYLE`, `SCR-NOTE-TABLE`, `SCR-NOTE-STYLE`, `SCR-NOTE-CHECKDUE`, `SCR-NOTE-BACKLINK`
- [ ] **WP-05** (ghi chú: PR #138 `feat/app-icon` đã thêm icon ứng dụng "BestMemo" và logo "Best Note" ngoài hàng đợi; **tên thương hiệu cuối cùng do chủ dự án quyết**) Tổ chức và tiện ích: `SCR-NOTE-SMART`, `SCR-NOTE-GALLERY`, `SCR-NOTE-EXPORT`, `SCR-NOTE-LOCK`, `SCR-NOTE-TOEVENT`, `SCR-NOTE-VOICE`, `SCR-NOTE-IDEAS` (màn tổng hợp, có thể bỏ)
- [x] **WP-06** (xong `SCR-VER-LIST`, `SCR-VER-VIEW`, `SCR-VER-RESTORE` với bản giả, #139; còn `SCR-VER-COMPARE`, `SCR-VER-NAME`, `SCR-VER-SCRUB`, bản thật chờ máy chủ) Phiên bản: `SCR-VER-LIST`, `SCR-VER-VIEW`, `SCR-VER-COMPARE`, `SCR-VER-NAME`, `SCR-VER-RESTORE`, `SCR-VER-SCRUB` (logic đã có ở `data/versions`; nối vào UI, khôi phục tạo bản mới không ghi đè lịch sử)
- [~] **WP-07** (giao diện và logic cục bộ xong; gộp ba bên đã nối vào đồng bộ ở #213, còn Q60 kiểm không mất chữ; đồng sửa thời gian thực chờ spike C2 và máy chủ) Cộng tác (giao diện + logic cục bộ, đồng sửa thật chờ spike C2): `SCR-CMT-LIST`, `SCR-CMT-NEW`, `SCR-CMT-THREAD`, `SCR-CMT-MENTION`, `SCR-CMT-ORPHAN`, `SCR-EDIT-PRESENCE` (xong, #193; bản release chờ cổng thật nên hiện chưa khả dụng), `SCR-EDIT-OFFLINE` (xong màn thử, #191), `SCR-EDIT-IME` (xong màn thử, #191)

### Pha C — Lịch hoàn chỉnh (R2, R4)
- [x] **WP-08** (xong, #117) Sự kiện: `SCR-CAL-TIME`, `SCR-CAL-COLOR`, `SCR-CAL-DELETE`, `SCR-CAL-OFFLINE`
- [x] **WP-09** (xong; `SCR-DAY-DONE` #195, các màn còn lại đã có từ trước) Ghi chú sự kiện / tờ họp: `SCR-EVN-NOTE`, `SCR-EVN-ACCESS`, `SCR-EVN-DELETED`, `SCR-EVN-OFFLINE`, `SCR-EVN-PREVIOUS`, `SCR-EVN-SERIES`, `SCR-EVN-MEETING`, `SCR-DAY-DONE`
- [~] **WP-10** (xong `SCR-MEET-MARKS` #123, `SCR-MEET-FIND`, `SCR-MEET-TODO` #134; còn `SCR-MEET-SERIES`, `SCR-MEET-IDEAS`) Họp và ghi chú trên lịch: `SCR-MEET-MARKS`, `SCR-MEET-FIND`, `SCR-MEET-SERIES`, `SCR-MEET-TODO`, `SCR-MEET-IDEAS`
- [x] **WP-11** Thông báo: `SCR-NOTIF-PRIMER`, `SCR-NOTIF-OSPROMPT`, `SCR-NOTIF-DENIED`, `SCR-NOTIF-SETTINGS`, `SCR-NOTIF-REMINDER`, `SCR-NOTIF-LIST`, `SCR-NOTIF-PUSH` (nối `ReminderService` thật, quiet hours theo giờ địa phương), `SCR-PRIV-CRASH`, `SCR-PRIV-KILLSWITCH`
- [x] **WP-12** (xong, #152) Mở app và ngoại tuyến: `SCR-SYNC-LOADING`, `SCR-SYNC-NEEDNET`, `SCR-SYNC-OFFLINE`

### Pha D — Không gian, chia sẻ, tài khoản
- [x] **WP-13** Không gian làm việc: `SCR-WS-SETTINGS`, `SCR-WS-ROLES`, `SCR-WS-MEMBER-DETAIL`, `SCR-WS-SWITCHER`, `SCR-WS-LEAVE`, `SCR-WS-DELETE`, `SCR-WS-TRANSFER-CONFIRM`, `SCR-WS-INVITE-LINKS`, `SCR-SET-WSADMIN` (ma trận quyền dùng chung với `firebase/permissions.json`) — xong: SETTINGS/ROLES/MEMBER-DETAIL/SWITCHER (PR #154); còn: WS-DELETE, WS-TRANSFER-CONFIRM, WS-LEAVE, WS-INVITE-LINKS (Q37)
- [~] **WP-14** Chia sẻ và liên kết: `SCR-SHARE-EVENT`, `SCR-SHARE-INVITE`, `SCR-LINK-OPEN`, `SCR-LINK-PREVIEW`, `SCR-LINK-PUBLIC`, `SCR-LINK-WEB` (token ≥128 bit, chỉ lưu băm, hạn/lượt dùng/thu hồi) — xong SHARE-EVENT/SHARE-INVITE/LINK-OPEN (PR #157); còn LINK-PREVIEW/PUBLIC/WEB (trang web, cần hosting: để sau, làm khi có domain)
- [~] **WP-15** (mọi màn cài đặt đã có; còn `SCR-AUTH-WEB-DELETE` và phần phiên đăng nhập/liên kết/xóa tài khoản thật chờ Firebase) Cài đặt còn lại: `SCR-SET-ACCOUNT` (xong phần hiển thị, PR #105; còn phiên đăng nhập/liên kết/xóa tài khoản chờ Firebase), `SCR-SET-DEVICES`, `SCR-SET-SECURITY`, `SCR-SET-PRIVACY`, `SCR-SET-SCOPES`, `SCR-SET-NOTES` (xong, #178), `SCR-SET-OFFLINE`, `SCR-SET-LAYOUT`, `SCR-SET-EXPORT` (xong, #178), `SCR-SET-REPORT`, `SCR-SET-LOG` (xong, #182), `SCR-SET-QUICK` (xong, #182), `SCR-SET-SETUP` (xong, #182), `SCR-SET-PERSONALIZE` (xong, #182), `SCR-SET-GESTURES` (xong, #178), `SCR-SET-REACH` (xong, #187), `SCR-SET-SHORTCUTS` (xong, #178), `SCR-SET-SECURITY`, `SCR-AUTH-WEB-DELETE` (xác minh từng màn: một số đã có, công cụ có thể báo thiếu)
- [~] **WP-16** Gói và giới hạn: `SCR-PLAN-CURRENT`, `SCR-PLAN-LIMIT`, `SCR-PLAN-UPGRADE`, `SCR-PLAN-MANAGE`, `SCR-PLAN-RESTORE`, `SCR-PLAN-STORE` (mô hình gói và logic giới hạn thuần; thanh toán cửa hàng sau cổng trừu tượng) — xong CURRENT/LIMIT/UPGRADE (PR #159, số liệu minh họa chờ quyết định G1); còn MANAGE/RESTORE/STORE cần cửa hàng ứng dụng: để sau
- [x] **WP-17** Lịch Google (cổng trừu tượng, chỉ đọc): `SCR-GCAL-CONNECT`, `SCR-GCAL-DISCONNECT`, `SCR-GCAL-ERROR`, `SCR-GCAL-OVERLAY`

### Pha E — Hoàn thiện
- [ ] **WP-18** i18n vi/en/ja bằng `intl` và ARB (xong lát 1, #184: hạ tầng + Giới thiệu/Trợ giúp/Ngôn ngữ; xong lát 2, #197 và #199: nhóm Ghi chú và Lịch; lát 3 phần 1, #201: Gói, Thông báo, Chia sẻ; phần 2a, #203: 18 màn Cài đặt; phần 2b, #205: danh mục cài đặt; phần 3, #207: toàn bộ Cài đặt, bộ dò bắt cả nháy kép, ngoại lệ theo dòng, Có gì mới theo ngôn ngữ; lát 4 đợt 1, #215: quản trị không gian, thành viên, sheet giao việc; đợt 2, #216: Tìm kiếm, Thùng rác, Thẻ, Thư mục; đợt 3, #218: kết nối, luồng thông báo, các lần họp, hủy diệt không gian; bản dịch en/ja là bản nháp, cần người bản ngữ rà trước khi phát hành); test không còn chuỗi cứng trong `app/lib/features/**`
- [ ] **WP-19** Trợ năng và hiệu năng: bảng tương phản token ≥4.5:1 có test (xong lát 5, #211: bỏ `fontSize:` cứng trong features, thêm token `tNano`, `tCode`; xong lát 4, #209: ngân sách hiệu năng và danh sách ghi chú dựng lười, mở 5.000 ghi chú từ ~10 giây còn dưới 1 giây; xong lát 1, #180: thêm ≥3:1 cho biểu tượng/hình và test tokens.css khớp tokens.dart; xong lát 2, #186: kiểm toán Semantics, công tắc giảm chuyển động và chữ đậm), `Semantics` cho mọi màn, công tắc giảm chuyển động/tương phản cao/chữ đậm, đo khởi động nguội; `chore/spacing-tokens` (xong lát 3, #189: ~1.380 số cứng khoảng cách/bo góc → `AppTokens`, thêm token `d*`)
- [ ] **WP-20** Widget màn hình chính: `SCR-NOTE-WIDGET`, `SCR-CAL-WIDGET` (cần mã native; làm khi chủ dự án đồng ý)

### Ngoài phạm vi hiện tại
- Họp trực tiếp (`11-live-meeting`, 12 màn, bản 1.1); `SCR-AUTH-SPLASH` (màn của hệ điều hành).
- `SCR-NOTE-IDEAS` và `SCR-MEET-IDEAS`: trang bản nháp ý tưởng chờ chủ dự án duyệt (ghi "chưa có trong PRD"), không phải màn tính năng nên không làm cho đến khi có mục được duyệt.
- Cần chủ dự án: tạo Firebase (`bestnote-staging`, `bestnote-prod`, asia-east1), `firebase_options_<env>.dart`, domain chia sẻ thật, email hỗ trợ, tên thương hiệu.

## 5. Theo dõi tiến độ
`python3 tool/screen_coverage.py --todo` liệt kê màn prototype chưa thấy trong app (59/183 tại lúc lập file này). Tech Lead chạy lệnh này mỗi vòng để chọn gói kế tiếp và điều chỉnh mục 3.
