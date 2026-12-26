import '../../core/models/workspace_role.dart';

/// Danh mục cài đặt của SCR-SET-HOME (nguồn: prototype 09-settings-plans/set-home, 9 nhóm chính thức; nhóm "Thêm — sau 1.0" chưa đưa vào).
/// Mục nào trong danh mục cũng phải có `route` (test `no_soon_test` kiểm); màn chưa làm thì không đưa vào danh mục. Tiêu đề và mô tả nằm trong ARB (`SettingsL10n`).
class SettingsItem {
  const SettingsItem({this.hasDesc = false, required this.id, required this.icon, this.keywords = '', this.route = '', this.minRole, this.maxRole, this.onlyOwner = false, this.danger = false, this.needsAuth = false});
  final String id, icon, keywords, route;

  /// Mục có dòng mô tả (chữ nằm trong ARB, tra bằng `SettingsL10n.settingsItemDesc`).
  final bool hasDesc;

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
  const SettingsGroup({required this.id, required this.icon, required this.colorIndex, required this.items, this.needsAuth = false});
  final String id, icon;

  /// Màu nhóm lấy từ `eventColors[colorIndex]` (token), không hardcode.
  final int colorIndex;
  final List<SettingsItem> items;
  final bool needsAuth;
}

const settingsGroups = <SettingsGroup>[
  SettingsGroup(id: 'account', icon: 'user', colorIndex: 1, needsAuth: true, items: [
    SettingsItem(hasDesc: true, id: 'profile', icon: 'user', keywords: 'ho so profile ten anh dai dien avatar account tai khoan', route: '/settings/profile'),
    SettingsItem(hasDesc: true, id: 'account', icon: 'lock', keywords: 'tai khoan dang nhap google apple lien ket bao mat', route: '/settings/account'),
    SettingsItem(hasDesc: true, id: 'applock', icon: 'lock', keywords: 'khoa ung dung app lock sinh trac hoc face id van tay mat ma bao mat', route: '/settings/applock'),
    SettingsItem(hasDesc: true, id: 'devices', icon: 'user', keywords: 'thiet bi may dang nhap dang xuat tu xa ipad iphone', route: '/settings/devices'),
    SettingsItem(hasDesc: true, id: 'security', icon: 'shield', keywords: 'bao mat security khoa ung dung dang nhap may moi mat khau xac minh', route: '/settings/security'),
  ]),
  SettingsGroup(id: 'ws', icon: 'users', colorIndex: 4, needsAuth: true, items: [
    SettingsItem(hasDesc: true, id: 'ws-settings', icon: 'settings', keywords: 'quan tri khong gian workspace cai dat ten mau admin', route: '/settings/workspace', minRole: WorkspaceRole.admin),
    SettingsItem(id: 'members', icon: 'users', keywords: 'thanh vien member moi invite vai tro role', route: '/settings/members'),
    SettingsItem(hasDesc: true, id: 'export', icon: 'download', keywords: 'xuat du lieu export backup tai ve download zip', route: '/settings/export', onlyOwner: true),
    SettingsItem(id: 'ws-leave', icon: 'logout', keywords: 'roi khong gian leave workspace', route: '/settings/workspace/leave', maxRole: WorkspaceRole.admin, danger: true),
    SettingsItem(id: 'ws-delete', icon: 'trash', keywords: 'xoa khong gian delete workspace', route: '/settings/workspace/delete', onlyOwner: true, danger: true),
  ]),
  SettingsGroup(id: 'notif', icon: 'bell', colorIndex: 2, needsAuth: true, items: [
    SettingsItem(hasDesc: true, id: 'notif', icon: 'bell', keywords: 'thong bao notification push nhac nho reminder mention', route: '/settings/notif'),
  ]),
  SettingsGroup(id: 'look', icon: 'sparkle', colorIndex: 3, items: [
    SettingsItem(id: 'lang', icon: 'globe', keywords: 'ngon ngu language tieng viet english dich translate locale', route: '/settings/language'),
    SettingsItem(id: 'theme', icon: 'sparkle', keywords: 'giao dien appearance theme sang toi dark light he thong night mode dem', route: '/settings/appearance'),
    SettingsItem(id: 'text', icon: 'info', keywords: 'co chu chu lon text size accessibility tro nang voiceover talkback tuong phan contrast giam chuyen dong reduce motion', route: '/settings/text'),
    SettingsItem(hasDesc: true, id: 'notes', icon: 'file', keywords: 'ghi chu notes soan thao editor co chu gian dong checklist chinh ta spell thu muc mac dinh', route: '/settings/notes'),
    SettingsItem(hasDesc: true, id: 'gestures', icon: 'sparkle', keywords: 'cu chi gesture vuot swipe nhan giu long press rung haptic am thanh sound nut fab', route: '/settings/gestures'),
    SettingsItem(hasDesc: true, id: 'shortcuts', icon: 'settings', keywords: 'phim tat shortcut ban phim keyboard ipad command', route: '/settings/shortcuts'),
    SettingsItem(hasDesc: true, id: 'studio', icon: 'sparkle', keywords: 'studio giao dien personalize ca nhan hoa mau nhan accent mat do density bo goc radius vung cham touch tay thuan', route: '/settings/studio'),
    SettingsItem(hasDesc: true, id: 'reach', icon: 'user', keywords: 'vung voi toi ngon cai reach mot tay one hand tay trai tay phai thuan hieu chinh', route: '/settings/reach'),
    SettingsItem(hasDesc: true, id: 'quick', icon: 'settings', keywords: 'cai dat nhanh quick toi dark chu lon tiet kiem du lieu rung', route: '/settings/quick'),
    SettingsItem(hasDesc: true, id: 'setup', icon: 'check', keywords: 'tuy chinh lan dau setup onboarding thiet lap ban dau', route: '/settings/setup'),
    SettingsItem(id: 'region', icon: 'clock', keywords: 'khu vuc region dinh dang ngay date format 24 gio 12 gio ngay dau tuan thu hai chu nhat mui gio time zone', route: '/settings/region'),
    SettingsItem(hasDesc: true, id: 'layout', icon: 'grid', keywords: 'bo cuc layout xoay man hinh rotate landscape ngang thanh dieu huong navigation tablet may bang compact medium expanded', route: '/settings/layout'),
    SettingsItem(hasDesc: true, id: 'scopes', icon: 'settings', keywords: 'pham vi cai dat scope may nay tai khoan khong gian dat lai reset mac dinh', route: '/settings/scopes'),
  ]),
  SettingsGroup(id: 'calendar', icon: 'calendar', colorIndex: 0, needsAuth: true, items: [
    SettingsItem(hasDesc: true, id: 'cal', icon: 'calendar', keywords: 'lich calendar kieu xem view thoi luong reminder gio lam viec', route: '/settings/calendar'),
    SettingsItem(hasDesc: true, id: 'gcal', icon: 'calendar', keywords: 'google calendar lich ket noi connect', route: '/settings/gcal'),
  ]),
  SettingsGroup(id: 'data', icon: 'cloud', colorIndex: 1, needsAuth: true, items: [
    SettingsItem(hasDesc: true, id: 'import', icon: 'file', keywords: 'nhap ghi chu import tep file markdown json khoi phuc', route: '/settings/import', minRole: WorkspaceRole.editor),
    SettingsItem(hasDesc: true, id: 'storage', icon: 'folder', keywords: 'dung luong storage bo nho cache xoa bo nho dem tep file anh', route: '/settings/storage'),
    SettingsItem(hasDesc: true, id: 'offline', icon: 'cloud', keywords: 'ngoai tuyen offline tai truoc download preload', route: '/settings/offline'),
    SettingsItem(hasDesc: true, id: 'sync', icon: 'cloud_sync', keywords: 'dong bo sync wifi tiet kiem du lieu low data', route: '/settings/sync'),
    SettingsItem(hasDesc: true, id: 'local-data', icon: 'folder', keywords: 'du lieu tren may nay local chua dang nhap dua vao tai khoan chuyen hoan tac 7 ngay migrate undo', route: '/settings/local-data'),
    SettingsItem(hasDesc: true, id: 'offline-actions', icon: 'cloud_off', keywords: 'can mang ngoai tuyen offline thao tac network khong co mang', route: '/settings/offline-actions'),
    SettingsItem(hasDesc: true, id: 'log', icon: 'refresh', keywords: 'nhat ky cai dat log lich su thay doi hoan tac dat lai mac dinh reset', route: '/settings/log'),
    SettingsItem(hasDesc: true, id: 'sync-status', icon: 'refresh', keywords: 'dong bo sync trang thai status trung tam hang doi queue pending', route: '/notes/sync'),
  ]),
  SettingsGroup(id: 'plan', icon: 'star', colorIndex: 5, needsAuth: true, items: [
    SettingsItem(hasDesc: true, id: 'plan', icon: 'star', keywords: 'goi plan nang cap upgrade tra phi subscription premium gioi han limit', route: '/settings/plan'),
  ]),
  SettingsGroup(id: 'privacy', icon: 'shield', colorIndex: 7, items: [
    SettingsItem(hasDesc: true, id: 'privacy', icon: 'shield', keywords: 'quyen rieng tu privacy du lieu cua toi tai ve xoa data bao loi crash tinh nang tat kill switch', route: '/settings/privacy'),
    SettingsItem(id: 'usage', icon: 'shield', keywords: 'du lieu su dung usage data analytics rieng tu do luong', route: '/settings/usage'),
    SettingsItem(id: 'legal', icon: 'file', keywords: 'chinh sach rieng tu dieu khoan privacy policy terms legal', route: '/legal?tab=privacy'),
  ]),
  SettingsGroup(id: 'help', icon: 'info', colorIndex: 2, items: [
    SettingsItem(hasDesc: true, id: 'help', icon: 'info', keywords: 'tro giup help faq cau hoi lien he ho tro support contact', route: '/settings/help'),
    SettingsItem(hasDesc: true, id: 'ime-lab', icon: 'file', keywords: 'thu go tieng viet nhat telex vni ime ban phim bo go soan', route: '/settings/ime'),
    SettingsItem(hasDesc: true, id: 'merge-lab', icon: 'refresh', keywords: 'sua ngoai tuyen gop merge xung dot offline conflict', route: '/settings/merge-lab'),
    SettingsItem(hasDesc: true, id: 'day-done', icon: 'check', keywords: 'hoan thanh cong viec tick lich ghi chu dong bo viec den han done', route: '/calendar/day-done'),
    SettingsItem(id: 'about', icon: 'info', keywords: 'phien ban version lien he contact email giay phep license ve ung dung about', route: '/settings/about'),
    SettingsItem(hasDesc: true, id: 'whatsnew', icon: 'star', keywords: 'co gi moi whats new release notes ban phat hanh cap nhat update', route: '/settings/whatsnew'),
    SettingsItem(id: 'report', icon: 'flag', keywords: 'bao cao lam dung report abuse spam quay roi harassment', route: '/settings/report', needsAuth: true),
  ]),
];
