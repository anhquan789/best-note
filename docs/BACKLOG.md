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
| Q2 | `fix/prod-share-host` | `app_env.dart`: prod không dùng `teamnotes.example`; chưa có domain thật thì `shareHost = null` và ẩn chia sẻ link ở prod | Test cả hai nhánh (có và không có host) |
| Q3 | `fix/app-version` | `app_env.dart` `AppInfo` cứng `1.0.0`: đồng bộ với `pubspec.yaml` (0.1.0+1) hoặc đọc từ `package_info_plus` | Test hai nguồn không lệch |
| Q4 | `fix/meeting-prototype-radius` | Trên PR/nhánh prototype ghi chú họp (nếu đã merge thì sửa tiếp): `border-radius` px cứng → `var(--r-*)` ở `06-calendar-notes/meet-*.html`, `03-notes/note-*.html` | `grep -E 'border-radius:[0-9]+px' ` trong các file mới = 0 |
| Q5 | `chore/structure-debt` | Làm rỗng tập `legacy` trong `app/test/structure_test.dart` (4 nợ import chéo): đưa phần dùng chung xuống `core/widgets` hoặc `data/providers` | Test cấu trúc xanh với `legacy` rỗng |
| Q6 | `fix/event-note-cleanup` | Dọn liên kết sự kiện–ghi chú ở tầng data, cùng transaction; bỏ `try/catch` nuốt lỗi ở `TrashNotifier._purgeAndUnlink`; `applyScoped` chuyển liên kết | Test xóa, khôi phục, dọn thùng rác, sự kiện lặp "chỉ lần này/từ đây/tất cả" |
| Q7 | `feat/note-actions` | WP-01: `SCR-NOTE-ACTIONS`, `SCR-NOTE-QUICK`, `SCR-NOTE-PINNED` (ghim, chuyển thư mục, gắn thẻ, nhân đôi UUID mới, xóa vào thùng rác; quyền theo vai trò) | Test theo vai trò; ảnh đủ trạng thái |
| Q8 | `feat/calendar-time-color-delete` | WP-08: `SCR-CAL-TIME` (bước 15 phút), `SCR-CAL-COLOR`, `SCR-CAL-DELETE` (lặp/không lặp), `SCR-CAL-OFFLINE` | Test giờ rơi vào khoảng nhảy giờ mùa hè, xóa theo phạm vi |

> **Lưu ý thứ tự (Tech Lead, 2026-12-04):** dev đã làm `feat/account-page` trước Q2/Q3. Q2 và Q3 là blocker của release v0.1.0, làm NGAY tiếp theo, trước mọi tính năng mới.

## 4. Gói công việc (thứ tự ưu tiên; Tech Lead đưa dần vào mục 3)
Trạng thái: `[ ]` chưa, `[~]` đang làm, `[x]` xong (Tech Lead đánh dấu sau khi merge). Mã `SCR-*` lấy từ `design/prototype/assets/js/manifest.js`.

### Pha A — Phát hành 0.1 an toàn
- [ ] **WP-00** Q2–Q6 ở mục 3 (Q1 `fix/release-notes` đã xong, PR #106).

### Pha B — Ghi chú hoàn chỉnh (R1, R4)
- [ ] **WP-01** Menu hành động, ghi nhanh, ghim/gần đây: `SCR-NOTE-ACTIONS`, `SCR-NOTE-QUICK`, `SCR-NOTE-PINNED`
- [ ] **WP-02** Tệp đính kèm và ảnh (lưu cục bộ, giới hạn cỡ/loại/tên): `SCR-NOTE-ATTACH`, `SCR-NOTE-IMAGE`, `SCR-NOTE-SHARE-IN`
- [ ] **WP-03** Đọc và điều hướng ghi chú dài: `SCR-EDIT-READONLY`, `SCR-EDIT-LONG`, `SCR-NOTE-OUTLINE`, `SCR-NOTE-COLLAPSE`, `SCR-NOTE-FIND`
- [ ] **WP-04** Định dạng và liên kết: `SCR-NOTE-TEXTSTYLE`, `SCR-NOTE-TABLE`, `SCR-NOTE-STYLE`, `SCR-NOTE-CHECKDUE`, `SCR-NOTE-BACKLINK`
- [ ] **WP-05** Tổ chức và tiện ích: `SCR-NOTE-SMART`, `SCR-NOTE-GALLERY`, `SCR-NOTE-EXPORT`, `SCR-NOTE-LOCK`, `SCR-NOTE-TOEVENT`, `SCR-NOTE-VOICE`, `SCR-NOTE-IDEAS` (màn tổng hợp, có thể bỏ)
- [ ] **WP-06** Phiên bản: `SCR-VER-LIST`, `SCR-VER-VIEW`, `SCR-VER-COMPARE`, `SCR-VER-NAME`, `SCR-VER-RESTORE`, `SCR-VER-SCRUB` (logic đã có ở `data/versions`; nối vào UI, khôi phục tạo bản mới không ghi đè lịch sử)
- [ ] **WP-07** Cộng tác (giao diện + logic cục bộ, đồng sửa thật chờ spike C2): `SCR-CMT-LIST`, `SCR-CMT-NEW`, `SCR-CMT-THREAD`, `SCR-CMT-MENTION`, `SCR-CMT-ORPHAN`, `SCR-EDIT-PRESENCE`, `SCR-EDIT-OFFLINE`, `SCR-EDIT-IME`

### Pha C — Lịch hoàn chỉnh (R2, R4)
- [ ] **WP-08** Sự kiện: `SCR-CAL-TIME`, `SCR-CAL-COLOR`, `SCR-CAL-DELETE`, `SCR-CAL-OFFLINE`
- [ ] **WP-09** Ghi chú sự kiện / tờ họp: `SCR-EVN-NOTE`, `SCR-EVN-ACCESS`, `SCR-EVN-DELETED`, `SCR-EVN-OFFLINE`, `SCR-EVN-PREVIOUS`, `SCR-EVN-SERIES`, `SCR-EVN-MEETING`, `SCR-DAY-DONE`
- [ ] **WP-10** Họp và ghi chú trên lịch: `SCR-MEET-MARKS`, `SCR-MEET-FIND`, `SCR-MEET-SERIES`, `SCR-MEET-TODO`, `SCR-MEET-IDEAS`
- [ ] **WP-11** Thông báo: `SCR-NOTIF-PRIMER`, `SCR-NOTIF-OSPROMPT`, `SCR-NOTIF-DENIED`, `SCR-NOTIF-SETTINGS`, `SCR-NOTIF-REMINDER`, `SCR-NOTIF-LIST`, `SCR-NOTIF-PUSH` (nối `ReminderService` thật, quiet hours theo giờ địa phương), `SCR-PRIV-CRASH`, `SCR-PRIV-KILLSWITCH`
- [ ] **WP-12** Mở app và ngoại tuyến: `SCR-SYNC-LOADING`, `SCR-SYNC-NEEDNET`, `SCR-SYNC-OFFLINE`

### Pha D — Không gian, chia sẻ, tài khoản
- [ ] **WP-13** Không gian làm việc: `SCR-WS-SETTINGS`, `SCR-WS-ROLES`, `SCR-WS-MEMBER-DETAIL`, `SCR-WS-SWITCHER`, `SCR-WS-LEAVE`, `SCR-WS-DELETE`, `SCR-WS-TRANSFER-CONFIRM`, `SCR-WS-INVITE-LINKS`, `SCR-SET-WSADMIN` (ma trận quyền dùng chung với `firebase/permissions.json`)
- [ ] **WP-14** Chia sẻ và liên kết: `SCR-SHARE-EVENT`, `SCR-SHARE-INVITE`, `SCR-LINK-OPEN`, `SCR-LINK-PREVIEW`, `SCR-LINK-PUBLIC`, `SCR-LINK-WEB` (token ≥128 bit, chỉ lưu băm, hạn/lượt dùng/thu hồi)
- [ ] **WP-15** Cài đặt còn lại: `SCR-SET-ACCOUNT` (xong phần hiển thị, PR #105; còn phiên đăng nhập/liên kết/xóa tài khoản chờ Firebase), `SCR-SET-DEVICES`, `SCR-SET-SECURITY`, `SCR-SET-PRIVACY`, `SCR-SET-SCOPES`, `SCR-SET-NOTES`, `SCR-SET-OFFLINE`, `SCR-SET-LAYOUT`, `SCR-SET-EXPORT`, `SCR-SET-REPORT`, `SCR-SET-LOG`, `SCR-SET-QUICK`, `SCR-SET-SETUP`, `SCR-SET-PERSONALIZE`, `SCR-SET-GESTURES`, `SCR-SET-REACH`, `SCR-SET-SHORTCUTS`, `SCR-SET-SECURITY`, `SCR-AUTH-WEB-DELETE` (xác minh từng màn: một số đã có, công cụ có thể báo thiếu)
- [ ] **WP-16** Gói và giới hạn: `SCR-PLAN-CURRENT`, `SCR-PLAN-LIMIT`, `SCR-PLAN-UPGRADE`, `SCR-PLAN-MANAGE`, `SCR-PLAN-RESTORE`, `SCR-PLAN-STORE` (mô hình gói và logic giới hạn thuần; thanh toán cửa hàng sau cổng trừu tượng)
- [ ] **WP-17** Lịch Google (cổng trừu tượng, chỉ đọc): `SCR-GCAL-CONNECT`, `SCR-GCAL-DISCONNECT`, `SCR-GCAL-ERROR`, `SCR-GCAL-OVERLAY`

### Pha E — Hoàn thiện
- [ ] **WP-18** i18n vi/en/ja bằng `intl` và ARB; test không còn chuỗi cứng trong `app/lib/features/**`
- [ ] **WP-19** Trợ năng và hiệu năng: bảng tương phản token ≥4.5:1 có test, `Semantics` cho mọi màn, công tắc giảm chuyển động/tương phản cao/chữ đậm, đo khởi động nguội; `chore/spacing-tokens` (số cứng → `AppTokens.s*`)
- [ ] **WP-20** Widget màn hình chính: `SCR-NOTE-WIDGET`, `SCR-CAL-WIDGET` (cần mã native; làm khi chủ dự án đồng ý)

### Ngoài phạm vi hiện tại
- Họp trực tiếp (`11-live-meeting`, 12 màn, bản 1.1); `SCR-AUTH-SPLASH` (màn của hệ điều hành).
- Cần chủ dự án: tạo Firebase (`bestnote-staging`, `bestnote-prod`, asia-east1), `firebase_options_<env>.dart`, domain chia sẻ thật, email hỗ trợ, tên thương hiệu.

## 5. Theo dõi tiến độ
`python3 tool/screen_coverage.py --todo` liệt kê màn prototype chưa thấy trong app (59/183 tại lúc lập file này). Tech Lead chạy lệnh này mỗi vòng để chọn gói kế tiếp và điều chỉnh mục 3.
