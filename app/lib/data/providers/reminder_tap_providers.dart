import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/router/app_router.dart';
import '../reminders/local_notifications.dart';
import 'reminder_providers.dart';

/// Chạm thông báo nhắc → mở đúng màn. Nghe chạm khi app đang chạy và xử lý đúng một lần thông báo đã mở app từ trạng thái tắt.
/// Chỉ hoạt động ở release (bản giả của debug không có thông báo thật). Payload lạ/hỏng/trỏ ra ngoài bị bỏ ([routeForPayload]).
final reminderTapBootProvider = Provider<void>((ref) {
  if (ref.watch(allowFakeRemindersProvider)) return;
  final gw = ref.watch(notificationsGatewayProvider);
  void open(String? payload) {
    final route = routeForPayload(payload);
    if (route != null) ref.read(routerProvider).go(route);
  }

  final sub = gw.taps.listen(open);
  ref.onDispose(sub.cancel);
  unawaited(gw.launchPayload().then(open, onError: (_) {}));
});
