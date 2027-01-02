import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../fake/fake_notification_inbox_repository.dart';
import '../notifications/inbox.dart' as ib;
import '../notifications/inbox.dart' show InboxItem;
import '../repositories/notification_inbox_repository.dart';
import 'note_lock_providers.dart';
import 'notification_prefs_providers.dart';
import 'reminder_providers.dart' show releaseModeProvider;

/// Release chưa có cổng thật (TODO(chờ chủ dự án): nối máy chủ) nên null → giao diện báo "chưa khả dụng".
final inboxRepositoryProvider = Provider<NotificationInboxRepository?>((ref) => ref.watch(releaseModeProvider) ? null : FakeNotificationInboxRepository());

/// Hộp thông báo: chỉ giữ loại người dùng đang bật; đánh dấu đã đọc cập nhật lạc quan, lỗi thì hoàn lại.
class InboxNotifier extends AsyncNotifier<List<InboxItem>> {
  @override
  Future<List<InboxItem>> build() async {
    final repo = ref.watch(inboxRepositoryProvider);
    if (repo == null) throw const InboxException(InboxError.unavailable);
    final prefs = ref.watch(notificationPrefsProvider);
    final locks = ref.watch(noteLockSettingsProvider);
    try {
      // Thông báo gắn ghi chú đang khóa + "Ẩn xem trước" không bao giờ hiện nội dung (không phụ thuộc phiên mở khóa), cùng quy tắc với danh sách và tìm kiếm.
      final items = [for (final e in await repo.load()) e.noteId != null && locks[e.noteId]?.hidesContent == true ? e.copyWith(hidden: true, lockedNote: true) : e];
      return ib.sortInbox(ib.visibleFor(items, prefs));
    } on InboxException {
      rethrow;
    } catch (_) {
      throw const InboxException(InboxError.loadFailed);
    }
  }

  /// false: máy chủ không nhận, đã trở lại chưa đọc (màn phải nói cho người dùng, Q356).
  Future<bool> markRead(String id) async {
    final base = await future;
    final target = base.where((e) => e.id == id).firstOrNull;
    if (target == null || target.read) return true;
    state = AsyncData(ib.markRead(base, id));
    try {
      await ref.read(inboxRepositoryProvider)!.markRead(id);
      return true;
    } catch (_) {
      state = AsyncData(base);
      return false;
    }
  }

  Future<bool> markAllRead() async {
    final base = await future;
    if (ib.unreadCount(base) == 0) return true;
    state = AsyncData(ib.markAllRead(base));
    try {
      await ref.read(inboxRepositoryProvider)!.markAllRead();
      return true;
    } catch (_) {
      state = AsyncData(base);
      return false;
    }
  }
}

final inboxProvider = AsyncNotifierProvider<InboxNotifier, List<InboxItem>>(InboxNotifier.new, retry: (_, _) => null);

/// Số chưa đọc (0 khi chưa tải hay lỗi).
final inboxUnreadProvider = Provider<int>((ref) => ib.unreadCount(ref.watch(inboxProvider).asData?.value ?? const []));
