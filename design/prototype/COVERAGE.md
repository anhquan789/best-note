# COVERAGE — độ phủ user story của prototype

> Sinh tự động bởi `tools/build_manifest.py`. 162 màn hình · 143/145 story có màn hình.

## Story chưa có màn hình

- US-1502 — Chỉ thành viên có quyền mới đọc và ghi được dữ liệu của không gian (E15, Must)
- US-1503 — Sao lưu và khôi phục dữ liệu khi có sự cố (E15, Must)

## Mã US không tồn tại

- SCR-SET-GESTURES: NFR-020
- SCR-SET-REACH: NFR-020

## Đề xuất mới (mã LS-xx, CS-xx, chưa nằm trong PRD/story)

- CS-01: SCR-SET-HOME, SCR-SET-ACCOUNT, SCR-SET-APPLOCK, SCR-SET-CALENDAR, SCR-SET-GESTURES, SCR-SET-LOG, SCR-SET-NOTES, SCR-SET-OFFLINE, SCR-SET-PERSONALIZE, SCR-SET-PRIVACY, SCR-SET-REACH, SCR-SET-REGION, SCR-SET-SCOPES, SCR-SET-SECURITY, SCR-SET-STORAGE, SCR-SET-SYNC, SCR-SET-WSADMIN
- CS-02: SCR-SET-PERSONALIZE
- CS-03: SCR-SET-PERSONALIZE, SCR-SET-REACH, SCR-SET-SETUP
- CS-04: SCR-SET-REACH
- CS-05: SCR-SET-GESTURES
- CS-06: SCR-SET-CALENDAR
- CS-07: SCR-SET-NOTES
- CS-08: SCR-SET-REGION, SCR-SET-SETUP
- CS-09: SCR-SET-APPLOCK, SCR-SET-PRIVACY, SCR-SET-SECURITY
- CS-10: SCR-SET-ACCOUNT, SCR-SET-DEVICES
- CS-11: SCR-SET-OFFLINE, SCR-SET-QUICK, SCR-SET-STORAGE, SCR-SET-SYNC
- CS-12: SCR-SET-WSADMIN
- CS-13: SCR-SET-HOME, SCR-SET-LOG
- CS-14: SCR-SET-HOME, SCR-SET-QUICK, SCR-SET-SETUP
- CS-15: SCR-SET-HOME, SCR-SET-HELP, SCR-SET-WHATSNEW
- LS-01: SCR-LIVE-HOST, SCR-LIVE-START
- LS-02: SCR-LIVE-JOIN, SCR-LIVE-MODES, SCR-LIVE-PEOPLE, SCR-LIVE-TYPE, SCR-LIVE-WATCH
- LS-03: SCR-LIVE-BOARD, SCR-LIVE-MODES, SCR-LIVE-REPLAY
- LS-04: SCR-LIVE-MINUTES, SCR-LIVE-MODES, SCR-LIVE-TYPE
- LS-05: SCR-LIVE-JOIN, SCR-LIVE-MODES, SCR-LIVE-PEOPLE, SCR-LIVE-WATCH
- LS-06: SCR-LIVE-BOARD, SCR-LIVE-HOST, SCR-LIVE-PEOPLE, SCR-LIVE-START
- LS-07: SCR-LIVE-END, SCR-LIVE-HOST, SCR-LIVE-MINUTES, SCR-LIVE-REPLAY
- LS-08: SCR-LIVE-BOARD, SCR-LIVE-END, SCR-LIVE-MINUTES, SCR-LIVE-OFFLINE, SCR-LIVE-TYPE, SCR-LIVE-WATCH
- LS-09: SCR-LIVE-BOARD, SCR-LIVE-HOST, SCR-LIVE-PEOPLE, SCR-LIVE-WATCH
- LS-10: SCR-LIVE-WATCH

## Link `data-go` hỏng

- (không có)

## Bảng story → màn hình

| Story | Tên | Epic | Màn hình |
|---|---|---|---|
| US-0101 | Đăng nhập bằng Google | E01 | SCR-AUTH-LOGIN |
| US-0102 | Đăng nhập bằng Sign in with Apple trên iPhone và iPad | E01 | SCR-AUTH-LOGIN |
| US-0103 | Đăng nhập bằng Sign in with Apple trên Android | E01 | SCR-AUTH-LOGIN |
| US-0104 | Xem và sửa hồ sơ | E01 | SCR-AUTH-PROFILE, SCR-SET-ACCOUNT |
| US-0105 | Đăng xuất | E01 | SCR-AUTH-LOGOUT, SCR-SET-ACCOUNT, SCR-SET-APPLOCK, SCR-SET-DEVICES |
| US-0106 | Giữ đăng nhập khi mở lại app, kể cả khi ngoại tuyến | E01 | SCR-AUTH-SESSION-EXPIRED, SCR-AUTH-SPLASH |
| US-0107 | Xóa tài khoản trong app | E01 | SCR-AUTH-DELETE-CONFIRM, SCR-AUTH-DELETE-DONE, SCR-AUTH-DELETE-INFO, SCR-SET-ACCOUNT, SCR-SET-PRIVACY |
| US-0108 | Yêu cầu xóa tài khoản qua trang web | E01 | SCR-AUTH-WEB-DELETE |
| US-0109 | Xử lý không gian làm việc khi chủ sở hữu xóa tài khoản | E01 | SCR-AUTH-DELETE-OWNER, SCR-AUTH-WEB-DELETE, SCR-WS-TRANSFER-CONFIRM, SCR-WS-TRANSFER |
| US-0110 | Thu hồi liên kết đăng nhập khi xóa tài khoản | E01 | SCR-AUTH-DELETE-CONFIRM, SCR-AUTH-DELETE-DONE |
| US-0111 | Xem chính sách quyền riêng tư, điều khoản và hỗ trợ | E01 | SCR-AUTH-LEGAL, SCR-AUTH-LOGIN, SCR-SET-ABOUT, SCR-SET-HELP, SCR-SET-PRIVACY |
| US-0201 | Tạo không gian làm việc | E02 | SCR-AUTH-WELCOME-CHOICE, SCR-WS-CREATE, SCR-WS-SWITCHER |
| US-0202 | Đổi tên không gian làm việc | E02 | SCR-WS-SETTINGS, SCR-SET-WSADMIN |
| US-0203 | Xóa không gian làm việc | E02 | SCR-WS-DELETE, SCR-WS-SETTINGS |
| US-0204 | Chuyển nhanh giữa các không gian làm việc | E02 | SCR-WS-SWITCHER |
| US-0205 | Mời thành viên bằng liên kết mời | E02 | SCR-WS-INVITE-LINKS, SCR-WS-INVITE, SCR-WS-MEMBERS, SCR-SET-WSADMIN |
| US-0206 | Thu hồi liên kết mời | E02 | SCR-WS-INVITE-LINKS |
| US-0207 | Mời thành viên bằng email | E02 | SCR-WS-INVITE, SCR-WS-MEMBERS |
| US-0208 | Tham gia không gian làm việc từ lời mời | E02 | SCR-AUTH-WELCOME-CHOICE, SCR-WS-JOIN, SCR-WS-SWITCHER |
| US-0209 | Xem danh sách thành viên và vai trò | E02 | SCR-WS-MEMBERS |
| US-0210 | Đổi vai trò của thành viên | E02 | SCR-WS-MEMBER-DETAIL, SCR-WS-MEMBERS, SCR-WS-ROLES |
| US-0211 | Xóa thành viên khỏi không gian làm việc | E02 | SCR-WS-MEMBER-DETAIL |
| US-0212 | Rời không gian làm việc | E02 | SCR-WS-LEAVE, SCR-WS-SETTINGS |
| US-0213 | Quyền theo vai trò hiện đúng trong app | E02 | SCR-WS-MEMBER-DETAIL, SCR-WS-MEMBERS, SCR-WS-ROLES, SCR-LIVE-MODES, SCR-SET-WSADMIN |
| US-0214 | Chuyển quyền chủ sở hữu cho thành viên khác | E02 | SCR-AUTH-DELETE-OWNER, SCR-WS-LEAVE, SCR-WS-SETTINGS, SCR-WS-TRANSFER-CONFIRM, SCR-WS-TRANSFER |
| US-0301 | Xem danh sách ghi chú | E03 | SCR-NOTE-LIST, SCR-SET-NOTES |
| US-0302 | Tạo ghi chú mới | E03 | SCR-NOTE-LIST, SCR-NOTE-NEW, SCR-NOTE-QUICK, SCR-NOTE-SHARE-IN, SCR-NOTE-TEMPLATES |
| US-0303 | Ghi chú nhanh bằng một chạm | E03 | SCR-NOTE-NEW, SCR-NOTE-QUICK, SCR-NOTE-WIDGET |
| US-0304 | Định dạng văn bản cơ bản | E03 | SCR-EDIT-IME, SCR-EDIT-NOTE, SCR-EDIT-READONLY, SCR-SET-NOTES |
| US-0305 | Checklist trong ghi chú | E03 | SCR-EDIT-NOTE, SCR-EDIT-READONLY, SCR-SET-NOTES |
| US-0306 | Chèn ảnh vào ghi chú | E03 | SCR-NOTE-IMAGE, SCR-LIVE-BOARD |
| US-0307 | Thư mục | E03 | SCR-NOTE-ACTIONS, SCR-NOTE-FOLDERS, SCR-NOTE-LIST, SCR-SRCH-HOME, SCR-SET-NOTES |
| US-0308 | Gắn thẻ cho ghi chú | E03 | SCR-NOTE-ACTIONS, SCR-NOTE-LIST, SCR-NOTE-TAGS, SCR-SRCH-HOME |
| US-0309 | Ghim ghi chú (theo từng người) | E03 | SCR-NOTE-ACTIONS, SCR-NOTE-LIST, SCR-NOTE-TRASH, SCR-SET-GESTURES |
| US-0310 | Tìm kiếm ghi chú | E03 | SCR-SRCH-HOME |
| US-0311 | Xóa ghi chú vào thùng rác | E03 | SCR-NOTE-ACTIONS, SCR-NOTE-TRASH, SCR-SET-GESTURES |
| US-0312 | Khôi phục hoặc xóa vĩnh viễn từ thùng rác | E03 | SCR-NOTE-TRASH, SCR-SET-WSADMIN |
| US-0313 | Đính kèm tệp vào ghi chú | E03 | SCR-NOTE-ATTACH |
| US-0314 | Mẫu ghi chú | E03 | SCR-NOTE-NEW, SCR-NOTE-TEMPLATES |
| US-0315 | Widget ghi chú nhanh trên màn hình chính | E03 | SCR-NOTE-QUICK, SCR-NOTE-WIDGET |
| US-0316 | Chia sẻ nội dung từ app khác vào ghi chú | E03 | SCR-NOTE-SHARE-IN |
| US-0401 | Cùng sửa một ghi chú mà không mất chữ | E04 | SCR-EDIT-NOTE, SCR-EDIT-OFFLINE, SCR-EDIT-READONLY, SCR-LIVE-BOARD |
| US-0402 | Thấy ai đang xem ghi chú | E04 | SCR-EDIT-NOTE, SCR-EDIT-PRESENCE, SCR-LIVE-BOARD, SCR-LIVE-HOST, SCR-LIVE-JOIN, SCR-LIVE-MODES, SCR-LIVE-PEOPLE, SCR-LIVE-REPLAY, SCR-LIVE-TYPE, SCR-LIVE-WATCH |
| US-0403 | Thấy con trỏ của người khác | E04 | SCR-EDIT-NOTE, SCR-EDIT-PRESENCE, SCR-LIVE-BOARD, SCR-LIVE-PEOPLE, SCR-LIVE-WATCH |
| US-0404 | Gõ đúng tiếng Việt | E04 | SCR-EDIT-IME |
| US-0405 | Gõ đúng tiếng Nhật | E04 | SCR-EDIT-IME |
| US-0406 | Ghi chú dài vẫn mượt | E04 | SCR-EDIT-LONG |
| US-0407 | Ghi chú ở chế độ chỉ đọc theo vai trò | E04 | SCR-EDIT-NOTE, SCR-EDIT-READONLY, SCR-LIVE-BOARD, SCR-LIVE-JOIN, SCR-LIVE-MINUTES, SCR-LIVE-MODES, SCR-LIVE-PEOPLE, SCR-LIVE-TYPE, SCR-LIVE-WATCH |
| US-0408 | Sửa khi offline rồi gộp đúng khi có mạng | E04 | SCR-EDIT-OFFLINE, SCR-SYNC-CONFLICT, SCR-SYNC-OFFLINE, SCR-LIVE-BOARD, SCR-LIVE-MINUTES, SCR-LIVE-OFFLINE, SCR-LIVE-TYPE, SCR-LIVE-WATCH |
| US-0501 | Phiên bản được tạo tự động theo mốc thời gian | E05 | SCR-EDIT-OFFLINE, SCR-VER-LIST |
| US-0502 | Xem danh sách phiên bản và người sửa | E05 | SCR-VER-LIST, SCR-VER-VIEW |
| US-0503 | Xem nội dung một phiên bản cũ | E05 | SCR-VER-VIEW |
| US-0504 | Khôi phục một phiên bản | E05 | SCR-CMT-ORPHAN, SCR-VER-RESTORE, SCR-VER-SCRUB, SCR-VER-VIEW |
| US-0505 | Đặt tên cho một phiên bản | E05 | SCR-VER-LIST, SCR-VER-NAME |
| US-0506 | So sánh hai phiên bản | E05 | SCR-VER-COMPARE, SCR-VER-LIST |
| US-0507 | Xem thay đổi theo dòng thời gian bằng thanh trượt | E05 | SCR-VER-SCRUB, SCR-LIVE-REPLAY |
| US-0601 | Thêm bình luận vào một đoạn văn | E06 | SCR-CMT-NEW, SCR-EDIT-NOTE, SCR-LIVE-WATCH |
| US-0602 | Xem bình luận của một ghi chú | E06 | SCR-CMT-LIST, SCR-EDIT-NOTE |
| US-0603 | Trả lời một bình luận | E06 | SCR-CMT-LIST, SCR-CMT-THREAD |
| US-0604 | Đánh dấu đã xử lý và mở lại luồng bình luận | E06 | SCR-CMT-LIST, SCR-CMT-ORPHAN, SCR-CMT-THREAD |
| US-0605 | Sửa và xóa bình luận của mình | E06 | SCR-CMT-LIST, SCR-CMT-THREAD |
| US-0606 | Bình luận đi theo đoạn văn khi ghi chú được sửa | E06 | SCR-CMT-ORPHAN, SCR-CMT-THREAD, SCR-VER-RESTORE |
| US-0607 | @nhắc đến một thành viên trong bình luận | E06 | SCR-CMT-MENTION, SCR-CMT-NEW |
| US-0701 | Xem lịch theo ngày, tuần, tháng | E07 | SCR-CAL-AGENDA, SCR-CAL-DAY, SCR-CAL-MONTH, SCR-CAL-OFFLINE, SCR-CAL-WEEK, SCR-SET-CALENDAR, SCR-SET-REGION |
| US-0702 | Xem chi tiết một sự kiện | E07 | SCR-CAL-EVENT |
| US-0703 | Tạo sự kiện nhanh trên điện thoại | E07 | SCR-CAL-DAY, SCR-CAL-EDIT, SCR-CAL-MONTH, SCR-CAL-QUICK, SCR-CAL-TIME, SCR-CAL-WEEK |
| US-0704 | Sửa và xóa sự kiện | E07 | SCR-CAL-COLOR, SCR-CAL-DELETE, SCR-CAL-EDIT, SCR-CAL-LOCATION, SCR-CAL-REPEAT, SCR-CAL-TIME |
| US-0705 | Sự kiện cả ngày | E07 | SCR-CAL-DAY, SCR-CAL-EDIT, SCR-CAL-MONTH, SCR-CAL-TZ, SCR-CAL-WEEK |
| US-0706 | Sự kiện lặp lại | E07 | SCR-CAL-DELETE, SCR-CAL-EDIT, SCR-CAL-EVENT, SCR-CAL-REPEAT, SCR-CAL-TZ, SCR-SET-CALENDAR |
| US-0707 | Mời người tham gia vào sự kiện | E07 | SCR-CAL-EDIT, SCR-CAL-INVITEES |
| US-0708 | Múi giờ của sự kiện | E07 | SCR-CAL-EDIT, SCR-CAL-EVENT, SCR-CAL-QUICK, SCR-CAL-REPEAT, SCR-CAL-TZ, SCR-SET-CALENDAR, SCR-SET-REGION |
| US-0709 | Chọn giờ theo bước 15 phút | E07 | SCR-CAL-DAY, SCR-CAL-QUICK, SCR-CAL-TIME, SCR-CAL-WEEK, SCR-SET-CALENDAR, SCR-SET-REGION |
| US-0710 | Địa điểm của sự kiện | E07 | SCR-CAL-EDIT, SCR-CAL-EVENT, SCR-CAL-LOCATION |
| US-0711 | Màu của sự kiện | E07 | SCR-CAL-COLOR, SCR-CAL-EDIT, SCR-CAL-EVENT |
| US-0712 | Tạo và sửa sự kiện khi ngoại tuyến | E07 | SCR-CAL-AGENDA, SCR-CAL-COLOR, SCR-CAL-DAY, SCR-CAL-DELETE, SCR-CAL-EDIT, SCR-CAL-INVITEES, SCR-CAL-LOCATION, SCR-CAL-MONTH, SCR-CAL-OFFLINE, SCR-CAL-QUICK, SCR-CAL-REPEAT, SCR-CAL-TZ, SCR-CAL-WEEK, SCR-SET-OFFLINE |
| US-0713 | Tìm sự kiện | E07 | SCR-SRCH-HOME |
| US-0714 | Quyền xem và sửa lịch theo vai trò | E07 | SCR-CAL-AGENDA, SCR-CAL-COLOR, SCR-CAL-DAY, SCR-CAL-DELETE, SCR-CAL-EDIT, SCR-CAL-EVENT, SCR-CAL-INVITEES, SCR-CAL-LOCATION, SCR-CAL-MONTH, SCR-CAL-OFFLINE, SCR-CAL-QUICK, SCR-CAL-REPEAT, SCR-CAL-TIME, SCR-CAL-TZ, SCR-CAL-WEEK |
| US-0715 | Widget lịch trên màn hình chính | E07 | SCR-CAL-WIDGET |
| US-0801 | Tạo và mở ghi chú từ một sự kiện | E08 | SCR-DAY-CANVAS, SCR-EVN-MEETING, SCR-EVN-NOTE, SCR-EVN-OFFLINE, SCR-LIVE-JOIN, SCR-LIVE-START |
| US-0802 | Ghi chú sự kiện hiện thông tin của sự kiện và tự cập nhật | E08 | SCR-EVN-NOTE, SCR-LIVE-END, SCR-LIVE-HOST, SCR-LIVE-START |
| US-0803 | Làm đủ vòng ghi chú sự kiện trên điện thoại | E08 | SCR-EVN-MEETING, SCR-EVN-NOTE, SCR-EVN-OFFLINE, SCR-LIVE-BOARD, SCR-LIVE-END, SCR-LIVE-HOST, SCR-LIVE-MINUTES, SCR-LIVE-REPLAY, SCR-LIVE-START, SCR-LIVE-TYPE |
| US-0804 | Ai xem và sửa được ghi chú sự kiện | E08 | SCR-EVN-ACCESS, SCR-EVN-DELETED |
| US-0805 | Khi một sự kiện bị xóa, ghi chú của nó không bị mất | E08 | SCR-EVN-DELETED |
| US-0806 | Ghi chú sự kiện khi ngoại tuyến | E08 | SCR-EVN-ACCESS, SCR-EVN-OFFLINE, SCR-EVN-SERIES |
| US-0807 | Mỗi lần họp của chuỗi lặp có ghi chú riêng | E08 | SCR-EVN-PREVIOUS, SCR-EVN-SERIES |
| US-0808 | Mở ghi chú của lần họp trước | E08 | SCR-EVN-PREVIOUS |
| US-0809 | Mở ghi chú hằng ngày từ lịch | E08 | SCR-DAY-CANVAS, SCR-DAY-DAILY, SCR-SET-WSADMIN |
| US-0810 | Xem một ngày gồm ghi chú, sự kiện và việc đến hạn | E08 | SCR-DAY-CANVAS, SCR-DAY-DAILY, SCR-DAY-DUE |
| US-0811 | Giao công việc và đặt hạn trong ghi chú | E08 | SCR-DAY-ASSIGN, SCR-DAY-DONE, SCR-EVN-MEETING, SCR-EVN-NOTE, SCR-EVN-PREVIOUS, SCR-LIVE-END, SCR-LIVE-MINUTES, SCR-LIVE-TYPE |
| US-0812 | Công việc có hạn hiện trên lịch | E08 | SCR-DAY-ASSIGN, SCR-DAY-CANVAS, SCR-DAY-DONE, SCR-DAY-DUE, SCR-LIVE-END, SCR-LIVE-MINUTES |
| US-0813 | Đánh dấu hoàn thành công việc ở cả lịch và ghi chú | E08 | SCR-DAY-CANVAS, SCR-DAY-DONE, SCR-DAY-DUE, SCR-EVN-NOTE, SCR-LIVE-END, SCR-LIVE-MINUTES, SCR-LIVE-TYPE |
| US-0901 | Kết nối tài khoản Google để xem lịch Google | E09 | SCR-GCAL-CONNECT |
| US-0902 | Xem lịch Google cạnh lịch của không gian làm việc | E09 | SCR-GCAL-OVERLAY |
| US-0903 | Lịch Google cá nhân chỉ riêng tôi thấy | E09 | SCR-GCAL-OVERLAY |
| US-0904 | Xử lý khi kết nối Lịch Google hết hạn hoặc lỗi | E09 | SCR-GCAL-ERROR |
| US-0905 | Ngắt kết nối Lịch Google và thu hồi quyền trong app | E09 | SCR-GCAL-DISCONNECT |
| US-1001 | Xin quyền thông báo kèm giải thích | E10 | SCR-NOTIF-DENIED, SCR-NOTIF-LIST, SCR-NOTIF-OSPROMPT, SCR-NOTIF-PRIMER, SCR-NOTIF-SETTINGS, SCR-SET-SETUP |
| US-1002 | Nhận thông báo khi được mời vào sự kiện | E10 | SCR-NOTIF-PUSH |
| US-1003 | Nhận thông báo khi sự kiện đổi giờ hoặc bị hủy | E10 | SCR-NOTIF-PUSH, SCR-NOTIF-REMINDER |
| US-1004 | Lời nhắc trước sự kiện | E10 | SCR-NOTIF-REMINDER, SCR-NOTIF-SETTINGS, SCR-SET-CALENDAR |
| US-1005 | Bật tắt thông báo theo loại | E10 | SCR-NOTIF-DENIED, SCR-NOTIF-SETTINGS, SCR-SET-QUICK |
| US-1006 | Nhận thông báo khi được @nhắc đến | E10 | SCR-NOTIF-PUSH, SCR-NOTIF-SETTINGS |
| US-1007 | Nhận thông báo khi được giao công việc | E10 | SCR-NOTIF-PUSH, SCR-NOTIF-SETTINGS |
| US-1008 | Nhận thông báo khi có trả lời bình luận của mình | E10 | SCR-NOTIF-LIST, SCR-NOTIF-PUSH, SCR-NOTIF-SETTINGS |
| US-1009 | Danh sách thông báo trong app | E10 | SCR-NOTIF-LIST |
| US-1010 | Chạm thông báo để mở đúng nơi | E10 | SCR-NOTIF-LIST, SCR-NOTIF-PUSH |
| US-1011 | Không gửi thông báo tới thiết bị đã đăng xuất | E10 | SCR-AUTH-LOGOUT, SCR-NOTIF-PUSH, SCR-SET-ACCOUNT, SCR-SET-DEVICES |
| US-1101 | Mở app và thấy dữ liệu đã tải gần như tức thì | E11 | SCR-AUTH-SPLASH, SCR-NOTE-LIST, SCR-SYNC-LOADING |
| US-1102 | Đọc ghi chú và lịch đã tải khi ngoại tuyến | E11 | SCR-SYNC-OFFLINE, SCR-LIVE-OFFLINE, SCR-SET-OFFLINE, SCR-SET-QUICK, SCR-SET-STORAGE |
| US-1103 | Biết thao tác nào cần có mạng | E11 | SCR-SYNC-NEEDNET, SCR-SET-SYNC |
| US-1104 | Thay đổi chưa đồng bộ không bị mất | E11 | SCR-AUTH-LOGOUT, SCR-SYNC-PENDING, SCR-SYNC-REJECTED, SCR-SYNC-STATUS, SCR-LIVE-END, SCR-LIVE-OFFLINE, SCR-SET-STORAGE, SCR-SET-SYNC |
| US-1105 | Tự đồng bộ khi có mạng trở lại | E11 | SCR-SYNC-PENDING, SCR-SYNC-REJECTED, SCR-SYNC-STATUS, SCR-LIVE-OFFLINE, SCR-SET-OFFLINE, SCR-SET-STORAGE, SCR-SET-SYNC |
| US-1106 | Thấy trạng thái đồng bộ rõ ràng | E11 | SCR-NOTE-LIST, SCR-PRIV-KILLSWITCH, SCR-SYNC-CONFLICT, SCR-SYNC-LOADING, SCR-SYNC-NEEDNET, SCR-SYNC-OFFLINE, SCR-SYNC-PENDING, SCR-SYNC-REJECTED, SCR-SYNC-STATUS, SCR-SET-OFFLINE, SCR-SET-SYNC |
| US-1107 | Không mất chỉnh sửa khi xung đột hoặc khi thay đổi bị từ chối | E11 | SCR-SYNC-CONFLICT, SCR-SYNC-REJECTED, SCR-SYNC-STATUS, SCR-LIVE-OFFLINE |
| US-1201 | Giới thiệu lần đầu mở app | E12 | SCR-AUTH-INTRO, SCR-AUTH-LANG, SCR-AUTH-WELCOME-CHOICE, SCR-SET-HELP, SCR-SET-SETUP, SCR-SET-WHATSNEW |
| US-1202 | Chọn ngôn ngữ giao diện vi, en, ja | E12 | SCR-AUTH-LANG, SCR-SET-HOME, SCR-SET-LANG, SCR-SET-REGION, SCR-SET-SCOPES, SCR-SET-SETUP, SCR-SET-WHATSNEW |
| US-1203 | Dùng app trên điện thoại và tablet với bố cục phù hợp | E12 | SCR-NOTE-LIST, SCR-SET-HOME, SCR-SET-LAYOUT, SCR-SET-REACH |
| US-1204 | Xoay màn hình mà không mất việc đang làm | E12 | SCR-SET-LAYOUT |
| US-1205 | Giao diện sáng, tối hoặc theo hệ thống | E12 | SCR-SET-APPEARANCE, SCR-SET-HOME, SCR-SET-PERSONALIZE, SCR-SET-QUICK, SCR-SET-SCOPES, SCR-SET-SETUP |
| US-1206 | Cỡ chữ theo hệ thống và accessibility cơ bản | E12 | SCR-SET-HOME, SCR-SET-TEXT, SCR-SET-PERSONALIZE, SCR-SET-QUICK, SCR-SET-REACH, SCR-SET-SCOPES, SCR-SET-SETUP |
| US-1207 | Mọi cài đặt ở một nơi, kèm hỗ trợ và phiên bản app | E12 | SCR-SET-ABOUT, SCR-SET-HOME, SCR-SET-HELP, SCR-SET-LOG, SCR-SET-SCOPES, SCR-SET-WHATSNEW |
| US-1208 | Gửi báo cáo nội dung hoặc người dùng lạm dụng qua hỗ trợ | E12 | SCR-SET-REPORT, SCR-SET-HELP |
| US-1209 | Phím tắt bàn phím trên iPad | E12 | SCR-SET-SHORTCUTS |
| US-1301 | Xem gói hiện tại và giới hạn gói | E13 | SCR-PLAN-CURRENT |
| US-1302 | Nâng cấp gói qua App Store hoặc Google Play | E13 | SCR-PLAN-STORE, SCR-PLAN-UPGRADE |
| US-1303 | Khôi phục giao dịch mua | E13 | SCR-PLAN-RESTORE |
| US-1304 | Xem điều khoản gói đăng ký và quản lý đăng ký | E13 | SCR-PLAN-MANAGE, SCR-PLAN-UPGRADE |
| US-1305 | Gặp giới hạn gói mà không mất dữ liệu | E13 | SCR-PLAN-LIMIT |
| US-1401 | Được hỏi đồng ý trước khi thu dữ liệu sử dụng | E14 | SCR-PRIV-CONSENT, SCR-PRIV-CRASH, SCR-PRIV-MANAGE |
| US-1402 | Xem lại và rút lại đồng ý trong Cài đặt | E14 | SCR-PRIV-CRASH, SCR-PRIV-MANAGE, SCR-SET-PRIVACY |
| US-1403 | Đo chỉ số sản phẩm tối thiểu sau khi đồng ý | E14 | SCR-PRIV-CONSENT, SCR-PRIV-MANAGE, SCR-SET-PRIVACY |
| US-1404 | Nhận báo lỗi crash mà không lộ nội dung ghi chú | E14 | SCR-PRIV-CRASH, SCR-PRIV-MANAGE, SCR-SET-PRIVACY |
| US-1405 | Tắt một tính năng bị lỗi từ xa | E14 | SCR-PRIV-KILLSWITCH, SCR-SET-PRIVACY |
| US-1501 | Dữ liệu bị xóa thật sự khi tài khoản bị xóa | E15 | SCR-AUTH-DELETE-DONE, SCR-AUTH-DELETE-INFO |
| US-1502 | Chỉ thành viên có quyền mới đọc và ghi được dữ liệu của không gian | E15 | — |
| US-1503 | Sao lưu và khôi phục dữ liệu khi có sự cố | E15 | — |
| US-1504 | Xuất toàn bộ dữ liệu của một không gian làm việc | E15 | SCR-SET-EXPORT, SCR-SET-PRIVACY, SCR-SET-STORAGE |
| US-1601 | Chia sẻ liên kết ghi chú qua bảng chia sẻ | E16 | SCR-SHARE-NOTE |
| US-1602 | Chia sẻ liên kết sự kiện qua bảng chia sẻ | E16 | SCR-SHARE-EVENT |
| US-1603 | Chia sẻ liên kết mời qua Zalo, LINE hoặc app khác | E16 | SCR-SHARE-INVITE |
| US-1604 | Chạm liên kết mở thẳng app nếu đã cài | E16 | SCR-LINK-OPEN, SCR-LINK-WEB |
| US-1605 | Người mở liên kết phải đăng nhập và có quyền | E16 | SCR-LINK-OPEN |
| US-1606 | Người chưa cài app thấy trang đích và nút tải app | E16 | SCR-LINK-WEB |
| US-1607 | Xem trước liên kết trong chat không lộ nội dung | E16 | SCR-LINK-PREVIEW |
| US-1608 | Liên kết công khai không cần tài khoản | E16 | SCR-LINK-PUBLIC, SCR-SHARE-NOTE, SCR-SET-WSADMIN |
