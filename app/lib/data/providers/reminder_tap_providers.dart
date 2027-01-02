import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/router/app_router.dart';
import '../../core/state/app_state.dart' show clockProvider, viewerTzProvider;
import '../../core/state/now.dart' show viewerWall;
import '../../core/state/prefs.dart' show profileTzProvider;
import '../../core/utils/calendar_dates.dart';
import '../local/local_workspace_store.dart' show localWorkspaceId;
import '../reminders/local_notifications.dart';
import '../repositories/tasks_repository.dart';
import '../repositories/workspace_admin_repository.dart' show WorkspaceAdminError, WorkspaceAdminException;
import 'database_providers.dart';
import 'reminder_providers.dart';
import 'tasks_providers.dart';
import 'workspace_admin_providers.dart';
import 'workspace_guard_providers.dart';

/// Vì sao chạm nhắc không mở được: không còn ở không gian đó, hoặc chưa đọc được danh sách không gian (mất mạng; dữ liệu vẫn ở trên máy).
enum ReminderTapNotice { gone, unreachable }

/// Câu báo chờ hiện một lần (xem `WorkspaceNoticeHost`).
class ReminderTapNoticeNotifier extends Notifier<ReminderTapNotice?> {
  @override
  ReminderTapNotice? build() => null;
  void raise(ReminderTapNotice n) => state = n;
  void clear() => state = null;
}

final reminderTapNoticeProvider = NotifierProvider<ReminderTapNoticeNotifier, ReminderTapNotice?>(ReminderTapNoticeNotifier.new);

/// Chuyển sang [target]; null = đã chuyển. Vắng khỏi danh sách mà máy còn dữ liệu của nó thì CHƯA kết luận mất quyền
/// (danh sách thiếu khi mất mạng; mất quyền thật thì hub đã xóa dữ liệu): tải lại danh sách một lần rồi mới báo chưa mở được.
Future<ReminderTapNotice?> _switchForReminder(Ref ref, String target) async {
  if (ref.read(lostWorkspaceIdsProvider).contains(target)) return ReminderTapNotice.gone;
  for (var retried = false;; retried = true) {
    try {
      await ref.read(workspacesProvider.notifier).switchTo(target);
      return null;
    } on WorkspaceAdminException catch (e) {
      if (e.error == WorkspaceAdminError.removed) return ReminderTapNotice.gone;
    } catch (_) {}
    if (target != localWorkspaceId && !(await ref.read(baseDatabaseProvider).knownWorkspaceIds()).contains(target)) return ReminderTapNotice.gone;
    if (retried) return ReminderTapNotice.unreachable;
    ref.invalidate(workspacesProvider);
  }
}

/// Màn "Ngày" (có danh sách việc) của ngày hạn HIỆN TẠI (Q402, Q404). Việc đã xóa, không đọc được: hôm nay.
/// `j` khác nhau mỗi lần chạm để màn đang mở cũng nhảy lại đúng ngày.
Future<String> _taskDayRoute(Ref ref, String? payload) async {
  DateTime? day;
  final id = taskIdForPayload(payload);
  final repo = ref.read(tasksRepositoryProvider);
  if (id != null && repo is TaskLookup) {
    try {
      day = (await (repo as TaskLookup).find(id))?.dayIn(ref.read(viewerTzProvider));
    } catch (_) {}
  }
  day ??= viewerWall(ref.read(clockProvider)(), ref.read(profileTzProvider));
  return '/calendar/date/${dateKey(day)}?j=${DateTime.now().microsecondsSinceEpoch}';
}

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
          final notice = await _switchForReminder(ref, target);
          if (notice != null) {
            ref.read(reminderTapNoticeProvider.notifier).raise(notice);
            return;
          }
        }
      }
      ref.read(routerProvider).go(route == '/calendar/day' ? await _taskDayRoute(ref, payload) : route);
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
