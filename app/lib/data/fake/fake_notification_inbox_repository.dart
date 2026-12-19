import 'dart:async';

import '../notifications/inbox.dart' as ib;
import '../notifications/inbox.dart' show InboxItem;
import '../notifications/notification_prefs.dart';
import '../repositories/notification_inbox_repository.dart';

enum FakeInboxScenario { normal, empty, error, loading }

/// Dữ liệu mẫu theo prototype notif-list: lời mời họp, đổi giờ, @nhắc đến, việc được giao, trả lời, và một mục đã mất quyền xem. Chỉ debug và test.
class FakeNotificationInboxRepository implements NotificationInboxRepository {
  FakeNotificationInboxRepository([this.scenario = FakeInboxScenario.normal, DateTime? now]) : _now = (now ?? DateTime.now()).toUtc();
  final FakeInboxScenario scenario;
  final DateTime _now;
  List<InboxItem>? _items;

  @override
  Future<List<InboxItem>> load() async {
    if (scenario == FakeInboxScenario.loading) return Completer<List<InboxItem>>().future;
    await Future<void>.delayed(const Duration(milliseconds: 200));
    if (scenario == FakeInboxScenario.error) throw const InboxException(InboxError.loadFailed);
    if (scenario == FakeInboxScenario.empty) return const [];
    DateTime ago(Duration d) => _now.subtract(d);
    return List.of(_items ??= [
      InboxItem(id: 'n1', kind: NotifyKind.invited, title: 'Linh Trần mời bạn vào “Họp kế hoạch quý 4”', body: 'Thứ Sáu 09:00 · Phòng Hoa Mai', atUtc: ago(const Duration(minutes: 12)), actorName: 'Linh Trần'),
      InboxItem(id: 'n2', kind: NotifyKind.changed, title: '“Review thiết kế màn hình” đổi giờ', body: 'Từ 15:00 sang 16:00 hôm nay', atUtc: ago(const Duration(hours: 2)), actorName: 'Linh Trần'),
      InboxItem(id: 'n3', kind: NotifyKind.mention, title: 'Minh Nguyễn nhắc đến bạn', body: '“@Quân xem giúp mục ngân sách nhé”', atUtc: ago(const Duration(hours: 5)), read: true, actorName: 'Minh Nguyễn'),
      InboxItem(id: 'n4', kind: NotifyKind.task, title: 'Bạn được giao “Gửi báo giá cho Kuma”', body: 'Hạn thứ Năm', atUtc: ago(const Duration(days: 1, hours: 1)), actorName: 'Linh Trần'),
      InboxItem(id: 'n5', kind: NotifyKind.reply, title: 'Hà Lê trả lời bình luận của bạn', body: '“Đã cập nhật con số mới”', atUtc: ago(const Duration(days: 3)), read: true, actorName: 'Hà Lê'),
      InboxItem(id: 'n6', kind: NotifyKind.mention, title: 'Nội dung đã bị gỡ khỏi bạn', body: 'Bí mật của không gian khác', atUtc: ago(const Duration(days: 4)), hidden: true),
    ]);
  }

  @override
  Future<void> markRead(String id) async {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    final items = _items ?? await load();
    _items = [for (final e in items) e.id == id ? e.copyWith(read: true) : e];
  }

  @override
  Future<void> markAllRead() async {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    final items = _items ?? await load();
    _items = ib.markAllRead(items);
  }
}
