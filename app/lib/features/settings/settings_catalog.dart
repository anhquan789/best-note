import '../../core/models/workspace_role.dart';

/// Danh mục cài đặt của SCR-SET-HOME (nguồn: prototype 09-settings-plans/set-home, 9 nhóm chính thức; nhóm "Thêm — sau 1.0" chưa đưa vào).
/// `route` rỗng nghĩa là màn đó chưa làm: chạm sẽ báo "sẽ có ở bước sau". TODO(i18n): chuỗi chuyển sang ARB cùng đợt i18n.
class SettingsItem {
  const SettingsItem({required this.id, required this.icon, required this.title, this.desc, this.keywords = '', this.route = '', this.minRole, this.maxRole, this.onlyOwner = false, this.danger = false, this.needsAuth = false});
  final String id, icon, title, keywords, route;
  final String? desc;

  /// Vai trò thấp nhất thấy mục này (ví dụ admin: owner và admin thấy).
  final WorkspaceRole? minRole;

  /// Vai trò cao nhất thấy mục này (ví dụ admin: admin, editor… thấy nhưng owner thì không — "Rời không gian").
  final WorkspaceRole? maxRole;
  final bool onlyOwner, danger, needsAuth;

  /// Mục có thấy được với [role] và trạng thái đăng nhập [signedIn] không.
  bool visibleTo(WorkspaceRole role, {required bool signedIn}) {
    if (needsAuth && !signedIn) return false;
    // Thứ tự quyền: owner(0) > admin(1) > editor(2) > commenter(3) > viewer(4) theo chỉ số enum, nhỏ hơn là quyền cao hơn.
    if (onlyOwner && role != WorkspaceRole.owner) return false;
    if (minRole != null && role.index > minRole!.index) return false;
    if (maxRole != null && role.index < maxRole!.index) return false;
    return true;
  }
}

class SettingsGroup {
  const SettingsGroup({required this.id, required this.icon, required this.colorIndex, required this.title, required this.desc, required this.items, this.needsAuth = false});
  final String id, icon, title, desc;

  /// Màu nhóm lấy từ `eventColors[colorIndex]` (token), không hardcode.
  final int colorIndex;
  final List<SettingsItem> items;
  final bool needsAuth;
}

const settingsGroups = <SettingsGroup>[
  SettingsGroup(id: 'account', icon: 'user', colorIndex: 1, needsAuth: true, title: 'Tài khoản', desc: 'Hồ sơ, đăng nhập, thiết bị đã đăng nhập', items: [
    SettingsItem(id: 'profile', icon: 'user', title: 'Hồ sơ', desc: 'Tên, ảnh đại diện, ngôn ngữ', keywords: 'ho so profile ten anh dai dien avatar account tai khoan', route: '/settings/profile'),
    SettingsItem(id: 'account', icon: 'lock', title: 'Tài khoản và đăng nhập', desc: 'Đăng nhập đã liên kết, bảo mật tài khoản', keywords: 'tai khoan dang nhap google apple lien ket bao mat', route: '/settings/account'),
    SettingsItem(id: 'applock', icon: 'lock', title: 'Khóa ứng dụng', desc: 'Hỏi xác thực khi mở app', keywords: 'khoa ung dung app lock sinh trac hoc face id van tay mat ma bao mat', route: '/settings/applock'),
    SettingsItem(id: 'devices', icon: 'user', title: 'Thiết bị đã đăng nhập', desc: 'Đăng xuất từ xa, máy lạ', keywords: 'thiet bi may dang nhap dang xuat tu xa ipad iphone', route: '/settings/devices'),
    SettingsItem(id: 'security', icon: 'shield', title: 'Bảo mật', desc: 'Khóa ứng dụng, đăng nhập máy mới', keywords: 'bao mat security khoa ung dung dang nhap may moi mat khau xac minh', route: '/settings/security'),
  ]),
  SettingsGroup(id: 'ws', icon: 'users', colorIndex: 4, needsAuth: true, title: 'Không gian làm việc', desc: 'Quản trị, thành viên, vai trò, xuất dữ liệu', items: [
    SettingsItem(id: 'ws-settings', icon: 'settings', title: 'Cài đặt của không gian', desc: 'Tên, màu, chuyển quyền', keywords: 'khong gian workspace cai dat ten mau', route: '/settings/workspace', minRole: WorkspaceRole.admin),
    SettingsItem(id: 'ws-admin', icon: 'shield', title: 'Quản trị không gian', desc: 'Vai trò mặc định, liên kết công khai, thùng rác', keywords: 'quan tri khong gian admin vai tro lien ket cong khai thung rac', minRole: WorkspaceRole.admin),
    SettingsItem(id: 'members', icon: 'users', title: 'Thành viên', keywords: 'thanh vien member moi invite vai tro role', route: '/settings/members'),
    SettingsItem(id: 'export', icon: 'download', title: 'Xuất dữ liệu', desc: 'Chỉ Chủ sở hữu', keywords: 'xuat du lieu export backup tai ve download zip', route: '/settings/export', onlyOwner: true),
    SettingsItem(id: 'ws-leave', icon: 'logout', title: 'Rời không gian', keywords: 'roi khong gian leave workspace', route: '/settings/workspace/leave', maxRole: WorkspaceRole.admin, danger: true),
    SettingsItem(id: 'ws-delete', icon: 'trash', title: 'Xóa không gian', keywords: 'xoa khong gian delete workspace', route: '/settings/workspace/delete', onlyOwner: true, danger: true),
  ]),
  SettingsGroup(id: 'notif', icon: 'bell', colorIndex: 2, needsAuth: true, title: 'Thông báo', desc: 'Theo từng loại, lời nhắc', items: [
    SettingsItem(id: 'notif', icon: 'bell', title: 'Thông báo', desc: 'Theo từng loại, lời nhắc', keywords: 'thong bao notification push nhac nho reminder mention', route: '/settings/notif'),
  ]),
  SettingsGroup(id: 'look', icon: 'sparkle', colorIndex: 3, title: 'Giao diện và ngôn ngữ', desc: 'Ngôn ngữ, sáng/tối, cỡ chữ, định dạng ngày giờ', items: [
    SettingsItem(id: 'lang', icon: 'globe', title: 'Ngôn ngữ', keywords: 'ngon ngu language tieng viet english dich translate locale', route: '/settings/language'),
    SettingsItem(id: 'theme', icon: 'sparkle', title: 'Giao diện', keywords: 'giao dien appearance theme sang toi dark light he thong night mode dem', route: '/settings/appearance'),
    SettingsItem(id: 'text', icon: 'info', title: 'Cỡ chữ và trợ năng', keywords: 'co chu chu lon text size accessibility tro nang voiceover talkback tuong phan contrast giam chuyen dong reduce motion', route: '/settings/text'),
    SettingsItem(id: 'notes', icon: 'file', title: 'Ghi chú', desc: 'Cỡ chữ soạn thảo, checklist, chính tả', keywords: 'ghi chu notes soan thao editor co chu giãn dong checklist chinh ta spell thu muc mac dinh', route: '/settings/notes'),
    SettingsItem(id: 'gestures', icon: 'sparkle', title: 'Cử chỉ và phản hồi', desc: 'Vuốt, nhấn giữ, rung, âm thanh', keywords: 'cu chi gesture vuot swipe nhan giu long press rung haptic am thanh sound nut fab', route: '/settings/gestures'),
    SettingsItem(id: 'shortcuts', icon: 'settings', title: 'Phím tắt iPad', desc: 'Dành cho bàn phím rời', keywords: 'phim tat shortcut ban phim keyboard ipad command', route: '/settings/shortcuts'),
    SettingsItem(id: 'studio', icon: 'sparkle', title: 'Studio giao diện', desc: 'Màu nhấn, mật độ, bo góc, vùng chạm', keywords: 'studio giao dien personalize ca nhan hoa mau nhan accent mat do density bo goc radius vung cham touch tay thuan', route: '/settings/studio'),
    SettingsItem(id: 'reach', icon: 'user', title: 'Vùng với tới của ngón cái', desc: 'Đo bàn tay để đặt nút trong tầm với', keywords: 'vung voi toi ngon cai reach mot tay one hand tay trai tay phai thuan hieu chinh', route: '/settings/reach'),
    SettingsItem(id: 'quick', icon: 'settings', title: 'Cài đặt nhanh', desc: 'Bật/tắt nhanh các mục hay dùng', keywords: 'cai dat nhanh quick toi dark chu lon tiet kiem du lieu rung', route: '/settings/quick'),
    SettingsItem(id: 'setup', icon: 'check', title: 'Tùy chỉnh lần đầu', desc: 'Ngôn ngữ, giao diện, cỡ chữ', keywords: 'tuy chinh lan dau setup onboarding thiet lap ban dau', route: '/settings/setup'),
    SettingsItem(id: 'region', icon: 'clock', title: 'Ngôn ngữ và khu vực', keywords: 'khu vuc region dinh dang ngay date format 24 gio 12 gio ngay dau tuan thu hai chu nhat mui gio time zone', route: '/settings/region'),
    SettingsItem(id: 'layout', icon: 'grid', title: 'Bố cục và xoay màn hình', desc: 'Cỡ cửa sổ, thanh điều hướng 3 hay 4 mục', keywords: 'bo cuc layout xoay man hinh rotate landscape ngang thanh dieu huong navigation tablet may bang compact medium expanded', route: '/settings/layout'),
    SettingsItem(id: 'scopes', icon: 'settings', title: 'Phạm vi cài đặt', desc: 'Tài khoản, Máy này hay Không gian', keywords: 'pham vi cai dat scope may nay tai khoan khong gian dat lai reset mac dinh', route: '/settings/scopes'),
  ]),
  SettingsGroup(id: 'calendar', icon: 'calendar', colorIndex: 0, needsAuth: true, title: 'Lịch', desc: 'Kiểu xem, thời lượng, lời nhắc, lịch Google', items: [
    SettingsItem(id: 'cal', icon: 'calendar', title: 'Cài đặt lịch', desc: 'Kiểu xem, thời lượng, lời nhắc, giờ làm việc', keywords: 'lich calendar kieu xem view thoi luong reminder gio lam viec', route: '/settings/calendar'),
    SettingsItem(id: 'gcal', icon: 'calendar', title: 'Lịch Google', desc: 'Chỉ mình bạn thấy', keywords: 'google calendar lich ket noi connect', route: '/settings/gcal'),
  ]),
  SettingsGroup(id: 'data', icon: 'cloud', colorIndex: 1, needsAuth: true, title: 'Dữ liệu và ngoại tuyến', desc: 'Dung lượng, tải trước, chỉ Wi-Fi, trạng thái đồng bộ', items: [
    SettingsItem(id: 'storage', icon: 'folder', title: 'Dung lượng trên máy', desc: 'Dữ liệu đã lưu trên máy', keywords: 'dung luong storage bo nho cache xoa bo nho dem tep file anh', route: '/settings/storage'),
    SettingsItem(id: 'offline', icon: 'cloud', title: 'Tải sẵn để dùng ngoại tuyến', desc: 'Chọn không gian và số tháng lịch', keywords: 'ngoai tuyen offline tai truoc download preload', route: '/settings/offline'),
    SettingsItem(id: 'sync', icon: 'cloud_sync', title: 'Đồng bộ và tiết kiệm dữ liệu', desc: 'Chỉ Wi-Fi, tiết kiệm dữ liệu di động', keywords: 'dong bo sync wifi tiet kiem du lieu low data', route: '/settings/sync'),
    SettingsItem(id: 'offline-actions', icon: 'cloud_off', title: 'Cần mạng hay không?', desc: 'Thao tác nào làm được khi ngoại tuyến', keywords: 'can mang ngoai tuyen offline thao tac network khong co mang', route: '/settings/offline-actions'),
    SettingsItem(id: 'log', icon: 'refresh', title: 'Nhật ký cài đặt', desc: 'Đã đổi gì, lúc nào, hoàn tác', keywords: 'nhat ky cai dat log lich su thay doi hoan tac dat lai mac dinh reset', route: '/settings/log'),
    SettingsItem(id: 'sync-status', icon: 'refresh', title: 'Trạng thái đồng bộ', desc: 'Hàng đợi, xung đột', keywords: 'dong bo sync trang thai status trung tam hang doi queue pending', route: '/notes/sync'),
  ]),
  SettingsGroup(id: 'plan', icon: 'star', colorIndex: 5, needsAuth: true, title: 'Gói', desc: 'Gói hiện tại, giới hạn, nâng cấp, khôi phục', items: [
    SettingsItem(id: 'plan', icon: 'star', title: 'Gói', desc: 'Miễn phí · chờ G1', keywords: 'goi plan nang cap upgrade tra phi subscription premium gioi han limit', route: '/settings/plan'),
  ]),
  SettingsGroup(id: 'privacy', icon: 'shield', colorIndex: 7, title: 'Quyền riêng tư', desc: 'Đồng ý đo lường, chính sách, xem lại giới thiệu, dữ liệu của tôi', items: [
    SettingsItem(id: 'privacy', icon: 'shield', title: 'Quyền riêng tư và dữ liệu của tôi', desc: 'Xem, tải về hoặc xóa dữ liệu của bạn', keywords: 'quyen rieng tu privacy du lieu cua toi tai ve xoa data bao loi crash tinh nang tat kill switch', route: '/settings/privacy'),
    SettingsItem(id: 'usage', icon: 'shield', title: 'Chia sẻ dữ liệu sử dụng', keywords: 'du lieu su dung usage data analytics rieng tu do luong', route: '/settings/usage'),
    SettingsItem(id: 'legal', icon: 'file', title: 'Chính sách và điều khoản', keywords: 'chinh sach rieng tu dieu khoan privacy policy terms legal', route: '/legal?tab=privacy'),
  ]),
  SettingsGroup(id: 'help', icon: 'info', colorIndex: 2, title: 'Hỗ trợ', desc: 'Liên hệ, phiên bản app, điều khoản, có gì mới, báo cáo lạm dụng', items: [
    SettingsItem(id: 'help', icon: 'info', title: 'Trợ giúp', desc: 'Câu hỏi thường gặp, liên hệ hỗ trợ', keywords: 'tro giup help faq cau hoi lien he ho tro support contact', route: '/settings/help'),
    SettingsItem(id: 'ime-lab', icon: 'file', title: 'Thử gõ tiếng Việt và tiếng Nhật', desc: 'Kiểm tra bộ gõ khi soạn ghi chú', keywords: 'thu go tieng viet nhat telex vni ime ban phim bo go soan', route: '/settings/ime'),
    SettingsItem(id: 'merge-lab', icon: 'refresh', title: 'Thử sửa ngoại tuyến rồi gộp', desc: 'Hai người sửa khi mất mạng, gộp khi có mạng', keywords: 'sua ngoai tuyen gop merge xung dot offline conflict', route: '/settings/merge-lab'),
    SettingsItem(id: 'day-done', icon: 'check', title: 'Thử hoàn thành công việc', desc: 'Tick ở lịch và ghi chú, nơi kia theo ngay', keywords: 'hoan thanh cong viec tick lich ghi chu dong bo viec den han done', route: '/calendar/day-done'),
    SettingsItem(id: 'about', icon: 'info', title: 'Về ứng dụng và phiên bản', keywords: 'phien ban version lien he contact email giay phep license ve ung dung about', route: '/settings/about'),
    SettingsItem(id: 'whatsnew', icon: 'star', title: 'Có gì mới', desc: 'Ghi chú phát hành', keywords: 'co gi moi whats new release notes ban phat hanh cap nhat update', route: '/settings/whatsnew'),
    SettingsItem(id: 'report', icon: 'flag', title: 'Báo cáo nội dung lạm dụng', keywords: 'bao cao lam dung report abuse spam quay roi harassment', route: '/settings/report', needsAuth: true),
  ]),
];
