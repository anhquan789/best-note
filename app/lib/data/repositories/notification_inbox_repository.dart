import '../notifications/inbox.dart';

/// Hộp thông báo của người dùng. M1: bản thật đọc `users/{uid}/inbox` và nhận đẩy qua FCM.
abstract class NotificationInboxRepository {
  Future<List<InboxItem>> load();
  Future<void> markRead(String id);
  Future<void> markAllRead();
}

enum InboxError { unavailable, loadFailed }

class InboxException implements Exception {
  const InboxException(this.error);
  final InboxError error;
  @override
  String toString() => 'InboxException($error)';
}
