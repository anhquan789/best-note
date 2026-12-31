import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'notifications_gateway.dart';
import 'reminder.dart';
import 'reminder_permission.dart';
import 'reminder_scheduler.dart';

/// Id số của thông báo cho một lần nhắc: băm FNV-1a 32 bit của id chuỗi, cắt còn 31 bit dương (hệ điều hành cần số nguyên).
/// Ổn định giữa các lần chạy để hủy đúng thông báo; trùng băm giữa hai lần nhắc đang chờ là cực hiếm và chỉ làm một lần nhắc bị thay bằng lần kia.
int notificationIdOf(String reminderId) {
  var h = 0x811c9dc5;
  for (final unit in utf8.encode(reminderId)) {
    h ^= unit;
    h = (h * 0x01000193) & 0xffffffff;
  }
  return h & 0x7fffffff;
}

/// Đường dẫn mở khi chạm thông báo: sự kiện → `/calendar/event/:id`; việc có hạn (`task:…`) → lịch ngày.
String routeForReminder(Reminder r) => r.eventId.startsWith('task:') ? '/calendar/day' : '/calendar/event/${Uri.encodeComponent(r.eventId)}';

/// Payload ghi vào thông báo: id lần nhắc (để biết thông báo nào do ta lên lịch) và đường dẫn mở.
String encodePayload(Reminder r) => jsonEncode({'rid': r.id, 'route': routeForReminder(r), if (r.workspaceId != null) 'wid': r.workspaceId});

final _widPattern = RegExp(r'^[A-Za-z0-9_\-]{1,128}$');

/// Mã không gian trong payload (null nếu thông báo đặt từ bản cũ, hoặc mã không phải chuỗi an toàn).
String? widForPayload(String? payload) {
  final w = _decode(payload)?['wid'];
  return w is String && _widPattern.hasMatch(w) ? w : null;
}

final _eventRoute = RegExp(r'^/calendar/event/[A-Za-z0-9%_\-@.:]+$');

Map<String, dynamic>? _decode(String? payload) {
  if (payload == null || payload.isEmpty) return null;
  try {
    final m = jsonDecode(payload);
    return m is Map<String, dynamic> ? m : null;
  } catch (_) {
    return null;
  }
}

// `task:<id>@<giờ xảy ra>@<số phút>@<dấu nội dung>[@q<giờ nhắc>][@s]`, xem `Reminder.id` và `Reminder.asSilent`.
final _taskRid = RegExp(r'^task:(.+?)@-?\d+@\d+@[0-9a-f]{8}(@q-?\d+)?(@s)?$');

/// Id việc của thông báo nhắc việc, đọc từ `rid` nên thông báo đặt từ bản cũ cũng có; null nếu không phải nhắc việc.
String? taskIdForPayload(String? payload) {
  final rid = _decode(payload)?['rid'];
  return rid is String ? _taskRid.firstMatch(rid)?.group(1) : null;
}

/// Đường dẫn trong payload, CHỈ khi là đường dẫn nội bộ đã biết (sự kiện hoặc lịch ngày); payload lạ/hỏng/trỏ ra ngoài → null.
String? routeForPayload(String? payload) {
  final route = _decode(payload)?['route'];
  if (route is! String) return null;
  if (route == '/calendar/day' || (_eventRoute.hasMatch(route) && !route.contains('..'))) return route;
  return null;
}

/// Bộ lập lịch cho bản release: lên lịch thông báo cục bộ qua [NotificationsGateway]. Thông báo CHỈ có tiêu đề (tiêu đề sự kiện/việc;
/// việc trong ghi chú khóa đã được thay bằng câu chung ở khâu lập kế hoạch).
class LocalNotificationScheduler implements ReminderScheduler {
  LocalNotificationScheduler(this.gateway);
  final NotificationsGateway gateway;

  @override
  Future<Set<String>> pendingIds() async {
    await gateway.initialize();
    final out = <String>{};
    for (final p in await gateway.pending()) {
      final rid = _decode(p.payload)?['rid'];
      if (rid is String) out.add(rid);
    }
    return out;
  }

  @override
  Future<void> schedule(Reminder r) async {
    await gateway.initialize();
    await gateway.schedule(id: notificationIdOf(r.id), title: r.title, fireAtUtc: r.fireAtUtc.toUtc(), payload: encodePayload(r), silent: r.silent);
  }

  @override
  Future<void> cancel(String id) async {
    await gateway.initialize();
    await gateway.cancel(notificationIdOf(id));
  }
}

/// Nhớ "đã từng hỏi quyền" để phân biệt chưa quyết định với bị từ chối (hệ điều hành không cho biết).
abstract class AskedStore {
  bool wasAsked();
  void markAsked();
}

class MemoryAskedStore implements AskedStore {
  bool _asked = false;
  @override
  bool wasAsked() => _asked;
  @override
  void markAsked() => _asked = true;
}

class PrefsAskedStore implements AskedStore {
  PrefsAskedStore(this.prefs);
  final SharedPreferences? prefs;
  static const _key = 'pref.notifPermissionAsked';
  @override
  bool wasAsked() => prefs?.getBool(_key) ?? false;
  @override
  void markAsked() => prefs?.setBool(_key, true);
}

/// Quyền thông báo cho bản release: trạng thái lấy từ cổng; chưa bật + chưa hỏi = chưa quyết định, chưa bật + đã hỏi = bị từ chối
/// (hệ điều hành không phân biệt từ chối thường và vĩnh viễn nên màn Cài đặt luôn có đường vào "Mở Cài đặt").
class LocalNotificationPermissionService implements ReminderPermissionService {
  LocalNotificationPermissionService(this.gateway, {required this.store});
  final NotificationsGateway gateway;
  final AskedStore store;

  @override
  Future<ReminderPermission> status() async {
    await gateway.initialize();
    if (await gateway.isEnabled()) return ReminderPermission.granted;
    return store.wasAsked() ? ReminderPermission.denied : ReminderPermission.notDetermined;
  }

  @override
  Future<ReminderPermission> request() async {
    await gateway.initialize();
    final granted = await gateway.requestPermission();
    store.markAsked();
    return granted ? ReminderPermission.granted : ReminderPermission.denied;
  }

  @override
  Future<void> openSettings() => gateway.openSettings();
}
