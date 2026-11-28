# MAPPING — ánh xạ mã màn hình prototype ↔ đặc tả chính thức

> Tóm tắt: tra cứu hai chiều giữa 162 mã màn hình của prototype HTML (`design/prototype`, nháp tham chiếu, D-75) và 95 mã SCR của đặc tả chính thức (`docs/ux/SCREENS.md` trên nhánh `main`). Sinh và kiểm bằng `tools/check_mapping.py`. Ngày: 2026-10-26; cập nhật theo T205sf (đồng bộ SCREENS.md sau phản hồi team lead). Người viết: UX analyst (phiên phụ của T205r), sửa bởi UX designer (T205sf).

## A. Tóm tắt

**Quy tắc:** mã chính thức (`docs/ux/SCREENS.md`) thắng khi mâu thuẫn; mã prototype là mã cũ, chỉ để tra cứu và không dùng làm mã trong code, ticket, chuỗi mới. Nhiều mã GIỐNG HỆT ở cả hai hệ nhưng không phải lúc nào cũng cùng nội dung (xem mục D): luôn tra bảng dưới, đừng suy từ tên.

Số liệu thật (đếm bằng script từ `manifest.js` và `SCREENS.md`):

| Chỉ số | Số lượng |
|---|---|
| Màn prototype (manifest) | 162 |
| Mã SCR chính thức (SCREENS.md) | 95 |
| Prototype ánh xạ được vào ít nhất một mã chính thức | 139 |
| — trong đó Cùng màn | 71 |
| — trong đó Biến thể-trạng thái | 26 |
| — trong đó Một phần | 37 |
| — trong đó Chính thức là web (loại W, có SCR) | 4 |
| — trong đó Ngoài 1.0 nhưng chồng với màn chính thức (SET-ACCOUNT) | 1 |
| Prototype không ánh xạ được vào SCR nào | 23 |
| — Ngoài 1.0 theo D-73 (họp trực tiếp 8 + cài đặt mở rộng 7) | 15 |
| — Chính thức là OS (không có SCR): SPLASH, NOTIF-OSPROMPT, NOTIF-PUSH, PLAN-STORE, NOTE-WIDGET, CAL-WIDGET | 6 |
| — Chỉ prototype (CAL-AGENDA: sau 1.0; EVN-MEETING: lát cắt LIVE) | 2 |
| Mã SCR chính thức chưa có màn prototype nào (khoảng trống thật) | 1 |
| Mã SCR chính thức chỉ có như một phần/trạng thái bên trong màn prototype khác (chưa có màn riêng) | 18 |
| Mã SCR chính thức có màn prototype Cùng/Biến thể (hoặc web cùng nội dung) | 76 |
| Mã trùng chữ giữa hai hệ | 36 |

Ghi chú về phép đếm: một màn prototype có thể ánh xạ vào nhiều mã chính thức và ngược lại, nên các dòng trong cùng một nhóm không cộng thành số mã SCR. Quan hệ 'Chính thức là OS hoặc web' vừa dùng cho màn OS không có SCR vừa cho các màn web có SCR (loại W).

Khoảng trống thật (chính thức chưa có màn nào tương ứng trong prototype): `SCR-NAV-SHELL` (khung điều hướng; `SCR-SRCH-HOME` đã có từ T205sf). Ngoài ra 18 mã chính thức chỉ có dưới dạng một phần của màn prototype khác (mục C.2). Chi tiết ở Bảng 2 và mục E.

## B. Bảng 1 — prototype → chính thức (162 hàng)

Quan hệ: **Cùng màn** · **Biến thể-trạng thái** (một màn chính thức có nhiều trạng thái) · **Một phần** (gộp/tách khác) · **Ngoài 1.0 — theo D-73** (họp trực tiếp, bảng vẽ, cài đặt mở rộng CS-xx) · **Chỉ prototype** (không có trong SCREENS.md) · **Chính thức là OS hoặc web**. Cột 4 để `—` nghĩa là không có mã SCR nào.

| ID prototype | Tên | Khu | Mã SCR chính thức | Quan hệ | Ghi chú lệch |
|---|---|---|---|---|---|
| `SCR-AUTH-DELETE-CONFIRM` | Xác nhận xóa tài khoản | 01-onboarding-auth | `SCR-ACCT-DEL-CONFIRM` | Cùng màn | Đổi khu AUTH→ACCT. Chính thức: xác thực lại bằng nhà cung cấp (D-78), không gõ lại tên. |
| `SCR-AUTH-DELETE-DONE` | Đã xóa tài khoản | 01-onboarding-auth | `SCR-ACCT-DEL-DONE` | Cùng màn | Đổi khu AUTH→ACCT. |
| `SCR-AUTH-DELETE-INFO` | Xóa tài khoản: hậu quả | 01-onboarding-auth | `SCR-ACCT-DEL-INFO` | Cùng màn | Đổi khu AUTH→ACCT. Prototype bắt xem đủ 5 mục hậu quả (UX-FINDINGS B); chính thức chưa bắt buộc. |
| `SCR-AUTH-DELETE-OWNER` | Chủ sở hữu: chuyển quyền hoặc xóa | 01-onboarding-auth | `SCR-ACCT-DEL-SPACES`, `SCR-ACCT-DEL-TRANSFER` | Một phần | Prototype gộp 'chủ phải chuyển quyền/xóa không gian'; chính thức tách: xử lý từng không gian (SPACES) + chọn người nhận (TRANSFER, sheet). Chuyển/xóa thực hiện ngay khi xác nhận (D-78). |
| `SCR-AUTH-INTRO` | Giới thiệu | 01-onboarding-auth | `SCR-ONB-INTRO` | Cùng màn | Đã khớp thứ tự SCREENS.md (T205sf): WELCOME → LOGIN → CONSENT → INTRO → CHOOSE. |
| `SCR-AUTH-LANG` | Chào (WELCOME) có nút đổi ngôn ngữ | 01-onboarding-auth | `SCR-ONB-WELCOME` | Cùng màn | Đã sửa theo SCREENS.md (T205sf): bỏ màn chọn ngôn ngữ riêng; ID prototype giữ nguyên để không vỡ liên kết; đổi ngôn ngữ vi/en/ja bằng bảng đáy. |
| `SCR-AUTH-LEGAL` | Chính sách, điều khoản và hỗ trợ | 01-onboarding-auth | `SCR-AUTH-LOGIN`, `SCR-SET-HELP` | Một phần | Chính thức không có màn riêng: liên kết chính sách nằm ở LOGIN, điều khoản ở SET-HELP (US-0111). |
| `SCR-AUTH-LOGIN` | Đăng nhập | 01-onboarding-auth | `SCR-AUTH-LOGIN` | Cùng màn | Cùng mã. Trong luồng mở đầu: sau đăng nhập → CONSENT. Trạng thái denied/error tương ứng khối lỗi của chính thức. |
| `SCR-AUTH-LOGOUT` | Đăng xuất | 01-onboarding-auth | `SCR-PROF-SIGNOUT` | Cùng màn | Đổi tên AUTH-LOGOUT→PROF-SIGNOUT (dialog D). |
| `SCR-AUTH-PROFILE` | Hồ sơ | 01-onboarding-auth | `SCR-PROF-HOME` | Cùng màn | Đổi tên AUTH-PROFILE→PROF-HOME. Prototype khu 12 có thêm SET-ACCOUNT chồng chức năng. |
| `SCR-AUTH-SESSION-EXPIRED` | Phiên hết hạn | 01-onboarding-auth | `SCR-AUTH-LOGIN` | Biến thể-trạng thái | Trạng thái 'phiên hết hạn' của đăng nhập. Chính thức chưa mô tả riêng (chưa chắc; US-0106 chỉ nói không hiện khi còn phiên). |
| `SCR-AUTH-SPLASH` | Khởi động | 01-onboarding-auth | — | Chính thức là OS hoặc web | Chính thức dùng màn khởi động của hệ điều hành, không thêm spinner (auth-onboarding.md); không có SCR. Prototype giữ màn này chỉ để mô phỏng khôi phục phiên và ghi nhãn "màn khởi động của hệ điều hành — không thiết kế". |
| `SCR-AUTH-WEB-DELETE` | Trang web yêu cầu xóa tài khoản | 01-onboarding-auth | `SCR-WEB-DELETE` | Chính thức là OS hoặc web | Cùng nội dung; chính thức loại W (trang web, ngoài app Flutter). Đổi khu AUTH→WEB. |
| `SCR-AUTH-WELCOME-CHOICE` | Bắt đầu: tạo hay tham gia | 01-onboarding-auth | `SCR-ONB-CHOOSE`, `SCR-INV-JOIN` (P) | Cùng màn | Cùng màn với ONB-CHOOSE; ô dán liên kết mời trong màn này tương ứng một phần sheet INV-JOIN (prototype chưa có sheet riêng). |
| `SCR-WS-CREATE` | Tạo không gian làm việc | 02-workspace-members | `SCR-WS-CREATE` | Cùng màn | Cùng mã. |
| `SCR-WS-DELETE` | Xóa không gian làm việc | 02-workspace-members | `SCR-WS-DELETE` | Cùng màn | Cùng mã (gõ lại tên, D-79). |
| `SCR-WS-INVITE-LINKS` | Liên kết mời, hạn dùng, thu hồi | 02-workspace-members | `SCR-INV-LINKS`, `SCR-INV-LINK-NEW` | Một phần | Đổi khu WS→INV. Chính thức tách danh sách (INV-LINKS) và sheet tạo mới (INV-LINK-NEW). |
| `SCR-WS-INVITE` | Mời thành viên (liên kết và email) | 02-workspace-members | `SCR-INV-HOME` (P), `SCR-INV-LINK-NEW` (P), `SCR-INV-EMAIL` (P), `SCR-INV-PENDING` (P) | Một phần | Prototype gộp một màn (liên kết + email + đang chờ); chính thức tách INV-HOME (chọn cách) + sheet tạo liên kết + sheet email + danh sách chờ. |
| `SCR-WS-JOIN` | Tham gia từ lời mời | 02-workspace-members | `SCR-INV-PREVIEW`, `SCR-INV-INVALID` | Một phần | Prototype dùng một màn nhiều trạng thái (default/expired/revoked/already-member/need-login/wrong-account); chính thức tách xem trước (INV-PREVIEW) và không dùng được (INV-INVALID, không lộ tên không gian, D-79). |
| `SCR-WS-LEAVE` | Rời không gian làm việc | 02-workspace-members | `SCR-MEM-REMOVE` | Biến thể-trạng thái | MEM-REMOVE có chế độ 'rời không gian'. |
| `SCR-WS-MEMBER-DETAIL` | Chi tiết thành viên: đổi vai trò, xóa | 02-workspace-members | `SCR-MEM-DETAIL`, `SCR-MEM-ROLE`, `SCR-MEM-REMOVE` | Một phần | Prototype đổi vai trò/xóa ngay trong một màn; chính thức: MEM-DETAIL (sheet) → MEM-ROLE (sheet) / MEM-REMOVE (dialog). |
| `SCR-WS-MEMBERS` | Danh sách thành viên và vai trò | 02-workspace-members | `SCR-MEM-LIST` | Cùng màn | Đổi khu WS→MEM. 'Đang chờ' nằm trong MEM-LIST của chính thức. |
| `SCR-WS-ROLES` | Vai trò và quyền (ma trận tương tác) | 02-workspace-members | `SCR-MEM-ROLE` | Một phần | Prototype có ma trận quyền tương tác; chính thức chỉ có mô tả một câu mỗi vai trò trong MEM-ROLE (không có ma trận). |
| `SCR-WS-SETTINGS` | Cài đặt không gian làm việc | 02-workspace-members | `SCR-WS-SETTINGS` | Cùng màn | Cùng mã. |
| `SCR-WS-SWITCHER` | Chuyển nhanh không gian làm việc | 02-workspace-members | `SCR-WS-SWITCH`, `SCR-INV-JOIN` (P) | Cùng màn | Đổi tên SWITCHER→SWITCH. Mục 'Tham gia' (dán liên kết) tương ứng INV-JOIN. |
| `SCR-WS-TRANSFER-CONFIRM` | Xác nhận chuyển quyền chủ sở hữu (giữ để xác nhận) | 02-workspace-members | `SCR-MEM-TRANSFER` | Cùng màn | Đổi khu WS→MEM. Chính thức: dialog xác nhận (D), không giữ-để-xác nhận như prototype (chưa chắc). |
| `SCR-WS-TRANSFER` | Chuyển quyền chủ sở hữu — chọn người nhận | 02-workspace-members | `SCR-MEM-DETAIL`, `SCR-ACCT-DEL-TRANSFER` | Một phần | Chính thức không có màn 'chọn người nhận' riêng: người nhận là thành viên đang xem ở MEM-DETAIL (→MEM-TRANSFER); khi xóa tài khoản thì ACCT-DEL-TRANSFER. |
| `SCR-NOTE-ACTIONS` | Thao tác ghi chú | 03-notes | `SCR-NOTE-MENU` | Cùng màn | Đổi tên ACTIONS→MENU. |
| `SCR-NOTE-ATTACH` | Tệp đính kèm | 03-notes | `SCR-NOTE-ATTACH` | Cùng màn | Cùng mã. Ưu tiên khác: prototype Could, chính thức Should (gộp ảnh + tệp). |
| `SCR-NOTE-FOLDERS` | Thư mục | 03-notes | `SCR-NOTE-FOLDERS` | Cùng màn | Cùng mã. |
| `SCR-NOTE-IMAGE` | Chèn và xem ảnh | 03-notes | `SCR-NOTE-ATTACH`, `SCR-NOTE-EDITOR` | Một phần | Chính thức gộp chèn ảnh và tệp vào NOTE-ATTACH; xem ảnh trong NOTE-EDITOR. |
| `SCR-NOTE-LIST` | Danh sách ghi chú | 03-notes | `SCR-NOTE-LIST` | Cùng màn | Cùng mã. |
| `SCR-NOTE-NEW` | Tạo ghi chú mới | 03-notes | `SCR-NOTE-NEW` | Cùng màn | Cùng mã (trống hoặc chọn mẫu). |
| `SCR-NOTE-QUICK` | Ghi chú nhanh | 03-notes | `SCR-NOTE-NEW`, `SCR-NAV-SHELL` (P) | Một phần | Chính thức: ghi chú nhanh là nút nổi của NAV-SHELL mở NOTE-NEW/NOTE-EDITOR (US-0303, US-0315 là điểm vào). |
| `SCR-NOTE-SHARE-IN` | Chia sẻ vào ghi chú | 03-notes | `SCR-NOTE-SHARETARGET` | Cùng màn | Đổi tên SHARE-IN→SHARETARGET. |
| `SCR-NOTE-TAGS` | Thẻ | 03-notes | `SCR-NOTE-TAGS` | Cùng màn | Cùng mã. |
| `SCR-NOTE-TEMPLATES` | Mẫu ghi chú | 03-notes | `SCR-NOTE-NEW` | Một phần | Chọn mẫu nằm trong NOTE-NEW của chính thức, không màn riêng. |
| `SCR-NOTE-TRASH` | Thùng rác | 03-notes | `SCR-NOTE-TRASH`, `SCR-NOTE-PURGE` (P) | Cùng màn | Cùng mã; xác nhận xóa vĩnh viễn nằm trong màn này, chính thức tách thành dialog NOTE-PURGE. |
| `SCR-NOTE-WIDGET` | Widget ghi chú nhanh | 03-notes | — | Chính thức là OS hoặc web | Widget màn hình chính là của hệ điều hành; chính thức chỉ coi là điểm vào NOTE-EDITOR (SCR-C, US-0315). Không có SCR. |
| `SCR-SRCH-HOME` | Tìm kiếm chung (hai tab Ghi chú, Sự kiện) | 03-notes | `SCR-SRCH-HOME` | Cùng màn | Mới ở T205sf, thay NOTE-SEARCH và CAL-SEARCH (đã xóa): hai tab, chip "Chỉ lịch" bật tab Sự kiện, gợi ý tìm gần đây; tìm không dấu vi, chuỗi con ja, tô sáng. Nút tìm ở Lịch mở thẳng tab Sự kiện. |
| `SCR-CMT-LIST` | Danh sách bình luận của ghi chú | 04-editor-collab | `SCR-CMT-PANEL` | Một phần | Chính thức một khung/ngăn bình luận (CMT-PANEL) thay cho danh sách + luồng + soạn. |
| `SCR-CMT-MENTION` | @nhắc đến thành viên | 04-editor-collab | `SCR-CMT-MENTION` | Cùng màn | Cùng mã. |
| `SCR-CMT-NEW` | Thêm bình luận vào đoạn | 04-editor-collab | `SCR-CMT-PANEL` | Biến thể-trạng thái | Chế độ soạn bình luận của CMT-PANEL. |
| `SCR-CMT-ORPHAN` | Bình luận khi đoạn bị xóa / khôi phục bản | 04-editor-collab | `SCR-CMT-PANEL` | Biến thể-trạng thái | Trạng thái bình luận mồ côi trong CMT-PANEL (chưa chắc có mô tả riêng). |
| `SCR-CMT-THREAD` | Luồng bình luận | 04-editor-collab | `SCR-CMT-PANEL` | Biến thể-trạng thái | Luồng bình luận trong CMT-PANEL. |
| `SCR-EDIT-IME` | Gõ tiếng Việt / Nhật (bộ gõ) | 04-editor-collab | `SCR-NOTE-EDITOR` | Biến thể-trạng thái | Hành vi bộ gõ vi/ja của NOTE-EDITOR (US-0404, US-0405), không màn riêng. |
| `SCR-EDIT-LONG` | Ghi chú dài mượt + mục lục nhảy | 04-editor-collab | `SCR-NOTE-EDITOR` | Biến thể-trạng thái | Ghi chú dài là hành vi của NOTE-EDITOR (US-0406). |
| `SCR-EDIT-NOTE` | Trình soạn thảo ghi chú | 04-editor-collab | `SCR-NOTE-EDITOR` | Cùng màn | Đổi khu EDIT→NOTE. |
| `SCR-EDIT-OFFLINE` | Sửa ngoại tuyến rồi gộp | 04-editor-collab | `SCR-NOTE-EDITOR`, `SCR-SYS-NEEDNET` | Biến thể-trạng thái | Trạng thái offline của NOTE-EDITOR; ghi chú chưa tải về → SYS-NEEDNET. |
| `SCR-EDIT-PRESENCE` | Ai đang xem ghi chú | 04-editor-collab | `SCR-NOTE-EDITOR` | Biến thể-trạng thái | Chính thức: hàng avatar tối đa 3 + 'n'; không nêu sheet danh sách người đang xem riêng. |
| `SCR-EDIT-READONLY` | Ghi chú chỉ đọc theo vai trò | 04-editor-collab | `SCR-NOTE-EDITOR` | Biến thể-trạng thái | Chế độ chỉ đọc theo vai trò của NOTE-EDITOR. |
| `SCR-VER-COMPARE` | So sánh hai phiên bản | 04-editor-collab | `SCR-VER-VIEW` | Một phần | Chính thức gộp 'xem và so sánh' vào VER-VIEW. |
| `SCR-VER-LIST` | Lịch sử phiên bản | 04-editor-collab | `SCR-VER-LIST` | Cùng màn | Cùng mã. |
| `SCR-VER-NAME` | Đặt tên phiên bản | 04-editor-collab | `SCR-VER-LIST` | Một phần | Đặt tên phiên bản là menu '⋯' trong VER-LIST (US-0505), không màn riêng. |
| `SCR-VER-RESTORE` | Khôi phục phiên bản (xác nhận) | 04-editor-collab | `SCR-VER-RESTORE` | Cùng màn | Cùng mã (cần mạng, D-48). |
| `SCR-VER-SCRUB` | Thanh trượt dòng thời gian | 04-editor-collab | `SCR-VER-LIST`, `SCR-VER-VIEW` | Một phần | US-0507 hiển thị ở VER-LIST/VER-VIEW (SCR-C); thanh trượt là Could. |
| `SCR-VER-VIEW` | Xem nội dung một phiên bản cũ | 04-editor-collab | `SCR-VER-VIEW` | Cùng màn | Cùng mã. |
| `SCR-CAL-AGENDA` | Lịch dạng danh sách | 05-calendar | — | Chỉ prototype | Chế độ danh sách không có trong chính thức: CAL-VIEW chỉ Ngày/Tuần/Tháng. Nhãn (T205sf): sau 1.0 (không có story E07). |
| `SCR-CAL-COLOR` | Màu sự kiện | 05-calendar | `SCR-EVT-EDIT` | Một phần | Chọn màu là một ô trong form EVT-EDIT (US-0711). |
| `SCR-CAL-DAY` | Lịch ngày | 05-calendar | `SCR-CAL-VIEW` | Biến thể-trạng thái | Chế độ Ngày của CAL-VIEW (trang chính). KHÔNG nhầm với SCR-DAY-VIEW (ngày tổng hợp). |
| `SCR-CAL-DELETE` | Xóa sự kiện (lặp / không lặp) | 05-calendar | `SCR-EVT-SCOPE`, `SCR-EVT-DETAIL` | Một phần | Sự kiện lặp → dialog EVT-SCOPE; không lặp xóa không hỏi + Hoàn tác 6 giây (D-81). |
| `SCR-CAL-EDIT` | Tạo / sửa sự kiện | 05-calendar | `SCR-EVT-EDIT`, `SCR-EVT-SCOPE` (P) | Cùng màn | Đổi khu CAL→EVT. Hỏi phạm vi khi sửa chuỗi lặp nằm trong màn này; chính thức tách dialog EVT-SCOPE. |
| `SCR-CAL-EVENT` | Chi tiết sự kiện | 05-calendar | `SCR-EVT-DETAIL` | Cùng màn | Đổi khu CAL→EVT. |
| `SCR-CAL-INVITEES` | Người tham gia sự kiện | 05-calendar | `SCR-EVT-PEOPLE` | Cùng màn | Đổi khu CAL→EVT. |
| `SCR-CAL-LOCATION` | Địa điểm sự kiện | 05-calendar | `SCR-EVT-EDIT` | Một phần | Địa điểm là ô trong EVT-EDIT/EVT-DETAIL (US-0710). |
| `SCR-CAL-MONTH` | Lịch tháng | 05-calendar | `SCR-CAL-VIEW` | Biến thể-trạng thái | Chế độ Tháng của CAL-VIEW. |
| `SCR-CAL-OFFLINE` | Tạo / sửa sự kiện khi ngoại tuyến | 05-calendar | `SCR-EVT-EDIT`, `SCR-SYS-NEEDNET` | Biến thể-trạng thái | Trạng thái offline của EVT-EDIT; tạo/sửa làm được trên máy. |
| `SCR-CAL-QUICK` | Tạo sự kiện nhanh | 05-calendar | `SCR-EVT-EDIT` | Biến thể-trạng thái | Chế độ nhanh của EVT-EDIT. |
| `SCR-CAL-REPEAT` | Chọn kiểu lặp lại | 05-calendar | `SCR-EVT-REPEAT` | Cùng màn | Đổi khu CAL→EVT. |
| `SCR-CAL-TIME` | Chọn giờ (bước 15 phút) | 05-calendar | `SCR-EVT-EDIT` | Một phần | Chọn giờ bước 15 phút là thành phần của EVT-EDIT (US-0709). |
| `SCR-CAL-TZ` | Chọn múi giờ | 05-calendar | `SCR-EVT-TZ` | Cùng màn | Đổi khu CAL→EVT. |
| `SCR-CAL-WEEK` | Lịch tuần | 05-calendar | `SCR-CAL-VIEW` | Biến thể-trạng thái | Chế độ Tuần của CAL-VIEW. |
| `SCR-CAL-WIDGET` | Widget lịch trên màn hình chính | 05-calendar | — | Chính thức là OS hoặc web | Widget lịch là của hệ điều hành, điểm vào CAL-VIEW (US-0715). Không có SCR. |
| `SCR-DAY-ASSIGN` | Giao việc và đặt hạn trong ghi chú | 06-calendar-notes | `SCR-TASK-ASSIGN` | Cùng màn | Đổi khu DAY→TASK. |
| `SCR-DAY-CANVAS` | Một ngày: ghi chú + sự kiện + việc đến hạn | 06-calendar-notes | `SCR-DAY-VIEW` | Cùng màn | Đổi tên CANVAS→VIEW. Prototype có kéo việc vào khung giờ (ngoài 1.0 theo UX-FINDINGS C4). |
| `SCR-DAY-DAILY` | Ghi chú hằng ngày (dùng chung) | 06-calendar-notes | `SCR-NOTE-EDITOR`, `SCR-DAY-VIEW` | Biến thể-trạng thái | Ghi chú hằng ngày = NOTE-EDITOR nguồn 'ngày', mở từ DAY-VIEW. |
| `SCR-DAY-DONE` | Đánh dấu hoàn thành ở cả lịch và ghi chú | 06-calendar-notes | `SCR-NOTE-EDITOR`, `SCR-DAY-VIEW` | Một phần | Đánh dấu xong ở checklist (NOTE-EDITOR) và dòng công việc (DAY-VIEW/CAL-VIEW); không màn riêng. |
| `SCR-DAY-DUE` | Công việc có hạn trên lịch | 06-calendar-notes | `SCR-DAY-VIEW`, `SCR-CAL-VIEW` | Một phần | Việc có hạn: dòng công việc trong CAL-VIEW và danh sách trong DAY-VIEW. |
| `SCR-EVN-ACCESS` | Ai xem và sửa ghi chú sự kiện | 06-calendar-notes | `SCR-EVT-DETAIL` | Một phần | Ai xem/sửa ghi chú sự kiện: US-0804 hiển thị ở khu ghi chú của EVT-DETAIL. |
| `SCR-EVN-DELETED` | Sự kiện đã xóa, ghi chú vẫn còn | 06-calendar-notes | `SCR-NOTE-LIST`, `SCR-NOTE-EDITOR` | Một phần | Chính thức: ghi chú giữ lại, hiện ở NOTE-LIST với nhãn 'sự kiện đã xóa' (D-76, D-77); không thùng rác sự kiện. |
| `SCR-EVN-MEETING` | Chế độ họp: bấm giờ chương trình, ghi nhanh quyết định và việc | 06-calendar-notes | — | Chỉ prototype | Chế độ họp (bấm giờ, ghi nhanh quyết định/việc) là 'đề xuất sáng tạo' của prototype; không có trong SCREENS.md. Gần với họp trực tiếp (D-73). Nhãn (T205sf): thuộc lát cắt LIVE. |
| `SCR-EVN-NOTE` | Ghi chú sự kiện — tờ họp | 06-calendar-notes | `SCR-NOTE-EDITOR`, `SCR-EVT-DETAIL` | Biến thể-trạng thái | Ghi chú sự kiện = NOTE-EDITOR nguồn 'sự kiện' (D-77 mục 4), mở từ khu ghi chú của EVT-DETAIL. |
| `SCR-EVN-OFFLINE` | Ghi chú sự kiện khi ngoại tuyến | 06-calendar-notes | `SCR-NOTE-EDITOR` | Biến thể-trạng thái | Trạng thái offline của NOTE-EDITOR (US-0806). |
| `SCR-EVN-PREVIOUS` | Ghi chú lần họp trước cạnh lần này | 06-calendar-notes | `SCR-EVT-SERIES` | Một phần | Chính thức: EVT-SERIES liệt kê các lần họp kèm ghi chú các lần trước; không có màn cạnh nhau riêng. |
| `SCR-EVN-SERIES` | Các lần họp của chuỗi lặp — mỗi lần một ghi chú | 06-calendar-notes | `SCR-EVT-SERIES` | Cùng màn | Đổi khu EVN→EVT. |
| `SCR-GCAL-CONNECT` | Kết nối Lịch Google | 07-google-calendar | `SCR-GCAL-CONNECT`, `SCR-GCAL-PICK` (P) | Cùng màn | Cùng mã. Mục 'Chọn lịch muốn hiển thị' nằm trong màn này; chính thức tách sheet GCAL-PICK. |
| `SCR-GCAL-DISCONNECT` | Ngắt kết nối Lịch Google và thu hồi quyền | 07-google-calendar | `SCR-GCAL-DISCONNECT` | Cùng màn | Cùng mã. |
| `SCR-GCAL-ERROR` | Kết nối Lịch Google hết hạn hoặc lỗi | 07-google-calendar | `SCR-GCAL-CONNECT` | Biến thể-trạng thái | Trạng thái kết nối lại/hết hạn của GCAL-CONNECT (US-0904). |
| `SCR-GCAL-OVERLAY` | Lịch có lớp Google (chỉ mình tôi thấy) | 07-google-calendar | `SCR-CAL-VIEW` | Một phần | Lớp Google trong CAL-VIEW (chip, nét đứt + 'G'). |
| `SCR-NOTIF-DENIED` | Bật lại thông báo trong cài đặt máy | 08-notifications-sync | `SCR-NTF-EXPLAIN` | Biến thể-trạng thái | Trạng thái bị từ chối của NTF-EXPLAIN: dẫn tới cài đặt hệ điều hành (D-82). |
| `SCR-NOTIF-LIST` | Thông báo | 08-notifications-sync | `SCR-NTF-LIST` | Cùng màn | Đổi NOTIF→NTF. |
| `SCR-NOTIF-OSPROMPT` | Hộp thoại quyền của hệ điều hành | 08-notifications-sync | — | Chính thức là OS hoặc web | Hộp thoại quyền của hệ điều hành; không có SCR (SCREENS.md S3). |
| `SCR-NOTIF-PRIMER` | Giải thích thông báo | 08-notifications-sync | `SCR-NTF-EXPLAIN` | Cùng màn | Đổi NOTIF-PRIMER→NTF-EXPLAIN. Chính thức: chỉ hiện khi bật lời nhắc đầu tiên, không ở onboarding (D-76, D-82). |
| `SCR-NOTIF-PUSH` | Màn hình khóa: thông báo đẩy | 08-notifications-sync | — | Chính thức là OS hoặc web | Thông báo đẩy trên màn hình khóa là của hệ điều hành; chỉ có route đích ở SCR-R. Không có SCR. |
| `SCR-NOTIF-REMINDER` | Lời nhắc trước sự kiện | 08-notifications-sync | `SCR-NTF-REMIND` | Cùng màn | Đổi REMINDER→REMIND. Chính thức: 6 mốc cố định, tối đa 3, mặc định 15 phút (D-82). |
| `SCR-NOTIF-SETTINGS` | Cài đặt thông báo | 08-notifications-sync | `SCR-NTF-SETTINGS` | Cùng màn | Đổi NOTIF→NTF. Prototype có 'giờ yên lặng' không có trong story (UX-FINDINGS C3). |
| `SCR-PRIV-CONSENT` | Chia sẻ dữ liệu sử dụng | 08-notifications-sync | `SCR-ONB-CONSENT` | Cùng màn | Đã đặt sau LOGIN và trước INTRO trong luồng mở đầu (T205sf; tham số flow=onboarding); ngoài luồng mở đầu là màn xem lại. Xem lại ở SET-PRIVACY. |
| `SCR-PRIV-CRASH` | Báo lỗi không lộ nội dung | 08-notifications-sync | `SCR-ONB-CONSENT`, `SCR-SET-PRIVACY` | Một phần | US-1404 hiển thị ở ONB-CONSENT (SCR-C) và SET-PRIVACY; không màn riêng (chưa chắc). |
| `SCR-PRIV-KILLSWITCH` | Tính năng tạm thời tắt | 08-notifications-sync | `SCR-SET-PRIVACY` | Một phần | SCREENS.md gán US-1405 cho SET-PRIVACY; thực tế là banner/trạng thái tính năng tắt (chưa chắc). |
| `SCR-PRIV-MANAGE` | Quyền riêng tư và dữ liệu sử dụng | 08-notifications-sync | `SCR-SET-PRIVACY` | Cùng màn | Cùng nội dung; chú ý prototype khu 12 cũng có SCR-SET-PRIVACY khác nội dung. |
| `SCR-SYNC-CONFLICT` | Gộp thay đổi (xung đột) | 08-notifications-sync | `SCR-SYS-CONFLICT` | Cùng màn | Đổi SYNC→SYS. |
| `SCR-SYNC-LOADING` | Mở app thấy ngay dữ liệu đã lưu | 08-notifications-sync | `SCR-SYNC-STATUS` | Biến thể-trạng thái | Trạng thái 'Đang tải' của SYNC-STATUS. |
| `SCR-SYNC-NEEDNET` | Thao tác nào cần mạng | 08-notifications-sync | `SCR-SYS-NEEDNET` | Cùng màn | Đổi SYNC→SYS. |
| `SCR-SYNC-OFFLINE` | Xem dữ liệu đã tải khi ngoại tuyến | 08-notifications-sync | `SCR-SYNC-STATUS` | Biến thể-trạng thái | Trạng thái Offline của SYNC-STATUS. |
| `SCR-SYNC-PENDING` | Thay đổi chưa đồng bộ | 08-notifications-sync | `SCR-SYNC-STATUS` | Biến thể-trạng thái | Trạng thái 'chờ đồng bộ' của SYNC-STATUS. |
| `SCR-SYNC-REJECTED` | Thay đổi bị từ chối | 08-notifications-sync | `SCR-SYS-CONFLICT` | Biến thể-trạng thái | Chính thức gộp 'thay đổi chưa áp dụng được' vào SYS-CONFLICT (thẻ lý do). |
| `SCR-SYNC-STATUS` | Trung tâm đồng bộ | 08-notifications-sync | `SCR-SYNC-STATUS` | Cùng màn | Cùng mã. Chính thức: thanh nhỏ + bảng đáy 6 trạng thái, không phải 'trung tâm' nhiều màn. |
| `SCR-PLAN-CURRENT` | Gói hiện tại và giới hạn | 09-settings-plans | `SCR-PLAN-HOME` | Cùng màn | Đổi CURRENT→HOME. |
| `SCR-PLAN-LIMIT` | Chạm giới hạn gói | 09-settings-plans | `SCR-PLAN-LIMIT` | Cùng màn | Cùng mã. |
| `SCR-PLAN-MANAGE` | Điều khoản và quản lý đăng ký | 09-settings-plans | `SCR-PLAN-PICK` | Một phần | Điều khoản/quản lý đăng ký không có màn riêng (US-1304 thuộc PLAN-PICK). |
| `SCR-PLAN-RESTORE` | Khôi phục giao dịch mua | 09-settings-plans | `SCR-PLAN-PICK` | Một phần | Khôi phục giao dịch mua thuộc PLAN-PICK (US-1303). |
| `SCR-PLAN-STORE` | Thanh toán qua cửa hàng | 09-settings-plans | — | Chính thức là OS hoặc web | Bảng thanh toán của App Store/Google Play là OS; chính thức không có SCR (PLAN-PICK dẫn tới). |
| `SCR-PLAN-UPGRADE` | So sánh và chọn gói | 09-settings-plans | `SCR-PLAN-PICK` | Cùng màn | Đổi UPGRADE→PICK (giá chưa chốt, T108b). |
| `SCR-SET-ABOUT` | Trợ giúp và phiên bản | 09-settings-plans | `SCR-SET-HELP` | Cùng màn | Chính thức SET-HELP = hỗ trợ + phiên bản + điều khoản. Cẩn thận: prototype khu 12 cũng có SCR-SET-HELP khác nội dung. |
| `SCR-SET-APPEARANCE` | Giao diện sáng/tối | 09-settings-plans | `SCR-SET-THEME` | Cùng màn | Đổi APPEARANCE→THEME. |
| `SCR-SET-EXPORT` | Xuất dữ liệu không gian | 09-settings-plans | `SCR-EXPORT-HOME`, `SCR-EXPORT-STATUS` (V) | Cùng màn | Đổi SET-EXPORT→EXPORT-HOME. Prototype dùng một màn với states running/done/error; chính thức tách sheet EXPORT-STATUS. |
| `SCR-SET-HOME` | Cài đặt | 09-settings-plans | `SCR-SET-HOME` | Cùng màn | Cùng mã. Đã chỉnh theo SCREENS.md (T205sf): nhóm Tài khoản, Không gian, Thông báo, Giao diện và ngôn ngữ, Lịch, Dữ liệu và ngoại tuyến, Gói, Quyền riêng tư, Hỗ trợ; mục ngoài 1.0 gom vào nhóm "Thêm" và gắn nhãn "Sau 1.0"; thẻ sức khỏe cài đặt và cài đặt nhanh gắn nhãn "Sau 1.0". |
| `SCR-SET-LANG` | Ngôn ngữ | 09-settings-plans | `SCR-SET-LANG` | Cùng màn | Cùng mã. |
| `SCR-SET-LAYOUT` | Bố cục và xoay màn hình | 09-settings-plans | `SCR-NAV-SHELL` | Một phần | Chính thức không có màn cài đặt bố cục: thích ứng điện thoại/tablet/xoay là hành vi của NAV-SHELL (US-1203, US-1204). |
| `SCR-SET-REPORT` | Báo cáo nội dung lạm dụng | 09-settings-plans | `SCR-SET-REPORT` | Cùng màn | Cùng mã. Ưu tiên: prototype lấy từ GUIDE, chính thức Should (US-1208). |
| `SCR-SET-SHORTCUTS` | Phím tắt iPad | 09-settings-plans | `SCR-NAV-SHELL` | Một phần | SCREENS.md gán US-1209 (phím tắt iPad, Could) cho NAV-SHELL; không màn riêng. |
| `SCR-SET-TEXT` | Cỡ chữ và trợ năng | 09-settings-plans | `SCR-SET-THEME` | Một phần | Chính thức gộp cỡ chữ vào SET-THEME (US-1206). |
| `SCR-LINK-OPEN` | App mở liên kết | 10-share-links | `SCR-GATE-DENIED`, `SCR-GATE-GONE`, `SCR-INV-PREVIEW` | Một phần | Chính thức không có màn 'app mở liên kết': cổng GATE-ENTRY (FL-R1) rồi đích; không quyền → GATE-DENIED, không còn → GATE-GONE; lời mời → INV-PREVIEW. |
| `SCR-LINK-PREVIEW` | Xem trước liên kết trong chat Zalo/LINE | 10-share-links | `SCR-WEB-LANDING` | Chính thức là OS hoặc web | Thẻ xem trước trong chat Zalo/LINE do meta của trang web quyết định (US-1607), không phải màn app; SHARE-MENU nêu US-1607. |
| `SCR-LINK-PUBLIC` | Trang liên kết công khai chỉ đọc | 10-share-links | `SCR-WEB-LANDING` | Chính thức là OS hoặc web | US-1608 (Could) hiển thị ở WEB-LANDING; chính thức chỉ định nghĩa nội dung/trạng thái. |
| `SCR-LINK-WEB` | Trang đích web khi chưa cài app | 10-share-links | `SCR-WEB-LANDING` | Chính thức là OS hoặc web | Đổi LINK-WEB→WEB-LANDING; cần domain (O-04). |
| `SCR-SHARE-EVENT` | Chia sẻ sự kiện | 10-share-links | `SCR-SHARE-MENU` | Biến thể-trạng thái | SHARE-MENU dùng chung cho ghi chú và sự kiện. |
| `SCR-SHARE-INVITE` | Gửi liên kết mời qua Zalo, LINE | 10-share-links | `SCR-INV-LINK-NEW`, `SCR-INV-HOME` | Một phần | US-1603 (gửi liên kết mời qua Zalo/LINE) ở INV-LINK-NEW (SCR-C); bảng chia sẻ của hệ điều hành là OS. |
| `SCR-SHARE-NOTE` | Chia sẻ ghi chú | 10-share-links | `SCR-SHARE-MENU` | Biến thể-trạng thái | SHARE-MENU dùng chung. |
| `SCR-LIVE-BOARD` | Bảng vẽ họp trực tiếp (Vẽ & ghi) | 11-live-meeting | — | Ngoài 1.0 — theo D-73 | Bảng vẽ iPad (LS-03): để 1.1, spike T302/T309. SCREENS.md: không có SCR cho họp trực tiếp; FLOWS D-76(7): không có flow. |
| `SCR-LIVE-END` | Kết thúc họp: tóm tắt tự sinh và lưu | 11-live-meeting | — | Ngoài 1.0 — theo D-73 | Kết thúc họp, tóm tắt tự sinh (LS-07, LS-08). SCREENS.md: không có SCR cho họp trực tiếp; FLOWS D-76(7): không có flow. |
| `SCR-LIVE-HOST` | Ngăn điều khiển của điều phối | 11-live-meeting | — | Ngoài 1.0 — theo D-73 | Ngăn điều khiển điều phối (LS-06...). SCREENS.md: không có SCR cho họp trực tiếp; FLOWS D-76(7): không có flow. |
| `SCR-LIVE-JOIN` | Sảnh vào phòng họp (chọn chế độ) | 11-live-meeting | — | Ngoài 1.0 — theo D-73 | Sảnh vào phòng họp (LS-02, LS-05). SCREENS.md: không có SCR cho họp trực tiếp; FLOWS D-76(7): không có flow. |
| `SCR-LIVE-MINUTES` | Biên bản trực tiếp | 11-live-meeting | `SCR-LIVE-MINUTES` | Cùng màn | Lát cắt D-73 (LS-04), ưu tiên cắt đầu tiên; nay có SCR trong SCREENS.md (T205sf). Chi tiết đặc tả: T203f. |
| `SCR-LIVE-MODES` | Vai trò × Chế độ × Làn (giải thích tương tác) | 11-live-meeting | — | Ngoài 1.0 — theo D-73 | Vai trò × chế độ × làn (LS-02..05). SCREENS.md: không có SCR cho họp trực tiếp; FLOWS D-76(7): không có flow. |
| `SCR-LIVE-OFFLINE` | Rớt mạng giữa họp (lưu cục bộ, gộp khi có lại) | 11-live-meeting | `SCR-LIVE-OFFLINE` | Cùng màn | Lát cắt D-73 (LS-08), ưu tiên cắt đầu tiên; nay có SCR trong SCREENS.md (T205sf). Chi tiết đặc tả: T203f. |
| `SCR-LIVE-PEOPLE` | Người trong phòng họp | 11-live-meeting | — | Ngoài 1.0 — theo D-73 | Người trong phòng họp (LS-02, 05, 06, 09). SCREENS.md: không có SCR cho họp trực tiếp; FLOWS D-76(7): không có flow. |
| `SCR-LIVE-REPLAY` | Phát lại bảng họp | 11-live-meeting | — | Ngoài 1.0 — theo D-73 | Phát lại bảng (LS-03, LS-07), Could. SCREENS.md: không có SCR cho họp trực tiếp; FLOWS D-76(7): không có flow. |
| `SCR-LIVE-START` | Bắt đầu họp trực tiếp (điều phối) | 11-live-meeting | — | Ngoài 1.0 — theo D-73 | Bắt đầu họp trực tiếp (LS-01, LS-06). SCREENS.md: không có SCR cho họp trực tiếp; FLOWS D-76(7): không có flow. |
| `SCR-LIVE-TYPE` | Gõ nhanh (họp trực tiếp) | 11-live-meeting | `SCR-LIVE-TYPE` | Cùng màn | Lát cắt D-73 (LS-04), ưu tiên cắt đầu tiên; nay có SCR trong SCREENS.md (T205sf). Chi tiết đặc tả: T203f. |
| `SCR-LIVE-WATCH` | Chỉ xem và theo dõi (họp trực tiếp) | 11-live-meeting | `SCR-LIVE-WATCH` | Cùng màn | Lát cắt D-73 (LS-05), ưu tiên cắt đầu tiên; nay có SCR trong SCREENS.md (T205sf). Chi tiết đặc tả: T203f. |
| `SCR-SET-ACCOUNT` | Tài khoản (trung tâm tài khoản) | 12-settings-more | `SCR-PROF-HOME` | Ngoài 1.0 — theo D-73 | CS-10 (1.0 theo GQ-33). Chồng với PROF-HOME (hồ sơ, đăng xuất, xóa tài khoản); chính thức không có trung tâm tài khoản riêng. Chọn SET-ACCOUNT hay PROF-HOME là việc của T206/T205f. |
| `SCR-SET-APPLOCK` | Thiết lập khóa ứng dụng | 12-settings-more | — | Ngoài 1.0 — theo D-73 | CS-09 khóa app: câu hỏi còn mở theo D-73; ngoài 1.0. |
| `SCR-SET-CALENDAR` | Cài đặt lịch | 12-settings-more | `SCR-SET-CALENDAR` | Cùng màn | Lát cắt D-73 (CS-06), ưu tiên cắt đầu tiên; nay có SCR trong SCREENS.md (T205sf). Chi tiết đặc tả: T203f. |
| `SCR-SET-DEVICES` | Thiết bị đã đăng nhập | 12-settings-more | `SCR-SET-DEVICES` | Cùng màn | Lát cắt D-73 (CS-10), ưu tiên cắt đầu tiên; nay có SCR trong SCREENS.md (T205sf). Chi tiết đặc tả: T203f. |
| `SCR-SET-GESTURES` | Cử chỉ và phản hồi | 12-settings-more | — | Ngoài 1.0 — theo D-73 | CS-05, ngoài 1.0. |
| `SCR-SET-HELP` | Trợ giúp | 12-settings-more | `SCR-SET-HELP` | Cùng màn | Cùng mã. Đã chỉnh theo SCREENS.md (T205sf): Must; liên hệ, phiên bản app, điều khoản; "Có gì mới" mở SET-WHATSNEW. Tìm trong trợ giúp, tùy chỉnh lần đầu, phím tắt iPad là phần mở rộng gắn nhãn "sau 1.0". SET-ABOUT khu 09 là màn phiên bản mở từ đây. |
| `SCR-SET-LOG` | Nhật ký cài đặt | 12-settings-more | — | Ngoài 1.0 — theo D-73 | CS-13 nhật ký cài đặt, ngoài 1.0. |
| `SCR-SET-NOTES` | Cài đặt ghi chú | 12-settings-more | — | Ngoài 1.0 — theo D-73 | CS-07, ngoài 1.0. |
| `SCR-SET-OFFLINE` | Dùng khi không có mạng | 12-settings-more | `SCR-SET-OFFLINE` | Cùng màn | Lát cắt D-73 (CS-11), ưu tiên cắt đầu tiên; nay có SCR trong SCREENS.md (T205sf). Chi tiết đặc tả: T203f. |
| `SCR-SET-PERSONALIZE` | Studio giao diện | 12-settings-more | `SCR-SET-TOUCH` | Một phần | Lát cắt D-73 (CS-03): SCREENS.md có SET-TOUCH (vùng chạm); màu nhấn, mật độ, bo góc (CS-02) là mở rộng sau 1.0. |
| `SCR-SET-PRIVACY` | Dữ liệu của tôi (quyền riêng tư) | 12-settings-more | `SCR-SET-PRIVACY` | Cùng màn | Cùng mã. Đã chỉnh theo SCREENS.md (T205sf): Must; đồng ý (PRIV-MANAGE), chính sách, xem lại giới thiệu. Phần "Dữ liệu của tôi" (CS-09) gắn nhãn "đề xuất sau 1.0". |
| `SCR-SET-QUICK` | Bảng cài đặt nhanh | 12-settings-more | — | Ngoài 1.0 — theo D-73 | CS-14 (và CS-11) bảng cài đặt nhanh, ngoài 1.0. |
| `SCR-SET-REACH` | Hiệu chỉnh vùng với tới của ngón cái | 12-settings-more | `SCR-SET-TOUCH` | Một phần | Lát cắt D-73 (CS-03): SCREENS.md có SET-TOUCH (vùng chạm lớn, một tay, tay thuận); Studio giao diện/hiệu chỉnh vùng với tới là phần mở rộng ngoài SET-TOUCH. |
| `SCR-SET-REGION` | Ngôn ngữ và khu vực | 12-settings-more | `SCR-SET-REGION` | Cùng màn | Lát cắt D-73 (CS-08), ưu tiên cắt đầu tiên; nay có SCR trong SCREENS.md (T205sf). Chi tiết đặc tả: T203f. |
| `SCR-SET-SCOPES` | Phạm vi cài đặt | 12-settings-more | `SCR-SET-SCOPES` | Cùng màn | Lát cắt D-73 (CS-01), ưu tiên cắt đầu tiên; nay có SCR trong SCREENS.md (T205sf). Chi tiết đặc tả: T203f. |
| `SCR-SET-SECURITY` | Bảo mật | 12-settings-more | — | Ngoài 1.0 — theo D-73 | CS-09, còn mở. |
| `SCR-SET-SETUP` | Tùy chỉnh lần đầu | 12-settings-more | — | Ngoài 1.0 — theo D-73 | CS-14 (và CS-08, CS-03): tùy chỉnh lần đầu; ngoài 1.0 phần CS-14. |
| `SCR-SET-STORAGE` | Dung lượng trên máy | 12-settings-more | `SCR-SET-STORAGE` | Cùng màn | Lát cắt D-73 (CS-11), ưu tiên cắt đầu tiên; nay có SCR trong SCREENS.md (T205sf). Chi tiết đặc tả: T203f. |
| `SCR-SET-SYNC` | Cài đặt đồng bộ | 12-settings-more | `SCR-SET-OFFLINE` | Một phần | Lát cắt D-73 (CS-11): SCREENS.md gộp phần đồng bộ cơ bản vào SET-OFFLINE; phần còn lại gần SYNC-STATUS. |
| `SCR-SET-WHATSNEW` | Có gì mới | 12-settings-more | `SCR-SET-WHATSNEW` | Cùng màn | Lát cắt D-73 (CS-15), ưu tiên cắt đầu tiên; nay có SCR trong SCREENS.md (T205sf). Chi tiết đặc tả: T203f. |
| `SCR-SET-WSADMIN` | Cài đặt không gian (quản trị) | 12-settings-more | `SCR-SET-WSADMIN` | Cùng màn | Lát cắt D-73 (CS-12); mở từ WS-SETTINGS. Nay có SCR trong SCREENS.md (T205sf). |

## C. Bảng 2 — chính thức → prototype (95 hàng)

Cột 'Prototype tương ứng' liệt kê mã prototype kèm quan hệ (C = Cùng màn, V = Biến thể-trạng thái, P = Một phần, W = web/OS). 'chưa có' = không màn prototype nào tương ứng. Loại: P trang, S bảng đáy, D hộp thoại, OS, W web.

| Mã SCR | Tên | Loại | Prototype tương ứng | Ghi chú |
|---|---|---|---|---|
| `SCR-ACCT-DEL-CONFIRM` | Xác nhận cuối (gõ lại tên hoặc xác thực lại) | D | `SCR-AUTH-DELETE-CONFIRM` (C) |  |
| `SCR-ACCT-DEL-DONE` | Kết quả xóa (về đăng nhập kèm thông báo) | P | `SCR-AUTH-DELETE-DONE` (C) |  |
| `SCR-ACCT-DEL-INFO` | Giải thích xóa tài khoản | P | `SCR-AUTH-DELETE-INFO` (C) |  |
| `SCR-ACCT-DEL-SPACES` | Xử lý từng không gian (chuyển quyền hoặc xóa) | P | `SCR-AUTH-DELETE-OWNER` (P) | AUTH-DELETE-OWNER. |
| `SCR-ACCT-DEL-TRANSFER` | Chọn người nhận quyền chủ sở hữu khi xóa tài khoản (dùng lại MEM-TRANSFER) | S | `SCR-AUTH-DELETE-OWNER` (P), `SCR-WS-TRANSFER` (P) | Chỉ trong AUTH-DELETE-OWNER và WS-TRANSFER. |
| `SCR-AUTH-LOGIN` | Đăng nhập (Google, Apple, liên kết chính sách) | P | `SCR-AUTH-LEGAL` (P), `SCR-AUTH-LOGIN` (C), `SCR-AUTH-SESSION-EXPIRED` (V) |  |
| `SCR-CAL-VIEW` | Lịch (Ngày/Tuần/Tháng, lịch của từng người, dòng công việc) — trang chính | P | `SCR-CAL-DAY` (V), `SCR-CAL-MONTH` (V), `SCR-CAL-WEEK` (V), `SCR-DAY-DUE` (P), `SCR-GCAL-OVERLAY` (P) | CAL-DAY/WEEK/MONTH (AGENDA không có trong chính thức). |
| `SCR-CMT-MENTION` | Chọn @nhắc đến | S | `SCR-CMT-MENTION` (C) |  |
| `SCR-CMT-PANEL` | Khung và ngăn bình luận (theo ghi chú/đoạn, giải quyết) | S | `SCR-CMT-LIST` (P), `SCR-CMT-NEW` (V), `SCR-CMT-ORPHAN` (V), `SCR-CMT-THREAD` (V) | CMT-LIST/NEW/THREAD/ORPHAN. |
| `SCR-DAY-VIEW` | Ngày (tổng hợp: sự kiện, ghi chú, công việc) | P | `SCR-DAY-CANVAS` (C), `SCR-DAY-DAILY` (V), `SCR-DAY-DONE` (P), `SCR-DAY-DUE` (P) | DAY-CANVAS (đừng nhầm với CAL-DAY). |
| `SCR-EVT-DETAIL` | Chi tiết sự kiện (người tham gia, khu ghi chú; điểm vào biên bản trực tiếp LIVE-MINUTES) | P | `SCR-CAL-DELETE` (P), `SCR-CAL-EVENT` (C), `SCR-EVN-ACCESS` (P), `SCR-EVN-NOTE` (V) |  |
| `SCR-EVT-EDIT` | Tạo/Sửa sự kiện (nhanh/đầy đủ) | P | `SCR-CAL-COLOR` (P), `SCR-CAL-EDIT` (C), `SCR-CAL-LOCATION` (P), `SCR-CAL-OFFLINE` (V), `SCR-CAL-QUICK` (V), `SCR-CAL-TIME` (P) | CAL-EDIT, CAL-QUICK và các ô thành phần (màu, địa điểm, giờ). |
| `SCR-EVT-PEOPLE` | Chọn người tham gia | S | `SCR-CAL-INVITEES` (C) |  |
| `SCR-EVT-REPEAT` | Lặp lại | S | `SCR-CAL-REPEAT` (C) |  |
| `SCR-EVT-SCOPE` | Hỏi phạm vi sửa/xóa (chỉ lần này, các lần sau, cả chuỗi) | D | `SCR-CAL-DELETE` (P), `SCR-CAL-EDIT` (P) | Chỉ trong CAL-DELETE (sự kiện lặp); prototype chưa có dialog hỏi phạm vi cho SỬA. |
| `SCR-EVT-SERIES` | Danh sách lần họp của chuỗi (ghi chú các lần trước) | P | `SCR-EVN-PREVIOUS` (P), `SCR-EVN-SERIES` (C) |  |
| `SCR-EVT-TZ` | Chọn múi giờ | S | `SCR-CAL-TZ` (C) |  |
| `SCR-EXPORT-HOME` | Xuất dữ liệu không gian | P | `SCR-SET-EXPORT` (C) |  |
| `SCR-EXPORT-STATUS` | Trạng thái xuất (đang chuẩn bị, tải xuống) | S | `SCR-SET-EXPORT` (V) |  |
| `SCR-GATE-DENIED` | Không có quyền (không lộ tiêu đề/nội dung) | P | `SCR-LINK-OPEN` (P) | Chỉ là trạng thái no-permission của LINK-OPEN; chưa có màn riêng đủ 'Dùng tài khoản khác'. |
| `SCR-GATE-GONE` | Nội dung không còn (đã xóa hoặc thu hồi) | P | `SCR-LINK-OPEN` (P) | Chỉ là trạng thái not-found/trash của LINK-OPEN. |
| `SCR-GCAL-CONNECT` | Kết nối Lịch Google (giải thích, trạng thái, kết nối lại, ngắt) | P | `SCR-GCAL-CONNECT` (C), `SCR-GCAL-ERROR` (V) |  |
| `SCR-GCAL-DISCONNECT` | Xác nhận ngắt kết nối | D | `SCR-GCAL-DISCONNECT` (C) |  |
| `SCR-GCAL-PICK` | Chọn lịch Google để hiển thị | S | `SCR-GCAL-CONNECT` (P) | Chưa có sheet chọn lịch Google riêng; chỉ có chip/lớp trong GCAL-OVERLAY. |
| `SCR-INV-EMAIL` | Mời bằng email | S | `SCR-WS-INVITE` (P) |  |
| `SCR-INV-HOME` | Mời thành viên (chọn cách: liên kết, email) | S | `SCR-WS-INVITE` (P), `SCR-SHARE-INVITE` (P) |  |
| `SCR-INV-INVALID` | Lời mời không dùng được (hết hạn, thu hồi, đầy) | P | `SCR-WS-JOIN` (P) | Là trạng thái expired/revoked của WS-JOIN; prototype không tách và không có 'hết lượt/email khác/không tìm thấy' riêng. |
| `SCR-INV-JOIN` | Dán liên kết/mã mời | S | `SCR-AUTH-WELCOME-CHOICE` (P), `SCR-WS-SWITCHER` (P) | Chỉ là phần trong WS-SWITCHER và AUTH-WELCOME-CHOICE; chưa có sheet 'Dán liên kết/mã' riêng. |
| `SCR-INV-LINK-NEW` | Tạo liên kết mời (vai trò, hạn, số lần dùng) | S | `SCR-WS-INVITE-LINKS` (P), `SCR-WS-INVITE` (P), `SCR-SHARE-INVITE` (P) |  |
| `SCR-INV-LINKS` | Danh sách liên kết mời (thu hồi) | P | `SCR-WS-INVITE-LINKS` (P) |  |
| `SCR-INV-PENDING` | Lời mời đang chờ (gửi lại, hủy) | P | `SCR-WS-INVITE` (P) | Chỉ là phần trong WS-INVITE (không có danh sách 'Đang chờ' với gửi lại/hủy riêng). |
| `SCR-INV-PREVIEW` | Xem trước lời mời (tên không gian, người mời, vai trò) và Tham gia | P | `SCR-WS-JOIN` (P), `SCR-LINK-OPEN` (P) |  |
| `SCR-LIVE-MINUTES` | Biên bản trực tiếp (các dòng Quyết định / Công việc / Ghi chú / Câu hỏi, ai đang gõ, người thêm vào) | P | `SCR-LIVE-MINUTES` (C) |  |
| `SCR-LIVE-OFFLINE` | Mất mạng giữa họp (lưu cục bộ, gộp khi có lại, nhãn "bản cũ lúc…" cho người xem) | S | `SCR-LIVE-OFFLINE` (C) |  |
| `SCR-LIVE-TYPE` | Gõ nhanh một tay trên điện thoại (chọn loại dòng, nhập, gửi) | S | `SCR-LIVE-TYPE` (C) |  |
| `SCR-LIVE-WATCH` | Chỉ xem và theo dõi người trình bày (nút quay về chỗ trình bày) | P | `SCR-LIVE-WATCH` (C) |  |
| `SCR-MEM-DETAIL` | Chi tiết thành viên | S | `SCR-WS-MEMBER-DETAIL` (P), `SCR-WS-TRANSFER` (P) |  |
| `SCR-MEM-LIST` | Thành viên (danh sách, vai trò, Đang chờ) | P | `SCR-WS-MEMBERS` (C) |  |
| `SCR-MEM-REMOVE` | Xác nhận xóa thành viên / rời không gian | D | `SCR-WS-LEAVE` (V), `SCR-WS-MEMBER-DETAIL` (P) | WS-LEAVE (rời) và nút xóa trong WS-MEMBER-DETAIL. |
| `SCR-MEM-ROLE` | Chọn vai trò | S | `SCR-WS-MEMBER-DETAIL` (P), `SCR-WS-ROLES` (P) | Chỉ trong WS-MEMBER-DETAIL và WS-ROLES (ma trận). |
| `SCR-MEM-TRANSFER` | Xác nhận chuyển quyền chủ sở hữu | D | `SCR-WS-TRANSFER-CONFIRM` (C) |  |
| `SCR-NAV-SHELL` | Khung điều hướng (thanh dưới / thanh bên, bộ chuyển không gian). **Đã có trong khung Flutter (T153)** | P | **chưa có** (gần đúng: `SCR-NOTE-QUICK`, `SCR-SET-LAYOUT`, `SCR-SET-SHORTCUTS`) | Chỉ có shell trong core.js (không là màn trong manifest); SET-LAYOUT và NOTE-QUICK chạm một phần. Cần dựng/đối chiếu ở T205f. |
| `SCR-NOTE-ATTACH` | Chọn ảnh/tệp (đích OS) + trạng thái tải lên | S | `SCR-NOTE-ATTACH` (C), `SCR-NOTE-IMAGE` (P) |  |
| `SCR-NOTE-EDITOR` | Trình soạn ghi chú (có chế độ chỉ đọc, banner ngoại tuyến, hiện diện) — dùng chung cho ghi chú thường, ghi chú sự kiện và ghi chú hằng ngày | P | `SCR-NOTE-IMAGE` (P), `SCR-EDIT-IME` (V), `SCR-EDIT-LONG` (V), `SCR-EDIT-NOTE` (C), `SCR-EDIT-OFFLINE` (V), `SCR-EDIT-PRESENCE` (V), `SCR-EDIT-READONLY` (V), `SCR-DAY-DAILY` (V), `SCR-DAY-DONE` (P), `SCR-EVN-DELETED` (P), `SCR-EVN-NOTE` (V), `SCR-EVN-OFFLINE` (V) | Prototype tách thành 17+ màn (EDIT-*, EVN-*, DAY-DAILY...); chính thức một màn nhiều trạng thái. |
| `SCR-NOTE-FOLDERS` | Thư mục (xem, tạo, đổi tên, chuyển ghi chú vào) | S | `SCR-NOTE-FOLDERS` (C) |  |
| `SCR-NOTE-LIST` | Danh sách ghi chú (sắp xếp, ghim theo từng người US-0309, lọc thư mục US-0307/thẻ US-0308) | P | `SCR-NOTE-LIST` (C), `SCR-EVN-DELETED` (P) |  |
| `SCR-NOTE-MENU` | Menu ghi chú (chia sẻ, phiên bản, thùng rác, thẻ, thư mục, ghim) | S | `SCR-NOTE-ACTIONS` (C) | NOTE-ACTIONS. |
| `SCR-NOTE-NEW` | Ghi chú mới (trống hoặc chọn mẫu) | S | `SCR-NOTE-NEW` (C), `SCR-NOTE-QUICK` (P), `SCR-NOTE-TEMPLATES` (P) |  |
| `SCR-NOTE-PURGE` | Xác nhận xóa vĩnh viễn | D | `SCR-NOTE-TRASH` (P) | Chỉ là phần trong NOTE-TRASH; chưa có dialog xóa vĩnh viễn riêng. |
| `SCR-NOTE-SHARETARGET` | Chọn đích khi nhận từ share sheet của hệ điều hành | S | `SCR-NOTE-SHARE-IN` (C) | NOTE-SHARE-IN. |
| `SCR-NOTE-TAGS` | Chọn thẻ / quản lý thẻ | S | `SCR-NOTE-TAGS` (C) |  |
| `SCR-NOTE-TRASH` | Thùng rác (khôi phục, xóa vĩnh viễn) | P | `SCR-NOTE-TRASH` (C) |  |
| `SCR-NTF-EXPLAIN` | Giải thích trước khi xin quyền thông báo | S | `SCR-NOTIF-DENIED` (V), `SCR-NOTIF-PRIMER` (C) | NOTIF-PRIMER và NOTIF-DENIED. |
| `SCR-NTF-LIST` | Danh sách thông báo (chưa đọc, đánh dấu đã đọc) | P | `SCR-NOTIF-LIST` (C) |  |
| `SCR-NTF-REMIND` | Chọn lời nhắc (trước bao lâu) | S | `SCR-NOTIF-REMINDER` (C) |  |
| `SCR-NTF-SETTINGS` | Cài đặt thông báo (theo loại, theo không gian) | P | `SCR-NOTIF-SETTINGS` (C) |  |
| `SCR-ONB-CHOOSE` | Chọn Tạo không gian / Tham gia bằng liên kết (cũng là trạng thái "chưa có không gian") | P | `SCR-AUTH-WELCOME-CHOICE` (C) |  |
| `SCR-ONB-CONSENT` | Đồng ý thu dữ liệu sử dụng | P | `SCR-PRIV-CONSENT` (C), `SCR-PRIV-CRASH` (P) |  |
| `SCR-ONB-INTRO` | Giới thiệu 2–3 bước | P | `SCR-AUTH-INTRO` (C) |  |
| `SCR-ONB-WELCOME` | Chào, có nút đổi ngôn ngữ (không có bước chọn ngôn ngữ riêng) | P | `SCR-AUTH-LANG` (C) |  |
| `SCR-PLAN-HOME` | Gói và giới hạn đang dùng | P | `SCR-PLAN-CURRENT` (C) |  |
| `SCR-PLAN-LIMIT` | Hộp chạm giới hạn gói (giải thích, nâng cấp) | D | `SCR-PLAN-LIMIT` (C) |  |
| `SCR-PLAN-PICK` | Chọn gói (giá chưa chốt, T108b) | P | `SCR-PLAN-MANAGE` (P), `SCR-PLAN-RESTORE` (P), `SCR-PLAN-UPGRADE` (C) | PLAN-UPGRADE (+ MANAGE, RESTORE). |
| `SCR-PROF-HOME` | Hồ sơ (tên, ảnh, email chỉ đọc, phương thức đăng nhập) | P | `SCR-AUTH-PROFILE` (C), `SCR-SET-ACCOUNT` (X) |  |
| `SCR-PROF-SIGNOUT` | Xác nhận đăng xuất (cảnh báo thay đổi chưa đồng bộ) | D | `SCR-AUTH-LOGOUT` (C) |  |
| `SCR-SET-CALENDAR` | Lịch (ngày đầu tuần Hai/Chủ nhật, thời lượng mặc định, lời nhắc mặc định, giờ làm việc) | P | `SCR-SET-CALENDAR` (C) |  |
| `SCR-SET-DEVICES` | Thiết bị đã đăng nhập (thiết bị này, đăng xuất từ xa kèm xác nhận) | P | `SCR-SET-DEVICES` (C) |  |
| `SCR-SET-HELP` | Hỗ trợ (trung tâm trợ giúp, liên hệ, phiên bản app, điều khoản; "Có gì mới" mở SET-WHATSNEW) | P | `SCR-AUTH-LEGAL` (P), `SCR-SET-ABOUT` (C), `SCR-SET-HELP` (C) |  |
| `SCR-SET-HOME` | Cài đặt (nhóm: Tài khoản, Không gian, Thông báo, Giao diện và ngôn ngữ, Lịch, Dữ liệu và ngoại tuyến, Gói, Quyền riêng tư, Hỗ trợ; nhãn phạm vi theo CS-01) | P | `SCR-SET-HOME` (C) | Cùng mã; prototype có nhóm 1.1. |
| `SCR-SET-LANG` | Ngôn ngữ (vi, en, ja) | P | `SCR-SET-LANG` (C) |  |
| `SCR-SET-OFFLINE` | Dùng khi không có mạng (chỉ Wi-Fi, tải trước, tiết kiệm dữ liệu; gộp phần đồng bộ cơ bản của SET-SYNC) | P | `SCR-SET-SYNC` (P), `SCR-SET-OFFLINE` (C) |  |
| `SCR-SET-PRIVACY` | Quyền riêng tư và dữ liệu (đồng ý, chính sách, xem lại giới thiệu) | P | `SCR-PRIV-CRASH` (P), `SCR-PRIV-KILLSWITCH` (P), `SCR-PRIV-MANAGE` (C), `SCR-SET-PRIVACY` (C) |  |
| `SCR-SET-REGION` | Ngôn ngữ và khu vực (định dạng ngày, 12/24 giờ, múi giờ thứ hai; dòng Ngôn ngữ mở SET-LANG) | P | `SCR-SET-REGION` (C) |  |
| `SCR-SET-REPORT` | Báo cáo nội dung lạm dụng | S | `SCR-SET-REPORT` (C) |  |
| `SCR-SET-SCOPES` | Phạm vi cài đặt (giải thích Tài khoản / Máy này / Không gian; nhãn phạm vi hiện trên từng cài đặt) | P | `SCR-SET-SCOPES` (C) |  |
| `SCR-SET-STORAGE` | Dung lượng trên máy (dữ liệu đã tải, xóa bộ nhớ đệm) | P | `SCR-SET-STORAGE` (C) |  |
| `SCR-SET-THEME` | Giao diện (sáng/tối/theo máy, cỡ chữ) | P | `SCR-SET-APPEARANCE` (C), `SCR-SET-TEXT` (P) | SET-APPEARANCE (+ SET-TEXT cỡ chữ). |
| `SCR-SET-TOUCH` | Vùng chạm lớn, chế độ một tay, tay thuận (trong prototype nằm ở SET-PERSONALIZE/SET-REACH) | P | `SCR-SET-REACH` (P), `SCR-SET-PERSONALIZE` (P) |  |
| `SCR-SET-WHATSNEW` | Có gì mới (danh sách thay đổi theo phiên bản); mở từ SET-HELP | P | `SCR-SET-WHATSNEW` (C) |  |
| `SCR-SET-WSADMIN` | Cài đặt không gian cho quản trị (vai trò mặc định người được mời, liên kết công khai, giữ thùng rác); mở từ WS-SETTINGS | P | `SCR-SET-WSADMIN` (C) |  |
| `SCR-SHARE-MENU` | Chia sẻ liên kết ghi chú/sự kiện (ai mở được, sao chép) | S | `SCR-SHARE-EVENT` (V), `SCR-SHARE-NOTE` (V) | SHARE-NOTE và SHARE-EVENT. |
| `SCR-SRCH-HOME` | Tìm kiếm chung (hai tab: Ghi chú, Sự kiện; bộ lọc "chỉ lịch" thay cho màn tìm sự kiện riêng; gợi ý tìm gần đây). Đã có bản prototype (T205sf) | P | `SCR-SRCH-HOME` (C) |  |
| `SCR-SYNC-STATUS` | Trạng thái đồng bộ (thanh nhỏ + chi tiết: số thay đổi chờ, lần cuối) | S | `SCR-SYNC-LOADING` (V), `SCR-SYNC-OFFLINE` (V), `SCR-SYNC-PENDING` (V), `SCR-SYNC-STATUS` (C) |  |
| `SCR-SYS-CONFLICT` | Xử lý xung đột (hiếm) | P | `SCR-SYNC-CONFLICT` (C), `SCR-SYNC-REJECTED` (V) |  |
| `SCR-SYS-NEEDNET` | Hộp "cần có mạng" (dùng chung cho việc loại (b) FL-R3) | D | `SCR-EDIT-OFFLINE` (V), `SCR-CAL-OFFLINE` (V), `SCR-SYNC-NEEDNET` (C) | SYNC-NEEDNET. |
| `SCR-TASK-ASSIGN` | Chọn người được giao và hạn | S | `SCR-DAY-ASSIGN` (C) |  |
| `SCR-VER-LIST` | Lịch sử phiên bản | P | `SCR-VER-LIST` (C), `SCR-VER-NAME` (P), `SCR-VER-SCRUB` (P) |  |
| `SCR-VER-RESTORE` | Xác nhận khôi phục (cần mạng, D-48) | D | `SCR-VER-RESTORE` (C) |  |
| `SCR-VER-VIEW` | Xem và so sánh phiên bản | P | `SCR-VER-COMPARE` (P), `SCR-VER-SCRUB` (P), `SCR-VER-VIEW` (C) |  |
| `SCR-WEB-DELETE` | Yêu cầu xóa tài khoản qua web | W | `SCR-AUTH-WEB-DELETE` (W) | AUTH-WEB-DELETE; loại W. |
| `SCR-WEB-LANDING` | Trang đích liên kết (mở app, hoặc đi cửa hàng; hiển thị ít thông tin nếu chưa đăng nhập) | W | `SCR-LINK-PREVIEW` (W), `SCR-LINK-PUBLIC` (W), `SCR-LINK-WEB` (W) | LINK-WEB (+ LINK-PREVIEW, LINK-PUBLIC); loại W. |
| `SCR-WS-CREATE` | Tạo không gian | P | `SCR-WS-CREATE` (C) |  |
| `SCR-WS-DELETE` | Xác nhận xóa không gian (hậu quả, gõ lại tên) | D | `SCR-WS-DELETE` (C) |  |
| `SCR-WS-SETTINGS` | Cài đặt không gian (tên, mã nhận diện, mời, thành viên, xuất, xóa) | P | `SCR-WS-SETTINGS` (C) |  |
| `SCR-WS-SWITCH` | Bộ chuyển không gian (danh sách, Tạo, Tham gia) | S | `SCR-WS-SWITCHER` (C) | WS-SWITCHER (đổi tên). |

### C.1. Khoảng trống thật (chính thức chưa có màn nào tương ứng trong prototype)

- `SCR-NAV-SHELL` — Khung điều hướng (thanh dưới / thanh bên, bộ chuyển không gian) (P). Chỉ có shell trong core.js (không là màn trong manifest); SET-LAYOUT và NOTE-QUICK chạm một phần. Cần dựng/đối chiếu ở T205f. (SCREENS.md ghi "đã có trong khung Flutter (T153)".)

### C.2. Chưa có màn riêng (chỉ nằm bên trong màn prototype khác)

- `SCR-ACCT-DEL-SPACES` — Xử lý từng không gian (chuyển quyền hoặc xóa) (P): `SCR-AUTH-DELETE-OWNER`.
- `SCR-ACCT-DEL-TRANSFER` — Chọn người nhận quyền chủ sở hữu khi xóa tài khoản (dùng lại MEM-TRANSFER) (S): `SCR-AUTH-DELETE-OWNER`, `SCR-WS-TRANSFER`.
- `SCR-MEM-DETAIL` — Chi tiết thành viên (S): `SCR-WS-MEMBER-DETAIL`, `SCR-WS-TRANSFER`.
- `SCR-MEM-ROLE` — Chọn vai trò (S): `SCR-WS-MEMBER-DETAIL`, `SCR-WS-ROLES`.
- `SCR-INV-HOME` — Mời thành viên (chọn cách: liên kết, email) (S): `SCR-WS-INVITE`, `SCR-SHARE-INVITE`.
- `SCR-INV-LINK-NEW` — Tạo liên kết mời (vai trò, hạn, số lần dùng) (S): `SCR-WS-INVITE-LINKS`, `SCR-WS-INVITE`, `SCR-SHARE-INVITE`.
- `SCR-INV-LINKS` — Danh sách liên kết mời (thu hồi) (P): `SCR-WS-INVITE-LINKS`.
- `SCR-INV-EMAIL` — Mời bằng email (S): `SCR-WS-INVITE`.
- `SCR-INV-PENDING` — Lời mời đang chờ (gửi lại, hủy) (P): `SCR-WS-INVITE`.
- `SCR-INV-JOIN` — Dán liên kết/mã mời (S): `SCR-AUTH-WELCOME-CHOICE`, `SCR-WS-SWITCHER`.
- `SCR-INV-PREVIEW` — Xem trước lời mời (tên không gian, người mời, vai trò) và Tham gia (P): `SCR-WS-JOIN`, `SCR-LINK-OPEN`.
- `SCR-INV-INVALID` — Lời mời không dùng được (hết hạn, thu hồi, đầy) (P): `SCR-WS-JOIN`.
- `SCR-NOTE-PURGE` — Xác nhận xóa vĩnh viễn (D): `SCR-NOTE-TRASH`.
- `SCR-EVT-SCOPE` — Hỏi phạm vi sửa/xóa (chỉ lần này, các lần sau, cả chuỗi) (D): `SCR-CAL-DELETE`, `SCR-CAL-EDIT`.
- `SCR-GCAL-PICK` — Chọn lịch Google để hiển thị (S): `SCR-GCAL-CONNECT`.
- `SCR-GATE-DENIED` — Không có quyền (không lộ tiêu đề/nội dung) (P): `SCR-LINK-OPEN`.
- `SCR-GATE-GONE` — Nội dung không còn (đã xóa hoặc thu hồi) (P): `SCR-LINK-OPEN`.
- `SCR-SET-TOUCH` — Vùng chạm lớn, chế độ một tay, tay thuận (P): `SCR-SET-PERSONALIZE`, `SCR-SET-REACH` (lát cắt D-73, CS-03; prototype nằm ở hai màn mở rộng).

## D. Khác biệt cấu trúc quan trọng

- **Mã trùng chữ nhưng không chắc cùng nghĩa.** 36 mã giống hệt ở cả hai hệ. Ba mã nhạy nhất `SCR-SET-HOME`, `SCR-SET-PRIVACY`, `SCR-SET-HELP` đã được chỉnh theo SCREENS.md ở T205sf (nhóm đúng danh sách; đồng ý + chính sách + xem lại giới thiệu; liên hệ + phiên bản + điều khoản), phần mở rộng của SETTINGS.md gắn nhãn "Sau 1.0" hoặc gom vào nhóm "Thêm". Bản gần chính thức của hai mã sau trước đây là `SCR-PRIV-MANAGE` và `SCR-SET-ABOUT` (nay là màn con).
- **Tên khu khác.** Prototype AUTH-* gồm cả onboarding (→ ONB-*), hồ sơ/đăng xuất (→ PROF-*), xóa tài khoản (→ ACCT-DEL-*) và trang web xóa (→ WEB-DELETE); WS-* gồm cả thành viên (→ MEM-*) và lời mời (→ INV-*); EDIT-* → NOTE-EDITOR, CAL-* (sự kiện) → EVT-*, EVN-*/DAY-* → NOTE-EDITOR/EVT-*/TASK-*/DAY-VIEW, NOTIF-* → NTF-*, SYNC-* → SYNC/SYS-*, LINK-* → WEB-LANDING/GATE-*. Đổi tên lẻ: SWITCHER→SWITCH, ACTIONS→MENU, APPEARANCE→THEME, REMINDER→REMIND, EXPORT→EXPORT-HOME.
- **Prototype tách màn theo trạng thái, chính thức gộp.** Ví dụ CAL-DAY/WEEK/MONTH → CAL-VIEW; EDIT-IME/LONG/OFFLINE/PRESENCE/READONLY, EVN-NOTE/OFFLINE, DAY-DAILY → SCR-NOTE-EDITOR (một màn ba nguồn, D-77 mục 4); CMT-LIST/NEW/THREAD/ORPHAN → CMT-PANEL; SYNC-LOADING/OFFLINE/PENDING → SYNC-STATUS. Khi dựng Flutter (T205f) dùng trạng thái (FL-R2), không dựng 164 màn.
- **Thứ tự mở đầu.** Đã khớp SCREENS.md ở T205sf: SPLASH (màn khởi động của hệ điều hành, prototype chỉ mô phỏng, có nhãn) → WELCOME (SCR-AUTH-LANG, ID giữ nguyên; nút đổi ngôn ngữ vi/en/ja) → LOGIN → CONSENT (SCR-PRIV-CONSENT, tham số `flow=onboarding`) → INTRO → CHOOSE (SCR-AUTH-WELCOME-CHOICE). Màn chọn ngôn ngữ riêng đã bỏ.
- **Tab Lịch/Ghi chú và tìm kiếm.** Chính thức: thanh dưới Lịch, Ghi chú, Thông báo, Cài đặt; Lịch mặc định chế độ Ngày (CAL-VIEW); tìm kiếm chung SCR-SRCH-HOME hai tab. Prototype (T205sf): đã gộp NOTE-SEARCH và CAL-SEARCH vào SCR-SRCH-HOME (hai tab, chip "Chỉ lịch"); CAL-AGENDA vẫn còn, ghi nhãn "sau 1.0 (không có story E07)".
- **Thông báo.** NTF-LIST là tab riêng (hoặc chuông nếu cắt US-1009). NOTIF-PRIMER và NOTIF-DENIED đều thuộc NTF-EXPLAIN; NOTIF-OSPROMPT, NOTIF-PUSH là OS, không có SCR. Chính thức xin quyền khi bật lời nhắc đầu tiên (D-76, D-82); prototype có thêm 'giờ yên lặng' ngoài story.
- **Đồng bộ.** Prototype 7 màn SYNC-*; chính thức 3 mã: SYNC-STATUS (thanh nhỏ + bảng đáy 6 trạng thái), SYS-NEEDNET, SYS-CONFLICT (gồm cả 'bị từ chối'). Prefix đổi SYNC→SYS cho hai mã sau.
- **Không có SCR cho NAV-SHELL trong prototype; bố cục khác.** Chính thức có SCR-NAV-SHELL (thanh dưới/thanh bên, master-detail ≥840dp, ADR-0012); prototype dựng shell trong `core.js` và đưa SET-LAYOUT, SET-SHORTCUTS thành trang cài đặt. Sheet loại S của chính thức thành hộp thoại giữa ở expanded; prototype chỉ có `body.wide` từ 840dp.
- **Họp trực tiếp và cài đặt mở rộng.** SCREENS.md (cập nhật T205sf) đã thêm SCR cho lát cắt D-73: LIVE-MINUTES, LIVE-TYPE, LIVE-WATCH, LIVE-OFFLINE (LS-04/05/08) và SET-SCOPES, SET-TOUCH, SET-CALENDAR, SET-REGION, SET-DEVICES, SET-STORAGE, SET-OFFLINE, SET-WSADMIN, SET-WHATSNEW (CS-01, 03, 06, 08, 10, 11, 12, 15), nhãn "lát cắt D-73, ưu tiên cắt đầu tiên". Còn ngoài SCREENS.md (8 màn LIVE-* còn lại: BOARD, END, HOST, JOIN, MODES, PEOPLE, REPLAY, START; 7 màn cài đặt mở rộng; SET-ACCOUNT chồng PROF-HOME) là ngoài 1.0 mặc định (D-73), gắn nhãn "Sau 1.0" trong SET-HOME.
- **Lệch mã story trong SCREENS.md (không phải prototype).** SCREENS.md gán NOTE-FOLDERS = US-0308 và NOTE-TAGS = US-0309; theo `docs/product/stories/E03.md` US-0307 là Thư mục, US-0308 là Thẻ, US-0309 là Ghim. Mã story của prototype (0307 thư mục, 0308 thẻ) đúng; ghi nhận để sửa ở SCREENS.md (không sửa trong phiên này).

## E. Việc đề xuất cho T205f / T206

- T205f: dùng mã chính thức làm khóa route/widget key; coi Bảng 1 là bảng tra khi lấy bố cục từ prototype (mỗi màn Flutter ghi `legacyProto: SCR-…` trong chú thích, không giữ mã cũ làm khóa).
- T205f: dựng các màn chính thức chưa có trong prototype trước G2 (xem C.1 và C.2): ưu tiên SCR-NAV-SHELL, SCR-INV-JOIN, SCR-INV-PENDING, SCR-INV-INVALID, SCR-MEM-ROLE, SCR-NOTE-PURGE, SCR-EVT-SCOPE (cho sửa), SCR-GCAL-PICK, SCR-GATE-DENIED/GONE.
- Đã giải quyết ở T205sf: các màn lát cắt D-73 nay có SCR trong SCREENS.md; đặc tả chi tiết là việc của T203f/T206.
- T206: chốt thuật ngữ/chuỗi theo mã chính thức; gom các biến thể prototype thành khóa chuỗi theo trạng thái (note.editor.*, sync.status.*), không theo màn prototype.
- Đã xử lý ở T205sf: CAL-SEARCH gộp vào SRCH-HOME; WS-OWNERLESS bỏ (trạng thái lỗi `noowner` trong WS-SETTINGS, không có nút tự nhận quyền, theo team lead 2026-10-27, trái GQ-21); CAL-AGENDA ghi nhãn "sau 1.0 (không có story E07)"; EVN-MEETING ghi nhãn "thuộc lát cắt LIVE".
- Quy trình: chạy `python3 design/prototype/tools/check_mapping.py --screens <SCREENS.md>` mỗi khi manifest hoặc SCREENS.md đổi; nếu thêm màn prototype hoặc mã SCR mới thì cập nhật MAPPING.md.
