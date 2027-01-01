import 'dart:async';

import '../reminders/notifications_gateway.dart';

/// Thông báo đã lên lịch ở cổng giả; [body] luôn null (thông báo chỉ có tiêu đề).
class ScheduledNotification {
  const ScheduledNotification({required this.id, required this.title, required this.fireAtUtc, required this.payload, this.body, this.silent = false});
  final int id;
  final String title, payload;
  final String? body;
  final bool silent;
  final DateTime fireAtUtc;
}

/// Cổng thông báo giả (test): lưu thông báo trong bộ nhớ, giả lập quyền và sự kiện chạm.
class FakeNotificationsGateway implements NotificationsGateway {
  FakeNotificationsGateway({this.enabled = true});

  bool enabled;
  bool grantOnRequest = true;
  String? launch;
  int openSettingsCalls = 0;
  final cancelledIds = <int>[];
  final _items = <int, ScheduledNotification>{};
  final _foreign = <int, String?>{};
  final _taps = StreamController<String>.broadcast(sync: true);

  List<ScheduledNotification> get scheduled => _items.values.toList();

  /// Thông báo không do ta lên lịch (payload rỗng/lạ).
  void addForeign({required int id, String? payload}) => _foreign[id] = payload;

  /// Giả lập người dùng chạm thông báo.
  void tap(String payload) => _taps.add(payload);

  @override
  Future<void> initialize() async {}

  @override
  Future<List<PendingNotification>> pending() async => [
        for (final s in _items.values) PendingNotification(id: s.id, payload: s.payload),
        for (final e in _foreign.entries) PendingNotification(id: e.key, payload: e.value),
      ];

  @override
  Future<void> schedule({required int id, required String title, required DateTime fireAtUtc, required String payload, bool silent = false}) async {
    _items[id] = ScheduledNotification(id: id, title: title, fireAtUtc: fireAtUtc, payload: payload, silent: silent);
  }

  @override
  Future<void> cancel(int id) async {
    cancelledIds.add(id);
    _items.remove(id);
  }

  @override
  Future<bool> isEnabled() async => enabled;

  @override
  Future<bool> requestPermission() async {
    enabled = grantOnRequest;
    return grantOnRequest;
  }

  @override
  Future<void> openSettings() async => openSettingsCalls++;

  @override
  Stream<String> get taps => _taps.stream;

  @override
  Future<String?> launchPayload() async => launch;
}
