// Hộp thông báo (SCR-NOTIF-LIST, Gói WP-11 lát 2). Logic thuần, chưa cài đặt.
import 'notification_prefs.dart';

class InboxItem {
  const InboxItem({required this.id, required this.kind, required this.title, required this.body, required this.atUtc, this.read = false, this.hidden = false});
  final String id, title, body;
  final NotifyKind kind;
  final DateTime atUtc;
  final bool read;

  /// Người dùng không còn quyền xem nội dung (bị gỡ khỏi không gian, ghi chú bị khóa…): không bao giờ lộ [title]/[body].
  final bool hidden;

  InboxItem copyWith({bool? read}) => InboxItem(id: id, kind: kind, title: title, body: body, atUtc: atUtc, read: read ?? this.read, hidden: hidden);
}

enum InboxDay { today, yesterday, earlier }

/// Mới nhất trước; hòa thì theo id để thứ tự ổn định.
List<InboxItem> sortInbox(List<InboxItem> items) => throw UnimplementedError();
int unreadCount(List<InboxItem> items) => throw UnimplementedError();
List<InboxItem> markRead(List<InboxItem> items, String id) => throw UnimplementedError();
List<InboxItem> markAllRead(List<InboxItem> items) => throw UnimplementedError();

/// Nhóm theo ngày của người xem ([viewerTz]), so với [nowUtc].
InboxDay dayOf(InboxItem item, {required DateTime nowUtc, required String viewerTz}) => throw UnimplementedError();
Map<InboxDay, List<InboxItem>> groupInbox(List<InboxItem> items, {required DateTime nowUtc, required String viewerTz}) => throw UnimplementedError();

/// Chỉ giữ những loại người dùng đang bật (loại đã tắt không hiện trong hộp).
List<InboxItem> visibleFor(List<InboxItem> items, NotificationPrefs prefs) => throw UnimplementedError();

/// Nội dung được phép hiển thị: mục bị ẩn chỉ trả câu bảo vệ, không trả nội dung gốc.
({String title, String body}) displayText(InboxItem item) => throw UnimplementedError();
