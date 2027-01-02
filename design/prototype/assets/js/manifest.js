window.TCN_MANIFEST={
 "SCR-AUTH-DELETE-CONFIRM": {
  "path": "screens/01-onboarding-auth/auth-delete-confirm.html",
  "title": "Xác nhận xóa tài khoản",
  "area": "01-onboarding-auth",
  "us": [
   "US-0107",
   "US-0110"
  ],
  "priority": "Must",
  "states": [
   "default",
   "apple",
   "error"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-AUTH-DELETE-DONE": {
  "path": "screens/01-onboarding-auth/auth-delete-done.html",
  "title": "Đã xóa tài khoản",
  "area": "01-onboarding-auth",
  "us": [
   "US-0107",
   "US-1501",
   "US-0110"
  ],
  "priority": "Must",
  "states": [
   "default",
   "apple",
   "pending"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-AUTH-DELETE-INFO": {
  "path": "screens/01-onboarding-auth/auth-delete-info.html",
  "title": "Xóa tài khoản: hậu quả",
  "area": "01-onboarding-auth",
  "us": [
   "US-0107",
   "US-1501"
  ],
  "priority": "Must",
  "states": [
   "default"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-AUTH-DELETE-OWNER": {
  "path": "screens/01-onboarding-auth/auth-delete-owner.html",
  "title": "Chủ sở hữu: chuyển quyền hoặc xóa",
  "area": "01-onboarding-auth",
  "us": [
   "US-0109",
   "US-0214"
  ],
  "priority": "Must",
  "states": [
   "default",
   "resolved"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-AUTH-INTRO": {
  "path": "screens/01-onboarding-auth/auth-intro.html",
  "title": "Giới thiệu",
  "area": "01-onboarding-auth",
  "us": [
   "US-1201"
  ],
  "priority": "Must",
  "states": [
   "default"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-AUTH-LANG": {
  "path": "screens/01-onboarding-auth/auth-lang.html",
  "title": "Chào mừng (có nút đổi ngôn ngữ)",
  "area": "01-onboarding-auth",
  "us": [
   "US-1202",
   "US-1201"
  ],
  "priority": "Must",
  "states": [
   "default",
   "unsupported"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-AUTH-LEGAL": {
  "path": "screens/01-onboarding-auth/auth-legal.html",
  "title": "Chính sách, điều khoản và hỗ trợ",
  "area": "01-onboarding-auth",
  "us": [
   "US-0111"
  ],
  "priority": "Must",
  "states": [
   "default",
   "offline"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-AUTH-LOGIN": {
  "path": "screens/01-onboarding-auth/auth-login.html",
  "title": "Đăng nhập",
  "area": "01-onboarding-auth",
  "us": [
   "US-0101",
   "US-0102",
   "US-0103",
   "US-0111"
  ],
  "priority": "Must",
  "states": [
   "default",
   "error",
   "denied"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-AUTH-LOGOUT": {
  "path": "screens/01-onboarding-auth/auth-logout.html",
  "title": "Đăng xuất",
  "area": "01-onboarding-auth",
  "us": [
   "US-0105",
   "US-1104",
   "US-1011"
  ],
  "priority": "Must",
  "states": [
   "default",
   "clean"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-AUTH-PROFILE": {
  "path": "screens/01-onboarding-auth/auth-profile.html",
  "title": "Hồ sơ",
  "area": "01-onboarding-auth",
  "us": [
   "US-0104"
  ],
  "priority": "Must",
  "states": [
   "default",
   "other",
   "error"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-AUTH-SESSION-EXPIRED": {
  "path": "screens/01-onboarding-auth/auth-session-expired.html",
  "title": "Phiên hết hạn",
  "area": "01-onboarding-auth",
  "us": [
   "US-0106"
  ],
  "priority": "Must",
  "states": [
   "default",
   "deleted"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-AUTH-SPLASH": {
  "path": "screens/01-onboarding-auth/auth-splash.html",
  "title": "Khởi động (màn của hệ điều hành, không thiết kế)",
  "area": "01-onboarding-auth",
  "us": [
   "US-0106",
   "US-1101"
  ],
  "priority": "Must",
  "states": [
   "default",
   "firstrun",
   "error"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-AUTH-WEB-DELETE": {
  "path": "screens/01-onboarding-auth/auth-web-delete.html",
  "title": "Trang web yêu cầu xóa tài khoản",
  "area": "01-onboarding-auth",
  "us": [
   "US-0108",
   "US-0109"
  ],
  "priority": "Must",
  "states": [
   "default",
   "mismatch",
   "done"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-AUTH-WELCOME-CHOICE": {
  "path": "screens/01-onboarding-auth/auth-welcome-choice.html",
  "title": "Bắt đầu: tạo hay tham gia",
  "area": "01-onboarding-auth",
  "us": [
   "US-1201",
   "US-0201",
   "US-0208"
  ],
  "priority": "Must",
  "states": [
   "default",
   "invited"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-WS-CREATE": {
  "path": "screens/02-workspace-members/ws-create.html",
  "title": "Tạo không gian làm việc",
  "area": "02-workspace-members",
  "us": [
   "US-0201"
  ],
  "priority": "Must",
  "states": [
   "default",
   "error",
   "limit"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-WS-DELETE": {
  "path": "screens/02-workspace-members/ws-delete.html",
  "title": "Xóa không gian làm việc",
  "area": "02-workspace-members",
  "us": [
   "US-0203"
  ],
  "priority": "Must",
  "states": [
   "default",
   "done"
  ],
  "kind": "screen",
  "roles": "owner",
  "flows": []
 },
 "SCR-WS-INVITE-LINKS": {
  "path": "screens/02-workspace-members/ws-invite-links.html",
  "title": "Liên kết mời, hạn dùng, thu hồi",
  "area": "02-workspace-members",
  "us": [
   "US-0205",
   "US-0206"
  ],
  "priority": "Must",
  "states": [
   "default",
   "empty",
   "loading",
   "noperm"
  ],
  "kind": "screen",
  "roles": "owner,admin",
  "flows": []
 },
 "SCR-WS-INVITE": {
  "path": "screens/02-workspace-members/ws-invite.html",
  "title": "Mời thành viên (liên kết và email)",
  "area": "02-workspace-members",
  "us": [
   "US-0205",
   "US-0207"
  ],
  "priority": "Must",
  "states": [
   "default",
   "noperm"
  ],
  "kind": "screen",
  "roles": "owner,admin",
  "flows": []
 },
 "SCR-WS-JOIN": {
  "path": "screens/02-workspace-members/ws-join.html",
  "title": "Tham gia từ lời mời",
  "area": "02-workspace-members",
  "us": [
   "US-0208"
  ],
  "priority": "Must",
  "states": [
   "default",
   "expired",
   "revoked",
   "already-member",
   "need-login",
   "wrong-account"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-WS-LEAVE": {
  "path": "screens/02-workspace-members/ws-leave.html",
  "title": "Rời không gian làm việc",
  "area": "02-workspace-members",
  "us": [
   "US-0212",
   "US-0214"
  ],
  "priority": "Must",
  "states": [
   "default",
   "owner"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-WS-MEMBER-DETAIL": {
  "path": "screens/02-workspace-members/ws-member-detail.html",
  "title": "Chi tiết thành viên: đổi vai trò, xóa",
  "area": "02-workspace-members",
  "us": [
   "US-0210",
   "US-0211",
   "US-0213"
  ],
  "priority": "Must",
  "states": [
   "default",
   "self",
   "owner"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-WS-MEMBERS": {
  "path": "screens/02-workspace-members/ws-members.html",
  "title": "Danh sách thành viên và vai trò",
  "area": "02-workspace-members",
  "us": [
   "US-0209",
   "US-0213",
   "US-0210",
   "US-0205",
   "US-0207"
  ],
  "priority": "Must",
  "states": [
   "default",
   "empty",
   "loading"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-WS-ROLES": {
  "path": "screens/02-workspace-members/ws-roles.html",
  "title": "Vai trò và quyền (ma trận tương tác)",
  "area": "02-workspace-members",
  "us": [
   "US-0213",
   "US-0210"
  ],
  "priority": "Must",
  "states": [
   "default"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-WS-SETTINGS": {
  "path": "screens/02-workspace-members/ws-settings.html",
  "title": "Cài đặt không gian làm việc",
  "area": "02-workspace-members",
  "us": [
   "US-0202",
   "US-0203",
   "US-0212",
   "US-0214"
  ],
  "priority": "Must",
  "states": [
   "default",
   "loading",
   "error",
   "noowner"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-WS-SWITCHER": {
  "path": "screens/02-workspace-members/ws-switcher.html",
  "title": "Chuyển nhanh không gian làm việc",
  "area": "02-workspace-members",
  "us": [
   "US-0204",
   "US-0201",
   "US-0208"
  ],
  "priority": "Must",
  "states": [
   "default",
   "single",
   "removed"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-WS-TRANSFER-CONFIRM": {
  "path": "screens/02-workspace-members/ws-transfer-confirm.html",
  "title": "Xác nhận chuyển quyền chủ sở hữu (giữ để xác nhận)",
  "area": "02-workspace-members",
  "us": [
   "US-0214",
   "US-0109"
  ],
  "priority": "Must",
  "states": [
   "default",
   "done",
   "noperm"
  ],
  "kind": "screen",
  "roles": "owner",
  "flows": []
 },
 "SCR-WS-TRANSFER": {
  "path": "screens/02-workspace-members/ws-transfer.html",
  "title": "Chuyển quyền chủ sở hữu — chọn người nhận",
  "area": "02-workspace-members",
  "us": [
   "US-0214",
   "US-0109"
  ],
  "priority": "Must",
  "states": [
   "default",
   "empty",
   "noperm"
  ],
  "kind": "screen",
  "roles": "owner",
  "flows": []
 },
 "SCR-NOTE-ACTIONS": {
  "path": "screens/03-notes/note-actions.html",
  "title": "Thao tác ghi chú",
  "area": "03-notes",
  "us": [
   "US-0309",
   "US-0307",
   "US-0308",
   "US-0311"
  ],
  "priority": "Must",
  "states": [
   "default"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-NOTE-ATTACH": {
  "path": "screens/03-notes/note-attach.html",
  "title": "Tệp đính kèm",
  "area": "03-notes",
  "us": [
   "US-0313"
  ],
  "priority": "Could",
  "states": [
   "default",
   "empty",
   "error"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-NOTE-BACKLINK": {
  "path": "screens/03-notes/note-backlink.html",
  "title": "Liên kết giữa ghi chú",
  "area": "03-notes",
  "us": [
   "NS-03"
  ],
  "priority": "Could",
  "states": [
   "default",
   "none"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-NOTE-CHECKDUE": {
  "path": "screens/03-notes/note-checkdue.html",
  "title": "Checklist có hạn và nhắc",
  "area": "03-notes",
  "us": [
   "NS-02"
  ],
  "priority": "Could",
  "states": [
   "default",
   "overdue"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-NOTE-COLLAPSE": {
  "path": "screens/03-notes/note-collapse.html",
  "title": "Gập/mở mục",
  "area": "03-notes",
  "us": [
   "NS-11"
  ],
  "priority": "Should",
  "states": [
   "default"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-NOTE-EXPORT": {
  "path": "screens/03-notes/note-export.html",
  "title": "Xuất ghi chú",
  "area": "03-notes",
  "us": [
   "NS-15"
  ],
  "priority": "Should",
  "states": [
   "default",
   "no-permission"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-NOTE-FIND": {
  "path": "screens/03-notes/note-find.html",
  "title": "Tìm trong ghi chú",
  "area": "03-notes",
  "us": [
   "NS-12"
  ],
  "priority": "Should",
  "states": [
   "default",
   "none"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-NOTE-FOLDERS": {
  "path": "screens/03-notes/note-folders.html",
  "title": "Thư mục",
  "area": "03-notes",
  "us": [
   "US-0307"
  ],
  "priority": "Must",
  "states": [
   "default",
   "empty"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-NOTE-GALLERY": {
  "path": "screens/03-notes/note-gallery.html",
  "title": "Chế độ thư viện",
  "area": "03-notes",
  "us": [
   "NS-14"
  ],
  "priority": "Should",
  "states": [
   "default",
   "empty"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-NOTE-IDEAS": {
  "path": "screens/03-notes/note-ideas.html",
  "title": "Ý tưởng cho Ghi chú",
  "area": "03-notes",
  "us": [
   "NS-00"
  ],
  "priority": "Could",
  "states": [
   "default"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-NOTE-IMAGE": {
  "path": "screens/03-notes/note-image.html",
  "title": "Chèn và xem ảnh",
  "area": "03-notes",
  "us": [
   "US-0306"
  ],
  "priority": "Should",
  "states": [
   "default",
   "denied",
   "error",
   "empty"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-NOTE-LIST": {
  "path": "screens/03-notes/note-list.html",
  "title": "Danh sách ghi chú",
  "area": "03-notes",
  "us": [
   "US-0301",
   "US-0307",
   "US-0308",
   "US-0309",
   "US-0302",
   "US-1203",
   "US-1101",
   "US-1106"
  ],
  "priority": "Must",
  "states": [
   "default",
   "empty",
   "loading",
   "error"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-NOTE-LOCK": {
  "path": "screens/03-notes/note-lock.html",
  "title": "Khóa từng ghi chú",
  "area": "03-notes",
  "us": [
   "NS-08"
  ],
  "priority": "Could",
  "states": [
   "default",
   "locked",
   "failed"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-NOTE-NEW": {
  "path": "screens/03-notes/note-new.html",
  "title": "Tạo ghi chú mới",
  "area": "03-notes",
  "us": [
   "US-0302",
   "US-0314",
   "US-0303"
  ],
  "priority": "Must",
  "states": [
   "default",
   "no-permission"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-NOTE-OUTLINE": {
  "path": "screens/03-notes/note-outline.html",
  "title": "Mục lục và thời gian đọc",
  "area": "03-notes",
  "us": [
   "NS-07"
  ],
  "priority": "Could",
  "states": [
   "default",
   "short"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-NOTE-PINNED": {
  "path": "screens/03-notes/note-pinned.html",
  "title": "Ghim và Gần đây",
  "area": "03-notes",
  "us": [
   "NS-01"
  ],
  "priority": "Could",
  "states": [
   "default",
   "empty"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-NOTE-QUICK": {
  "path": "screens/03-notes/note-quick.html",
  "title": "Ghi chú nhanh",
  "area": "03-notes",
  "us": [
   "US-0303",
   "US-0315",
   "US-0302"
  ],
  "priority": "Must",
  "states": [
   "default",
   "no-permission"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-NOTE-SHARE-IN": {
  "path": "screens/03-notes/note-share-in.html",
  "title": "Chia sẻ vào ghi chú",
  "area": "03-notes",
  "us": [
   "US-0316",
   "US-0302"
  ],
  "priority": "Could",
  "states": [
   "default",
   "need-login"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-NOTE-SMART": {
  "path": "screens/03-notes/note-smart.html",
  "title": "Thư mục thông minh",
  "area": "03-notes",
  "us": [
   "NS-13"
  ],
  "priority": "Should",
  "states": [
   "default"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-NOTE-STYLE": {
  "path": "screens/03-notes/note-style.html",
  "title": "Màu và biểu tượng ghi chú",
  "area": "03-notes",
  "us": [
   "NS-06"
  ],
  "priority": "Could",
  "states": [
   "default"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-NOTE-TABLE": {
  "path": "screens/03-notes/note-table.html",
  "title": "Bảng trong ghi chú",
  "area": "03-notes",
  "us": [
   "NS-09"
  ],
  "priority": "Should",
  "states": [
   "default"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-NOTE-TAGS": {
  "path": "screens/03-notes/note-tags.html",
  "title": "Thẻ",
  "area": "03-notes",
  "us": [
   "US-0308"
  ],
  "priority": "Must",
  "states": [
   "default",
   "empty"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-NOTE-TEMPLATES": {
  "path": "screens/03-notes/note-templates.html",
  "title": "Mẫu ghi chú",
  "area": "03-notes",
  "us": [
   "US-0314",
   "US-0302"
  ],
  "priority": "Could",
  "states": [
   "default",
   "empty"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-NOTE-TEXTSTYLE": {
  "path": "screens/03-notes/note-textstyle.html",
  "title": "Kiểu chữ và tô sáng",
  "area": "03-notes",
  "us": [
   "NS-10"
  ],
  "priority": "Should",
  "states": [
   "default"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-NOTE-TOEVENT": {
  "path": "screens/03-notes/note-toevent.html",
  "title": "Chữ thành sự kiện",
  "area": "03-notes",
  "us": [
   "NS-04"
  ],
  "priority": "Could",
  "states": [
   "default",
   "no-match"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-NOTE-TRASH": {
  "path": "screens/03-notes/note-trash.html",
  "title": "Thùng rác",
  "area": "03-notes",
  "us": [
   "US-0311",
   "US-0312",
   "US-0309"
  ],
  "priority": "Must",
  "states": [
   "default",
   "empty"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-NOTE-VOICE": {
  "path": "screens/03-notes/note-voice.html",
  "title": "Ghi chú giọng nói",
  "area": "03-notes",
  "us": [
   "NS-05"
  ],
  "priority": "Could",
  "states": [
   "default",
   "no-permission"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-NOTE-WIDGET": {
  "path": "screens/03-notes/note-widget.html",
  "title": "Widget ghi chú nhanh",
  "area": "03-notes",
  "us": [
   "US-0315",
   "US-0303"
  ],
  "priority": "Could",
  "states": [
   "default",
   "logged-out"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-SRCH-HOME": {
  "path": "screens/03-notes/srch-home.html",
  "title": "Tìm kiếm chung (hai tab: Ghi chú, Sự kiện)",
  "area": "03-notes",
  "us": [
   "US-0310",
   "US-0713",
   "US-0308",
   "US-0307"
  ],
  "priority": "Must",
  "states": [
   "default",
   "empty",
   "loading",
   "error",
   "noaccess"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-CMT-LIST": {
  "path": "screens/04-editor-collab/cmt-list.html",
  "title": "Danh sách bình luận của ghi chú",
  "area": "04-editor-collab",
  "us": [
   "US-0602",
   "US-0604",
   "US-0603",
   "US-0605"
  ],
  "priority": "Must",
  "states": [
   "default",
   "empty",
   "loading",
   "no-permission"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-CMT-MENTION": {
  "path": "screens/04-editor-collab/cmt-mention.html",
  "title": "@nhắc đến thành viên",
  "area": "04-editor-collab",
  "us": [
   "US-0607"
  ],
  "priority": "Should",
  "states": [
   "default",
   "nomatch"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-CMT-NEW": {
  "path": "screens/04-editor-collab/cmt-new.html",
  "title": "Thêm bình luận vào đoạn",
  "area": "04-editor-collab",
  "us": [
   "US-0601",
   "US-0607"
  ],
  "priority": "Must",
  "states": [
   "default"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-CMT-ORPHAN": {
  "path": "screens/04-editor-collab/cmt-orphan.html",
  "title": "Bình luận khi đoạn bị xóa / khôi phục bản",
  "area": "04-editor-collab",
  "us": [
   "US-0606",
   "US-0604",
   "US-0504"
  ],
  "priority": "Must",
  "states": [
   "default",
   "restored"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-CMT-THREAD": {
  "path": "screens/04-editor-collab/cmt-thread.html",
  "title": "Luồng bình luận",
  "area": "04-editor-collab",
  "us": [
   "US-0603",
   "US-0604",
   "US-0605",
   "US-0606"
  ],
  "priority": "Must",
  "states": [
   "default",
   "resolved",
   "deleted"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-EDIT-IME": {
  "path": "screens/04-editor-collab/edit-ime.html",
  "title": "Gõ tiếng Việt / Nhật (bộ gõ)",
  "area": "04-editor-collab",
  "us": [
   "US-0404",
   "US-0405",
   "US-0304"
  ],
  "priority": "Must",
  "states": [
   "default"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-EDIT-LONG": {
  "path": "screens/04-editor-collab/edit-long.html",
  "title": "Ghi chú dài mượt + mục lục nhảy",
  "area": "04-editor-collab",
  "us": [
   "US-0406"
  ],
  "priority": "Must",
  "states": [
   "default",
   "loading",
   "huge"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-EDIT-NOTE": {
  "path": "screens/04-editor-collab/edit-note.html",
  "title": "Trình soạn thảo ghi chú",
  "area": "04-editor-collab",
  "us": [
   "US-0304",
   "US-0305",
   "US-0401",
   "US-0402",
   "US-0403",
   "US-0407",
   "US-0601",
   "US-0602"
  ],
  "priority": "Must",
  "states": [
   "default",
   "new",
   "loading",
   "error",
   "no-permission"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-EDIT-OFFLINE": {
  "path": "screens/04-editor-collab/edit-offline.html",
  "title": "Sửa ngoại tuyến rồi gộp",
  "area": "04-editor-collab",
  "us": [
   "US-0408",
   "US-0401",
   "US-0501"
  ],
  "priority": "Must",
  "states": [
   "default",
   "conflict",
   "merged"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-EDIT-PRESENCE": {
  "path": "screens/04-editor-collab/edit-presence.html",
  "title": "Ai đang xem ghi chú",
  "area": "04-editor-collab",
  "us": [
   "US-0402",
   "US-0403"
  ],
  "priority": "Must",
  "states": [
   "default",
   "many"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-EDIT-READONLY": {
  "path": "screens/04-editor-collab/edit-readonly.html",
  "title": "Ghi chú chỉ đọc theo vai trò",
  "area": "04-editor-collab",
  "us": [
   "US-0407",
   "US-0304",
   "US-0305",
   "US-0401"
  ],
  "priority": "Must",
  "states": [
   "default",
   "demoted",
   "no-permission"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-VER-COMPARE": {
  "path": "screens/04-editor-collab/ver-compare.html",
  "title": "So sánh hai phiên bản",
  "area": "04-editor-collab",
  "us": [
   "US-0506"
  ],
  "priority": "Should",
  "states": [
   "default",
   "same",
   "neednet"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-VER-LIST": {
  "path": "screens/04-editor-collab/ver-list.html",
  "title": "Lịch sử phiên bản",
  "area": "04-editor-collab",
  "us": [
   "US-0501",
   "US-0502",
   "US-0505",
   "US-0506"
  ],
  "priority": "Must",
  "states": [
   "default",
   "empty",
   "loading"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-VER-NAME": {
  "path": "screens/04-editor-collab/ver-name.html",
  "title": "Đặt tên phiên bản",
  "area": "04-editor-collab",
  "us": [
   "US-0505"
  ],
  "priority": "Should",
  "states": [
   "default"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-VER-RESTORE": {
  "path": "screens/04-editor-collab/ver-restore.html",
  "title": "Khôi phục phiên bản (xác nhận)",
  "area": "04-editor-collab",
  "us": [
   "US-0504",
   "US-0606"
  ],
  "priority": "Must",
  "states": [
   "default",
   "done"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-VER-SCRUB": {
  "path": "screens/04-editor-collab/ver-scrub.html",
  "title": "Thanh trượt dòng thời gian",
  "area": "04-editor-collab",
  "us": [
   "US-0507",
   "US-0504"
  ],
  "priority": "Could",
  "states": [
   "default",
   "loading"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-VER-VIEW": {
  "path": "screens/04-editor-collab/ver-view.html",
  "title": "Xem nội dung một phiên bản cũ",
  "area": "04-editor-collab",
  "us": [
   "US-0503",
   "US-0504",
   "US-0502"
  ],
  "priority": "Must",
  "states": [
   "default",
   "loading",
   "neednet"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-CAL-AGENDA": {
  "path": "screens/05-calendar/cal-agenda.html",
  "title": "Lịch dạng danh sách",
  "area": "05-calendar",
  "us": [
   "US-0701",
   "US-0714",
   "US-0712"
  ],
  "priority": "Must",
  "states": [
   "default",
   "empty",
   "loading",
   "error",
   "noaccess"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-CAL-COLOR": {
  "path": "screens/05-calendar/cal-color.html",
  "title": "Màu sự kiện",
  "area": "05-calendar",
  "us": [
   "US-0711",
   "US-0704",
   "US-0712",
   "US-0714"
  ],
  "priority": "Should",
  "states": [
   "default"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-CAL-DAY": {
  "path": "screens/05-calendar/cal-day.html",
  "title": "Lịch ngày",
  "area": "05-calendar",
  "us": [
   "US-0701",
   "US-0703",
   "US-0709",
   "US-0705",
   "US-0714",
   "US-0712"
  ],
  "priority": "Must",
  "states": [
   "default",
   "empty",
   "loading",
   "error",
   "noaccess"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-CAL-DELETE": {
  "path": "screens/05-calendar/cal-delete.html",
  "title": "Xóa sự kiện (lặp / không lặp)",
  "area": "05-calendar",
  "us": [
   "US-0704",
   "US-0706",
   "US-0712",
   "US-0714"
  ],
  "priority": "Must",
  "states": [
   "default",
   "single"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-CAL-EDIT": {
  "path": "screens/05-calendar/cal-edit.html",
  "title": "Tạo / sửa sự kiện",
  "area": "05-calendar",
  "us": [
   "US-0704",
   "US-0705",
   "US-0710",
   "US-0711",
   "US-0703",
   "US-0706",
   "US-0707",
   "US-0708",
   "US-0712",
   "US-0714"
  ],
  "priority": "Must",
  "states": [
   "default",
   "edit",
   "error"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-CAL-EVENT": {
  "path": "screens/05-calendar/cal-event.html",
  "title": "Chi tiết sự kiện",
  "area": "05-calendar",
  "us": [
   "US-0702",
   "US-0714",
   "US-0708",
   "US-0706",
   "US-0710",
   "US-0711"
  ],
  "priority": "Must",
  "states": [
   "default",
   "tz",
   "loading",
   "error"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-CAL-INVITEES": {
  "path": "screens/05-calendar/cal-invitees.html",
  "title": "Người tham gia sự kiện",
  "area": "05-calendar",
  "us": [
   "US-0707",
   "US-0712",
   "US-0714"
  ],
  "priority": "Must",
  "states": [
   "default",
   "empty"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-CAL-LOCATION": {
  "path": "screens/05-calendar/cal-location.html",
  "title": "Địa điểm sự kiện",
  "area": "05-calendar",
  "us": [
   "US-0710",
   "US-0704",
   "US-0712",
   "US-0714"
  ],
  "priority": "Should",
  "states": [
   "default",
   "link"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-CAL-MONTH": {
  "path": "screens/05-calendar/cal-month.html",
  "title": "Lịch tháng",
  "area": "05-calendar",
  "us": [
   "US-0701",
   "US-0714",
   "US-0703",
   "US-0705",
   "US-0712"
  ],
  "priority": "Must",
  "states": [
   "default",
   "empty",
   "loading",
   "error",
   "noaccess"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-CAL-OFFLINE": {
  "path": "screens/05-calendar/cal-offline.html",
  "title": "Tạo / sửa sự kiện khi ngoại tuyến",
  "area": "05-calendar",
  "us": [
   "US-0712",
   "US-0701",
   "US-0714"
  ],
  "priority": "Must",
  "states": [
   "default",
   "synced"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-CAL-QUICK": {
  "path": "screens/05-calendar/cal-quick.html",
  "title": "Tạo sự kiện nhanh",
  "area": "05-calendar",
  "us": [
   "US-0703",
   "US-0709",
   "US-0708",
   "US-0712",
   "US-0714"
  ],
  "priority": "Must",
  "states": [
   "default",
   "error",
   "noaccess"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-CAL-REPEAT": {
  "path": "screens/05-calendar/cal-repeat.html",
  "title": "Chọn kiểu lặp lại",
  "area": "05-calendar",
  "us": [
   "US-0706",
   "US-0704",
   "US-0708",
   "US-0712",
   "US-0714"
  ],
  "priority": "Must",
  "states": [
   "default",
   "custom",
   "ends"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-CAL-TIME": {
  "path": "screens/05-calendar/cal-time.html",
  "title": "Chọn giờ (bước 15 phút)",
  "area": "05-calendar",
  "us": [
   "US-0709",
   "US-0703",
   "US-0704",
   "US-0714"
  ],
  "priority": "Must",
  "states": [
   "default",
   "end",
   "invalid"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-CAL-TZ": {
  "path": "screens/05-calendar/cal-tz.html",
  "title": "Chọn múi giờ",
  "area": "05-calendar",
  "us": [
   "US-0708",
   "US-0705",
   "US-0706",
   "US-0712",
   "US-0714"
  ],
  "priority": "Must",
  "states": [
   "default",
   "empty"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-CAL-WEEK": {
  "path": "screens/05-calendar/cal-week.html",
  "title": "Lịch tuần",
  "area": "05-calendar",
  "us": [
   "US-0701",
   "US-0703",
   "US-0709",
   "US-0714",
   "US-0705",
   "US-0712"
  ],
  "priority": "Must",
  "states": [
   "default",
   "empty",
   "loading",
   "error",
   "noaccess"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-CAL-WIDGET": {
  "path": "screens/05-calendar/cal-widget.html",
  "title": "Widget lịch trên màn hình chính",
  "area": "05-calendar",
  "us": [
   "US-0715"
  ],
  "priority": "Could",
  "states": [
   "default",
   "loggedout",
   "offline"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-DAY-ASSIGN": {
  "path": "screens/06-calendar-notes/day-assign.html",
  "title": "Giao việc và đặt hạn trong ghi chú",
  "area": "06-calendar-notes",
  "us": [
   "US-0811",
   "US-0812"
  ],
  "priority": "Should",
  "states": [
   "default",
   "edit",
   "loading"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-DAY-CANVAS": {
  "path": "screens/06-calendar-notes/day-canvas.html",
  "title": "Một ngày: ghi chú + sự kiện + việc đến hạn",
  "area": "06-calendar-notes",
  "us": [
   "US-0810",
   "US-0812",
   "US-0813",
   "US-0809",
   "US-0801"
  ],
  "priority": "Should",
  "states": [
   "default",
   "empty",
   "loading",
   "error"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-DAY-DAILY": {
  "path": "screens/06-calendar-notes/day-daily.html",
  "title": "Ghi chú hằng ngày (dùng chung)",
  "area": "06-calendar-notes",
  "us": [
   "US-0809",
   "US-0810"
  ],
  "priority": "Should",
  "states": [
   "default",
   "empty",
   "loading"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-DAY-DONE": {
  "path": "screens/06-calendar-notes/day-done.html",
  "title": "Đánh dấu hoàn thành ở cả lịch và ghi chú",
  "area": "06-calendar-notes",
  "us": [
   "US-0813",
   "US-0812",
   "US-0811"
  ],
  "priority": "Should",
  "states": [
   "default",
   "loading"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-DAY-DUE": {
  "path": "screens/06-calendar-notes/day-due.html",
  "title": "Công việc có hạn trên lịch",
  "area": "06-calendar-notes",
  "us": [
   "US-0812",
   "US-0813",
   "US-0810"
  ],
  "priority": "Should",
  "states": [
   "default",
   "empty",
   "loading",
   "error"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-EVN-ACCESS": {
  "path": "screens/06-calendar-notes/evn-access.html",
  "title": "Ai xem và sửa ghi chú sự kiện",
  "area": "06-calendar-notes",
  "us": [
   "US-0804",
   "US-0806"
  ],
  "priority": "Must",
  "states": [
   "default",
   "loading",
   "error",
   "denied"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-EVN-DELETED": {
  "path": "screens/06-calendar-notes/evn-deleted.html",
  "title": "Sự kiện đã xóa, ghi chú vẫn còn",
  "area": "06-calendar-notes",
  "us": [
   "US-0805",
   "US-0804"
  ],
  "priority": "Should",
  "states": [
   "default",
   "blank",
   "loading"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-EVN-MEETING": {
  "path": "screens/06-calendar-notes/evn-meeting.html",
  "title": "Chế độ họp: bấm giờ chương trình, ghi nhanh quyết định và việc",
  "area": "06-calendar-notes",
  "us": [
   "US-0803",
   "US-0801",
   "US-0811"
  ],
  "priority": "Should",
  "states": [
   "default",
   "summary"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-EVN-NOTE": {
  "path": "screens/06-calendar-notes/evn-note.html",
  "title": "Ghi chú sự kiện — tờ họp",
  "area": "06-calendar-notes",
  "us": [
   "US-0801",
   "US-0802",
   "US-0803",
   "US-0811",
   "US-0813"
  ],
  "priority": "Must",
  "states": [
   "default",
   "empty",
   "loading",
   "error"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-EVN-OFFLINE": {
  "path": "screens/06-calendar-notes/evn-offline.html",
  "title": "Ghi chú sự kiện khi ngoại tuyến",
  "area": "06-calendar-notes",
  "us": [
   "US-0806",
   "US-0803",
   "US-0801"
  ],
  "priority": "Must",
  "states": [
   "default",
   "notloaded",
   "loading"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-EVN-PREVIOUS": {
  "path": "screens/06-calendar-notes/evn-previous.html",
  "title": "Ghi chú lần họp trước cạnh lần này",
  "area": "06-calendar-notes",
  "us": [
   "US-0808",
   "US-0807",
   "US-0811"
  ],
  "priority": "Should",
  "states": [
   "default",
   "noprev",
   "notloaded",
   "denied",
   "loading"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-EVN-SERIES": {
  "path": "screens/06-calendar-notes/evn-series.html",
  "title": "Các lần họp của chuỗi lặp — mỗi lần một ghi chú",
  "area": "06-calendar-notes",
  "us": [
   "US-0807",
   "US-0806"
  ],
  "priority": "Should",
  "states": [
   "default",
   "empty",
   "loading",
   "error"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-MEET-FIND": {
  "path": "screens/06-calendar-notes/meet-find.html",
  "title": "Tìm trong ghi chú họp",
  "area": "06-calendar-notes",
  "us": [
   "NS-21"
  ],
  "priority": "Should",
  "states": [
   "default",
   "empty",
   "offline"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-MEET-IDEAS": {
  "path": "screens/06-calendar-notes/meet-ideas.html",
  "title": "Ý tưởng: ghi chú họp trên Lịch",
  "area": "06-calendar-notes",
  "us": [
   "NS-19"
  ],
  "priority": "Could",
  "states": [
   "default"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-MEET-MARKS": {
  "path": "screens/06-calendar-notes/meet-marks.html",
  "title": "Họp và ghi chú trên lịch",
  "area": "06-calendar-notes",
  "us": [
   "NS-20"
  ],
  "priority": "Should",
  "states": [
   "default",
   "empty"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-MEET-SERIES": {
  "path": "screens/06-calendar-notes/meet-series.html",
  "title": "Dòng thời gian chuỗi họp",
  "area": "06-calendar-notes",
  "us": [
   "NS-22"
  ],
  "priority": "Could",
  "states": [
   "default",
   "empty"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-MEET-TODO": {
  "path": "screens/06-calendar-notes/meet-todo.html",
  "title": "Việc từ cuộc họp",
  "area": "06-calendar-notes",
  "us": [
   "NS-23"
  ],
  "priority": "Could",
  "states": [
   "default",
   "empty"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-GCAL-CONNECT": {
  "path": "screens/07-google-calendar/gcal-connect.html",
  "title": "Kết nối Lịch Google",
  "area": "07-google-calendar",
  "us": [
   "US-0901"
  ],
  "priority": "Should",
  "states": [
   "default",
   "consent",
   "pick",
   "done",
   "denied",
   "blocked",
   "offline"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-GCAL-DISCONNECT": {
  "path": "screens/07-google-calendar/gcal-disconnect.html",
  "title": "Ngắt kết nối Lịch Google và thu hồi quyền",
  "area": "07-google-calendar",
  "us": [
   "US-0905"
  ],
  "priority": "Must",
  "states": [
   "default",
   "offline",
   "done",
   "pending"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-GCAL-ERROR": {
  "path": "screens/07-google-calendar/gcal-error.html",
  "title": "Kết nối Lịch Google hết hạn hoặc lỗi",
  "area": "07-google-calendar",
  "us": [
   "US-0904"
  ],
  "priority": "Should",
  "states": [
   "default",
   "revoked",
   "rate",
   "offline",
   "fixed"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-GCAL-OVERLAY": {
  "path": "screens/07-google-calendar/gcal-overlay.html",
  "title": "Lịch có lớp Google (chỉ mình tôi thấy)",
  "area": "07-google-calendar",
  "us": [
   "US-0902",
   "US-0903"
  ],
  "priority": "Should",
  "states": [
   "default",
   "empty",
   "loading",
   "offline",
   "nocache",
   "error"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-NOTIF-DENIED": {
  "path": "screens/08-notifications-sync/notif-denied.html",
  "title": "Bật lại thông báo trong cài đặt máy",
  "area": "08-notifications-sync",
  "us": [
   "US-1001",
   "US-1005"
  ],
  "priority": "Must",
  "states": [
   "default"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-NOTIF-LIST": {
  "path": "screens/08-notifications-sync/notif-list.html",
  "title": "Thông báo",
  "area": "08-notifications-sync",
  "us": [
   "US-1009",
   "US-1010",
   "US-1001",
   "US-1008"
  ],
  "priority": "Should",
  "states": [
   "default",
   "empty",
   "loading",
   "error",
   "denied"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-NOTIF-OSPROMPT": {
  "path": "screens/08-notifications-sync/notif-osprompt.html",
  "title": "Hộp thoại quyền của hệ điều hành",
  "area": "08-notifications-sync",
  "us": [
   "US-1001"
  ],
  "priority": "Must",
  "states": [
   "default"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-NOTIF-PRIMER": {
  "path": "screens/08-notifications-sync/notif-primer.html",
  "title": "Giải thích thông báo",
  "area": "08-notifications-sync",
  "us": [
   "US-1001"
  ],
  "priority": "Must",
  "states": [
   "default"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-NOTIF-PUSH": {
  "path": "screens/08-notifications-sync/notif-push.html",
  "title": "Màn hình khóa: thông báo đẩy",
  "area": "08-notifications-sync",
  "us": [
   "US-1002",
   "US-1003",
   "US-1006",
   "US-1007",
   "US-1008",
   "US-1010",
   "US-1011"
  ],
  "priority": "Must",
  "states": [
   "default",
   "lost"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-NOTIF-REMINDER": {
  "path": "screens/08-notifications-sync/notif-reminder.html",
  "title": "Lời nhắc trước sự kiện",
  "area": "08-notifications-sync",
  "us": [
   "US-1004",
   "US-1003"
  ],
  "priority": "Must",
  "states": [
   "default",
   "denied"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-NOTIF-SETTINGS": {
  "path": "screens/08-notifications-sync/notif-settings.html",
  "title": "Cài đặt thông báo",
  "area": "08-notifications-sync",
  "us": [
   "US-1005",
   "US-1001",
   "US-1004",
   "US-1006",
   "US-1007",
   "US-1008"
  ],
  "priority": "Must",
  "states": [
   "default",
   "denied"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-PRIV-CONSENT": {
  "path": "screens/08-notifications-sync/priv-consent.html",
  "title": "Chia sẻ dữ liệu sử dụng (đồng ý đo lường; trong luồng mở đầu: sau Đăng nhập, trước Giới thiệu)",
  "area": "08-notifications-sync",
  "us": [
   "US-1401",
   "US-1403"
  ],
  "priority": "Must",
  "states": [
   "default",
   "update"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-PRIV-CRASH": {
  "path": "screens/08-notifications-sync/priv-crash.html",
  "title": "Báo lỗi không lộ nội dung",
  "area": "08-notifications-sync",
  "us": [
   "US-1404",
   "US-1401",
   "US-1402"
  ],
  "priority": "Must",
  "states": [
   "default",
   "off"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-PRIV-KILLSWITCH": {
  "path": "screens/08-notifications-sync/priv-killswitch.html",
  "title": "Tính năng tạm thời tắt",
  "area": "08-notifications-sync",
  "us": [
   "US-1405",
   "US-1106"
  ],
  "priority": "Must",
  "states": [
   "default",
   "enabled"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-PRIV-MANAGE": {
  "path": "screens/08-notifications-sync/priv-manage.html",
  "title": "Quyền riêng tư và dữ liệu sử dụng",
  "area": "08-notifications-sync",
  "us": [
   "US-1402",
   "US-1403",
   "US-1404",
   "US-1401"
  ],
  "priority": "Must",
  "states": [
   "default",
   "off"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-SYNC-CONFLICT": {
  "path": "screens/08-notifications-sync/sync-conflict.html",
  "title": "Gộp thay đổi (xung đột)",
  "area": "08-notifications-sync",
  "us": [
   "US-1107",
   "US-0408",
   "US-1106"
  ],
  "priority": "Must",
  "states": [
   "default"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-SYNC-LOADING": {
  "path": "screens/08-notifications-sync/sync-loading.html",
  "title": "Mở app thấy ngay dữ liệu đã lưu",
  "area": "08-notifications-sync",
  "us": [
   "US-1101",
   "US-1106"
  ],
  "priority": "Must",
  "states": [
   "default",
   "loading",
   "revoked"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-SYNC-NEEDNET": {
  "path": "screens/08-notifications-sync/sync-neednet.html",
  "title": "Thao tác nào cần mạng",
  "area": "08-notifications-sync",
  "us": [
   "US-1103",
   "US-1106"
  ],
  "priority": "Should",
  "states": [
   "default"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-SYNC-OFFLINE": {
  "path": "screens/08-notifications-sync/sync-offline.html",
  "title": "Xem dữ liệu đã tải khi ngoại tuyến",
  "area": "08-notifications-sync",
  "us": [
   "US-1102",
   "US-1106",
   "US-0408"
  ],
  "priority": "Must",
  "states": [
   "default",
   "nodata"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-SYNC-PENDING": {
  "path": "screens/08-notifications-sync/sync-pending.html",
  "title": "Thay đổi chưa đồng bộ",
  "area": "08-notifications-sync",
  "us": [
   "US-1104",
   "US-1105",
   "US-1106"
  ],
  "priority": "Must",
  "states": [
   "default",
   "empty",
   "storage"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-SYNC-REJECTED": {
  "path": "screens/08-notifications-sync/sync-rejected.html",
  "title": "Thay đổi bị từ chối",
  "area": "08-notifications-sync",
  "us": [
   "US-1107",
   "US-1105",
   "US-1106",
   "US-1104"
  ],
  "priority": "Must",
  "states": [
   "default",
   "deleted",
   "removed"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-SYNC-STATUS": {
  "path": "screens/08-notifications-sync/sync-status.html",
  "title": "Trung tâm đồng bộ",
  "area": "08-notifications-sync",
  "us": [
   "US-1106",
   "US-1105",
   "US-1104",
   "US-1107"
  ],
  "priority": "Must",
  "states": [
   "default",
   "syncing",
   "synced",
   "offline",
   "error"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-PLAN-CURRENT": {
  "path": "screens/09-settings-plans/plan-current.html",
  "title": "Gói hiện tại và giới hạn",
  "area": "09-settings-plans",
  "us": [
   "US-1301"
  ],
  "priority": "Should",
  "states": [
   "default",
   "paid",
   "over",
   "loading",
   "error"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-PLAN-LIMIT": {
  "path": "screens/09-settings-plans/plan-limit.html",
  "title": "Chạm giới hạn gói",
  "area": "09-settings-plans",
  "us": [
   "US-1305"
  ],
  "priority": "Should",
  "states": [
   "default",
   "members",
   "storage",
   "kept"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-PLAN-MANAGE": {
  "path": "screens/09-settings-plans/plan-manage.html",
  "title": "Điều khoản và quản lý đăng ký",
  "area": "09-settings-plans",
  "us": [
   "US-1304"
  ],
  "priority": "Should",
  "states": [
   "default",
   "free",
   "cancelled"
  ],
  "kind": "screen",
  "roles": "owner",
  "flows": []
 },
 "SCR-PLAN-RESTORE": {
  "path": "screens/09-settings-plans/plan-restore.html",
  "title": "Khôi phục giao dịch mua",
  "area": "09-settings-plans",
  "us": [
   "US-1303"
  ],
  "priority": "Should",
  "states": [
   "default",
   "scanning",
   "found",
   "none",
   "expired",
   "error"
  ],
  "kind": "screen",
  "roles": "owner",
  "flows": []
 },
 "SCR-PLAN-STORE": {
  "path": "screens/09-settings-plans/plan-store.html",
  "title": "Thanh toán qua cửa hàng",
  "area": "09-settings-plans",
  "us": [
   "US-1302"
  ],
  "priority": "Should",
  "states": [
   "default",
   "success",
   "cancel",
   "failed",
   "pending"
  ],
  "kind": "screen",
  "roles": "owner",
  "flows": []
 },
 "SCR-PLAN-UPGRADE": {
  "path": "screens/09-settings-plans/plan-upgrade.html",
  "title": "So sánh và chọn gói",
  "area": "09-settings-plans",
  "us": [
   "US-1302",
   "US-1304"
  ],
  "priority": "Should",
  "states": [
   "default"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-SET-ABOUT": {
  "path": "screens/09-settings-plans/set-about.html",
  "title": "Trợ giúp và phiên bản",
  "area": "09-settings-plans",
  "us": [
   "US-1207",
   "US-0111"
  ],
  "priority": "Must",
  "states": [
   "default"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-SET-APPEARANCE": {
  "path": "screens/09-settings-plans/set-appearance.html",
  "title": "Giao diện sáng/tối",
  "area": "09-settings-plans",
  "us": [
   "US-1205"
  ],
  "priority": "Should",
  "states": [
   "default"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-SET-EXPORT": {
  "path": "screens/09-settings-plans/set-export.html",
  "title": "Xuất dữ liệu không gian",
  "area": "09-settings-plans",
  "us": [
   "US-1504"
  ],
  "priority": "Could",
  "states": [
   "default",
   "running",
   "done",
   "error"
  ],
  "kind": "screen",
  "roles": "owner",
  "flows": []
 },
 "SCR-SET-HOME": {
  "path": "screens/09-settings-plans/set-home.html",
  "title": "Cài đặt",
  "area": "09-settings-plans",
  "us": [
   "US-1207",
   "US-1202",
   "US-1205",
   "US-1206",
   "US-1203",
   "CS-01",
   "CS-13",
   "CS-14",
   "CS-15"
  ],
  "priority": "Must",
  "states": [
   "default",
   "loading",
   "signedout"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-SET-LANG": {
  "path": "screens/09-settings-plans/set-lang.html",
  "title": "Ngôn ngữ",
  "area": "09-settings-plans",
  "us": [
   "US-1202"
  ],
  "priority": "Must",
  "states": [
   "default"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-SET-LAYOUT": {
  "path": "screens/09-settings-plans/set-layout.html",
  "title": "Bố cục và xoay màn hình",
  "area": "09-settings-plans",
  "us": [
   "US-1203",
   "US-1204"
  ],
  "priority": "Must",
  "states": [
   "default"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-SET-REPORT": {
  "path": "screens/09-settings-plans/set-report.html",
  "title": "Báo cáo nội dung lạm dụng",
  "area": "09-settings-plans",
  "us": [
   "US-1208"
  ],
  "priority": "Should",
  "states": [
   "default",
   "sent",
   "error",
   "noaccess"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-SET-SHORTCUTS": {
  "path": "screens/09-settings-plans/set-shortcuts.html",
  "title": "Phím tắt iPad",
  "area": "09-settings-plans",
  "us": [
   "US-1209"
  ],
  "priority": "Could",
  "states": [
   "default"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-SET-TEXT": {
  "path": "screens/09-settings-plans/set-text.html",
  "title": "Cỡ chữ và trợ năng",
  "area": "09-settings-plans",
  "us": [
   "US-1206"
  ],
  "priority": "Must",
  "states": [
   "default"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-LINK-OPEN": {
  "path": "screens/10-share-links/link-open.html",
  "title": "App mở liên kết",
  "area": "10-share-links",
  "us": [
   "US-1604",
   "US-1605"
  ],
  "priority": "Must",
  "states": [
   "default",
   "need-login",
   "no-permission",
   "not-found",
   "trash",
   "offline",
   "offline-cached",
   "loading"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-LINK-PREVIEW": {
  "path": "screens/10-share-links/link-preview.html",
  "title": "Xem trước liên kết trong chat Zalo/LINE",
  "area": "10-share-links",
  "us": [
   "US-1607"
  ],
  "priority": "Must",
  "states": [
   "default"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-LINK-PUBLIC": {
  "path": "screens/10-share-links/link-public.html",
  "title": "Trang liên kết công khai chỉ đọc",
  "area": "10-share-links",
  "us": [
   "US-1608"
  ],
  "priority": "Could",
  "states": [
   "default",
   "disabled",
   "notfound",
   "loading"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-LINK-WEB": {
  "path": "screens/10-share-links/link-web.html",
  "title": "Trang đích web khi chưa cài app",
  "area": "10-share-links",
  "us": [
   "US-1606",
   "US-1604"
  ],
  "priority": "Must",
  "states": [
   "default",
   "android",
   "desktop",
   "inapp"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-SHARE-EVENT": {
  "path": "screens/10-share-links/share-event.html",
  "title": "Chia sẻ sự kiện",
  "area": "10-share-links",
  "us": [
   "US-1602"
  ],
  "priority": "Must",
  "states": [
   "default",
   "offline",
   "nolink",
   "deleted"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-SHARE-INVITE": {
  "path": "screens/10-share-links/share-invite.html",
  "title": "Gửi liên kết mời qua Zalo, LINE",
  "area": "10-share-links",
  "us": [
   "US-1603"
  ],
  "priority": "Must",
  "states": [
   "default",
   "offline",
   "nolink",
   "expired"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-SHARE-NOTE": {
  "path": "screens/10-share-links/share-note.html",
  "title": "Chia sẻ ghi chú",
  "area": "10-share-links",
  "us": [
   "US-1601",
   "US-1608"
  ],
  "priority": "Must",
  "states": [
   "default",
   "offline",
   "nolink",
   "trash",
   "noaccess"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-LIVE-BOARD": {
  "path": "screens/11-live-meeting/live-board.html",
  "title": "Bảng vẽ họp trực tiếp (Vẽ & ghi)",
  "area": "11-live-meeting",
  "us": [
   "LS-03",
   "LS-06",
   "LS-08",
   "LS-09",
   "US-0401",
   "US-0402",
   "US-0403",
   "US-0306",
   "US-0407",
   "US-0408",
   "US-0803"
  ],
  "priority": "Should",
  "states": [
   "default",
   "locked",
   "offline",
   "viewer",
   "empty",
   "spotlight"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-LIVE-END": {
  "path": "screens/11-live-meeting/live-end.html",
  "title": "Kết thúc họp: tóm tắt tự sinh và lưu",
  "area": "11-live-meeting",
  "us": [
   "LS-07",
   "LS-08",
   "US-0802",
   "US-0812",
   "US-0811",
   "US-0803",
   "US-0813",
   "US-1104"
  ],
  "priority": "Should",
  "states": [
   "default",
   "empty",
   "ended-by-other",
   "offline"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-LIVE-HOST": {
  "path": "screens/11-live-meeting/live-host.html",
  "title": "Ngăn điều khiển của điều phối",
  "area": "11-live-meeting",
  "us": [
   "LS-06",
   "LS-01",
   "LS-07",
   "LS-09",
   "US-0803",
   "US-0402",
   "US-0802"
  ],
  "priority": "Should",
  "states": [
   "default",
   "readonly",
   "sheet",
   "ended"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-LIVE-JOIN": {
  "path": "screens/11-live-meeting/live-join.html",
  "title": "Sảnh vào phòng họp (chọn chế độ)",
  "area": "11-live-meeting",
  "us": [
   "LS-02",
   "LS-05",
   "US-0402",
   "US-0407",
   "US-0801"
  ],
  "priority": "Should",
  "states": [
   "default",
   "notstarted",
   "ended",
   "full",
   "need-login"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-LIVE-MINUTES": {
  "path": "screens/11-live-meeting/live-minutes.html",
  "title": "Biên bản trực tiếp",
  "area": "11-live-meeting",
  "us": [
   "LS-04",
   "LS-07",
   "LS-08",
   "US-0803",
   "US-0811",
   "US-0813",
   "US-0812",
   "US-0407",
   "US-0408"
  ],
  "priority": "Must",
  "states": [
   "default",
   "empty",
   "readonly",
   "offline",
   "bytime"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-LIVE-MODES": {
  "path": "screens/11-live-meeting/live-modes.html",
  "title": "Vai trò × Chế độ × Làn (giải thích tương tác)",
  "area": "11-live-meeting",
  "us": [
   "LS-02",
   "LS-03",
   "LS-04",
   "LS-05",
   "US-0213",
   "US-0407",
   "US-0402"
  ],
  "priority": "Should",
  "states": [
   "default"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-LIVE-OFFLINE": {
  "path": "screens/11-live-meeting/live-offline.html",
  "title": "Rớt mạng giữa họp (lưu cục bộ, gộp khi có lại)",
  "area": "11-live-meeting",
  "us": [
   "LS-08",
   "US-1104",
   "US-1105",
   "US-0408",
   "US-1107",
   "US-1102"
  ],
  "priority": "Must",
  "states": [
   "default",
   "viewer",
   "locked"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-LIVE-PEOPLE": {
  "path": "screens/11-live-meeting/live-people.html",
  "title": "Người trong phòng họp",
  "area": "11-live-meeting",
  "us": [
   "LS-02",
   "LS-05",
   "LS-06",
   "LS-09",
   "US-0402",
   "US-0403",
   "US-0407"
  ],
  "priority": "Should",
  "states": [
   "default",
   "empty",
   "offline"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-LIVE-REPLAY": {
  "path": "screens/11-live-meeting/live-replay.html",
  "title": "Phát lại bảng họp",
  "area": "11-live-meeting",
  "us": [
   "LS-03",
   "LS-07",
   "US-0507",
   "US-0402",
   "US-0803"
  ],
  "priority": "Could",
  "states": [
   "default",
   "empty"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-LIVE-START": {
  "path": "screens/11-live-meeting/live-start.html",
  "title": "Bắt đầu họp trực tiếp (điều phối)",
  "area": "11-live-meeting",
  "us": [
   "LS-01",
   "LS-06",
   "US-0801",
   "US-0803",
   "US-0802"
  ],
  "priority": "Should",
  "states": [
   "default",
   "noperm",
   "offline",
   "live"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-LIVE-TYPE": {
  "path": "screens/11-live-meeting/live-type.html",
  "title": "Gõ nhanh (họp trực tiếp)",
  "area": "11-live-meeting",
  "us": [
   "LS-04",
   "LS-02",
   "LS-08",
   "US-0803",
   "US-0811",
   "US-0813",
   "US-0402",
   "US-0407",
   "US-0408"
  ],
  "priority": "Must",
  "states": [
   "default",
   "readonly",
   "offline",
   "empty",
   "locked"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-LIVE-WATCH": {
  "path": "screens/11-live-meeting/live-watch.html",
  "title": "Chỉ xem và theo dõi (họp trực tiếp)",
  "area": "11-live-meeting",
  "us": [
   "LS-05",
   "LS-09",
   "LS-10",
   "LS-08",
   "LS-02",
   "US-0407",
   "US-0402",
   "US-0403",
   "US-0408",
   "US-0601"
  ],
  "priority": "Should",
  "states": [
   "default",
   "following",
   "free",
   "lowdata",
   "offline",
   "ended",
   "reactionsoff"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-SET-ACCOUNT": {
  "path": "screens/12-settings-more/set-account.html",
  "title": "Tài khoản (trung tâm tài khoản)",
  "area": "12-settings-more",
  "us": [
   "CS-10",
   "CS-01",
   "US-0104",
   "US-0105",
   "US-0107",
   "US-1011"
  ],
  "priority": "Should",
  "states": [
   "default",
   "loading",
   "offline",
   "single",
   "alert"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-SET-APPLOCK": {
  "path": "screens/12-settings-more/set-applock.html",
  "title": "Thiết lập khóa ứng dụng",
  "area": "12-settings-more",
  "us": [
   "CS-09",
   "CS-01",
   "US-0105"
  ],
  "priority": "Could",
  "states": [
   "default",
   "set",
   "confirm",
   "success",
   "wrong",
   "locked",
   "forgot"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-SET-CALENDAR": {
  "path": "screens/12-settings-more/set-calendar.html",
  "title": "Cài đặt lịch",
  "area": "12-settings-more",
  "us": [
   "CS-06",
   "CS-01",
   "US-0701",
   "US-0706",
   "US-0709",
   "US-0708",
   "US-1004"
  ],
  "priority": "Should",
  "states": [
   "default"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-SET-DEVICES": {
  "path": "screens/12-settings-more/set-devices.html",
  "title": "Thiết bị đã đăng nhập",
  "area": "12-settings-more",
  "us": [
   "CS-10",
   "US-1011",
   "US-0105"
  ],
  "priority": "Should",
  "states": [
   "default",
   "empty",
   "offline",
   "alert"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-SET-GESTURES": {
  "path": "screens/12-settings-more/set-gestures.html",
  "title": "Cử chỉ và phản hồi",
  "area": "12-settings-more",
  "us": [
   "CS-05",
   "CS-01",
   "US-0309",
   "US-0311",
   "NFR-020"
  ],
  "priority": "Could",
  "states": [
   "default",
   "duplicate"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-SET-HELP": {
  "path": "screens/12-settings-more/set-help.html",
  "title": "Hỗ trợ (liên hệ, phiên bản app, điều khoản)",
  "area": "12-settings-more",
  "us": [
   "CS-15",
   "US-1207",
   "US-1201",
   "US-1208",
   "US-0111"
  ],
  "priority": "Must",
  "states": [
   "default",
   "search",
   "offline",
   "sent"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-SET-LOG": {
  "path": "screens/12-settings-more/set-log.html",
  "title": "Nhật ký cài đặt",
  "area": "12-settings-more",
  "us": [
   "CS-13",
   "CS-01",
   "US-1207"
  ],
  "priority": "Could",
  "states": [
   "default",
   "empty"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-SET-NOTES": {
  "path": "screens/12-settings-more/set-notes.html",
  "title": "Cài đặt ghi chú",
  "area": "12-settings-more",
  "us": [
   "CS-07",
   "CS-01",
   "US-0301",
   "US-0304",
   "US-0305",
   "US-0307"
  ],
  "priority": "Could",
  "states": [
   "default"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-SET-OFFLINE": {
  "path": "screens/12-settings-more/set-offline.html",
  "title": "Dùng khi không có mạng",
  "area": "12-settings-more",
  "us": [
   "CS-11",
   "CS-01",
   "US-1102",
   "US-1105",
   "US-1106",
   "US-0712"
  ],
  "priority": "Should",
  "states": [
   "default",
   "offline",
   "downloading"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-SET-PERSONALIZE": {
  "path": "screens/12-settings-more/set-personalize.html",
  "title": "Studio giao diện",
  "area": "12-settings-more",
  "us": [
   "CS-02",
   "CS-03",
   "CS-01",
   "US-1205",
   "US-1206"
  ],
  "priority": "Could",
  "states": [
   "default",
   "changed"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-SET-PRIVACY": {
  "path": "screens/12-settings-more/set-privacy.html",
  "title": "Quyền riêng tư và dữ liệu (đồng ý, chính sách, xem lại giới thiệu)",
  "area": "12-settings-more",
  "us": [
   "CS-09",
   "CS-01",
   "US-1402",
   "US-1403",
   "US-1404",
   "US-1405",
   "US-0107",
   "US-0111",
   "US-1504"
  ],
  "priority": "Must",
  "states": [
   "default",
   "offline"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-SET-QUICK": {
  "path": "screens/12-settings-more/set-quick.html",
  "title": "Bảng cài đặt nhanh",
  "area": "12-settings-more",
  "us": [
   "CS-14",
   "CS-11",
   "US-1205",
   "US-1206",
   "US-1005",
   "US-1102"
  ],
  "priority": "Could",
  "states": [
   "default",
   "calendar",
   "muted"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-SET-REACH": {
  "path": "screens/12-settings-more/set-reach.html",
  "title": "Hiệu chỉnh vùng với tới của ngón cái",
  "area": "12-settings-more",
  "us": [
   "CS-04",
   "CS-03",
   "CS-01",
   "US-1206",
   "US-1203",
   "NFR-020"
  ],
  "priority": "Could",
  "states": [
   "default",
   "measured"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-SET-REGION": {
  "path": "screens/12-settings-more/set-region.html",
  "title": "Ngôn ngữ và khu vực",
  "area": "12-settings-more",
  "us": [
   "CS-08",
   "CS-01",
   "US-0708",
   "US-0701",
   "US-0709",
   "US-1202"
  ],
  "priority": "Should",
  "states": [
   "default"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-SET-SCOPES": {
  "path": "screens/12-settings-more/set-scopes.html",
  "title": "Phạm vi cài đặt",
  "area": "12-settings-more",
  "us": [
   "CS-01",
   "US-1207",
   "US-1202",
   "US-1205",
   "US-1206"
  ],
  "priority": "Should",
  "states": [
   "default"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-SET-SECURITY": {
  "path": "screens/12-settings-more/set-security.html",
  "title": "Bảo mật",
  "area": "12-settings-more",
  "us": [
   "CS-09",
   "CS-01"
  ],
  "priority": "Could",
  "states": [
   "default",
   "offline"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-SET-SETUP": {
  "path": "screens/12-settings-more/set-setup.html",
  "title": "Tùy chỉnh lần đầu",
  "area": "12-settings-more",
  "us": [
   "CS-14",
   "CS-08",
   "CS-03",
   "US-1201",
   "US-1202",
   "US-1205",
   "US-1206",
   "US-1001"
  ],
  "priority": "Could",
  "states": [
   "default",
   "summary"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-SET-STORAGE": {
  "path": "screens/12-settings-more/set-storage.html",
  "title": "Dung lượng trên máy",
  "area": "12-settings-more",
  "us": [
   "CS-11",
   "CS-01",
   "US-1102",
   "US-1104",
   "US-1105",
   "US-1504"
  ],
  "priority": "Should",
  "states": [
   "default",
   "pending",
   "cleared"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-SET-SYNC": {
  "path": "screens/12-settings-more/set-sync.html",
  "title": "Cài đặt đồng bộ",
  "area": "12-settings-more",
  "us": [
   "CS-11",
   "CS-01",
   "US-1105",
   "US-1106",
   "US-1104",
   "US-1103"
  ],
  "priority": "Should",
  "states": [
   "default",
   "paused",
   "wifiwait",
   "offline"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-SET-WHATSNEW": {
  "path": "screens/12-settings-more/set-whatsnew.html",
  "title": "Có gì mới",
  "area": "12-settings-more",
  "us": [
   "CS-15",
   "US-1207",
   "US-1201",
   "US-1202"
  ],
  "priority": "Should",
  "states": [
   "default",
   "allread"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 },
 "SCR-SET-WSADMIN": {
  "path": "screens/12-settings-more/set-wsadmin.html",
  "title": "Cài đặt không gian (quản trị)",
  "area": "12-settings-more",
  "us": [
   "CS-12",
   "CS-01",
   "US-0213",
   "US-0202",
   "US-0205",
   "US-0312",
   "US-0809",
   "US-1608"
  ],
  "priority": "Should",
  "states": [
   "default",
   "readonly",
   "loading",
   "offline"
  ],
  "kind": "screen",
  "roles": "owner,admin,editor,commenter,viewer",
  "flows": []
 }
};
