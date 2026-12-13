import '../../l10n/app_localizations.dart';
import '../../l10n/l10n.dart';
// Hộp thông báo (SCR-NOTIF-LIST, Gói WP-11 lát 2). Logic thuần.
import '../../core/utils/zoned_time.dart';
import 'notification_prefs.dart';

class InboxItem {
  const InboxItem({required this.id, required this.kind, required this.title, required this.body, required this.atUtc, this.read = false, this.hidden = false, this.noteId, this.lockedNote = false, this.actorName});
  final String id, title, body;

  /// Người gây ra thông báo (nếu có), để hiện avatar; null với thông báo hệ thống. Không bao giờ hiện khi [hidden].
  final String? actorName;

  /// Ghi chú mà thông báo này nói tới (nếu có).
  final String? noteId;

  /// [hidden] vì ghi chú đang khóa (khác với mất quyền xem).
  final bool lockedNote;
  final NotifyKind kind;
  final DateTime atUtc;
  final bool read;

  /// Người dùng không còn quyền xem nội dung (bị gỡ khỏi không gian, ghi chú bị khóa…): không bao giờ lộ [title]/[body].
  final bool hidden;

  InboxItem copyWith({bool? read, bool? hidden, bool? lockedNote}) => InboxItem(id: id, kind: kind, title: title, body: body, atUtc: atUtc, read: read ?? this.read, hidden: hidden ?? this.hidden, noteId: noteId, lockedNote: lockedNote ?? this.lockedNote, actorName: actorName);
}

enum InboxDay { today, yesterday, earlier }

/// Mới nhất trước; hòa thì theo id để thứ tự ổn định.
List<InboxItem> sortInbox(List<InboxItem> items) => [...items]..sort((a, b) {
    final c = b.atUtc.compareTo(a.atUtc);
    return c != 0 ? c : a.id.compareTo(b.id);
  });

int unreadCount(List<InboxItem> items) => items.where((e) => !e.read).length;

List<InboxItem> markRead(List<InboxItem> items, String id) => [for (final e in items) e.id == id ? e.copyWith(read: true) : e];

List<InboxItem> markAllRead(List<InboxItem> items) => [for (final e in items) e.copyWith(read: true)];

/// Nhóm theo ngày của người xem ([viewerTz]), so với [nowUtc]. Thời điểm ở tương lai (lệch đồng hồ) coi là hôm nay.
InboxDay dayOf(InboxItem item, {required DateTime nowUtc, required String viewerTz}) {
  DateTime d(DateTime utc) {
    final w = wallTime(utc, viewerTz);
    return DateTime.utc(w.year, w.month, w.day);
  }

  final diff = d(nowUtc).difference(d(item.atUtc)).inDays;
  if (diff <= 0) return InboxDay.today;
  return diff == 1 ? InboxDay.yesterday : InboxDay.earlier;
}

Map<InboxDay, List<InboxItem>> groupInbox(List<InboxItem> items, {required DateTime nowUtc, required String viewerTz}) {
  final out = <InboxDay, List<InboxItem>>{};
  for (final e in sortInbox(items)) {
    (out[dayOf(e, nowUtc: nowUtc, viewerTz: viewerTz)] ??= []).add(e);
  }
  return out;
}

/// Chỉ giữ những loại người dùng đang bật (loại đã tắt không hiện trong hộp).
List<InboxItem> visibleFor(List<InboxItem> items, NotificationPrefs prefs) => [for (final e in items) if (prefs.isOn(e.kind)) e];

/// Nội dung được phép hiển thị: mục bị ẩn chỉ trả câu bảo vệ, không trả nội dung gốc.
/// Câu bảo vệ theo ngôn ngữ [l10n] (không truyền thì tiếng Việt, như mọi nơi không có delegate).
({String title, String body}) displayText(InboxItem item, [AppLocalizations? l10n]) {
  if (!item.hidden) return (title: item.title, body: item.body);
  final l = l10n ?? viLocalizations();
  if (item.lockedNote) return (title: l.inboxLockedNoteTitle, body: l.inboxLockedNoteBody);
  return (title: l.inboxNoAccessTitle, body: l.inboxNoAccessBody);
}
