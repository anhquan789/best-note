import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../fake/fake_notification_inbox_repository.dart';
import '../notifications/inbox.dart' as ib;
import '../notifications/inbox.dart' show InboxItem;
import '../repositories/notification_inbox_repository.dart';
import 'notification_prefs_providers.dart';
import 'reminder_providers.dart' show releaseModeProvider;

/// Release chưa có cổng thật (TODO M1: FCM + Firestore) nên null → giao diện báo "chưa khả dụng".
final inboxRepositoryProvider = Provider<NotificationInboxRepository?>((ref) => ref.watch(releaseModeProvider) ? null : FakeNotificationInboxRepository());

/// Hộp thông báo: chỉ giữ loại người dùng đang bật; đánh dấu đã đọc cập nhật lạc quan, lỗi thì hoàn lại.
class InboxNotifier extends AsyncNotifier<List<InboxItem>> {
  @override
  Future<List<InboxItem>> build() async {
    final repo = ref.watch(inboxRepositoryProvider);
    if (repo == null) throw const InboxException(InboxError.unavailable);
    final prefs = ref.watch(notificationPrefsProvider);
    try {
      return ib.sortInbox(ib.visibleFor(await repo.load(), prefs));
    } on InboxException {
      rethrow;
    } catch (_) {
      throw const InboxException(InboxError.loadFailed);
    }
  }

  Future<void> markRead(String id) async {
    final base = await future;
    final target = base.where((e) => e.id == id).firstOrNull;
    if (target == null || target.read) return;
    state = AsyncData(ib.markRead(base, id));
    try {
      await ref.read(inboxRepositoryProvider)!.markRead(id);
    } catch (_) {
      state = AsyncData(base);
    }
  }

  Future<void> markAllRead() async {
    final base = await future;
    if (ib.unreadCount(base) == 0) return;
    state = AsyncData(ib.markAllRead(base));
    try {
      await ref.read(inboxRepositoryProvider)!.markAllRead();
    } catch (_) {
      state = AsyncData(base);
    }
  }
}

final inboxProvider = AsyncNotifierProvider<InboxNotifier, List<InboxItem>>(InboxNotifier.new, retry: (_, _) => null);

/// Số chưa đọc (0 khi chưa tải hay lỗi).
final inboxUnreadProvider = Provider<int>((ref) => ib.unreadCount(ref.watch(inboxProvider).asData?.value ?? const []));
