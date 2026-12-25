import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/router/app_router.dart';
import '../local/local_workspace_store.dart' show localWorkspaceId;
import '../reminders/local_notifications.dart';
import 'database_providers.dart';
import 'reminder_providers.dart';
import 'workspace_admin_providers.dart';
import 'workspace_guard_providers.dart';

/// Thông báo "lời nhắc này thuộc không gian bạn không còn ở" chờ hiện một lần (xem `WorkspaceNoticeHost`).
class ReminderGoneNoticeNotifier extends Notifier<bool> {
  @override
  bool build() => false;
  void raise() => state = true;
  void clear() => state = false;
}

final reminderGoneNoticeProvider = NotifierProvider<ReminderGoneNoticeNotifier, bool>(ReminderGoneNoticeNotifier.new);

/// Xử lý một lần chạm thông báo nhắc: payload lạ bị bỏ; nhắc của không gian khác không gian đang mở thì chuyển sang đúng không gian
/// (qua `switchTo`: đổi cả vai) rồi mới mở; không gian đã bị gỡ/mất quyền/không còn thì KHÔNG mở sai nơi, báo rõ. Thông báo đặt từ bản cũ (không có mã
/// không gian) mở trong không gian đang mở như trước. Thay được trong test.
final reminderTapHandlerProvider = Provider<Future<void> Function(String? payload)>((ref) => (payload) async {
      final route = routeForPayload(payload);
      if (route == null) return;
      final wid = widForPayload(payload);
      if (wid != null) {
        final base = ref.read(baseDatabaseProvider);
        final target = wid == base.workspaceId ? localWorkspaceId : wid; // không gian cá nhân đi bằng mã `local-ws` trong danh sách
        final active = ref.read(currentWorkspaceIdProvider);
        final activePersonal = active == localWorkspaceId || active == base.workspaceId;
        final same = target == localWorkspaceId ? activePersonal : active == target;
        if (!same) {
          var ok = !ref.read(lostWorkspaceIdsProvider).contains(wid);
          if (ok) {
            try {
              await ref.read(workspacesProvider.notifier).switchTo(target);
            } catch (_) {
              ok = false;
            }
          }
          if (!ok) {
            ref.read(reminderGoneNoticeProvider.notifier).raise();
            return;
          }
        }
      }
      ref.read(routerProvider).go(route);
    });

/// Chạm thông báo nhắc → mở đúng màn. Nghe chạm khi app đang chạy và xử lý đúng một lần thông báo đã mở app từ trạng thái tắt.
/// Chỉ hoạt động ở release (bản giả của debug không có thông báo thật). Payload lạ/hỏng/trỏ ra ngoài bị bỏ ([routeForPayload]).
final reminderTapBootProvider = Provider<void>((ref) {
  if (ref.watch(allowFakeRemindersProvider)) return;
  final gw = ref.watch(notificationsGatewayProvider);
  void open(String? payload) => unawaited(ref.read(reminderTapHandlerProvider)(payload).then<void>((_) {}, onError: (Object _) {}));

  final sub = gw.taps.listen(open);
  ref.onDispose(sub.cancel);
  unawaited(gw.launchPayload().then(open, onError: (_) {}));
});
