// coverage:ignore-file
// Lớp mỏng duy nhất gọi plugin `flutter_local_notifications` (cần nền tảng thật, không chạy được trong test); logic nằm ở `local_notifications.dart`.
import 'dart:async';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import 'notifications_gateway.dart';

/// Kênh của lời nhắc; bản im lặng là kênh riêng vì Android không cho đổi âm thanh của kênh sau khi đã tạo.
const _channelId = 'reminders';
const _silentChannelId = 'reminders_silent';

/// Cách hiện một lời nhắc; [silent] (giờ yên lặng) thì vẫn vào danh sách thông báo nhưng không tiếng, không rung.
NotificationDetails reminderNotificationDetails({required bool silent}) => NotificationDetails(
      android: silent
          ? const AndroidNotificationDetails(_silentChannelId, 'Reminders (silent)', importance: Importance.low, priority: Priority.low, playSound: false, enableVibration: false, silent: true)
          : const AndroidNotificationDetails(_channelId, 'Reminders', importance: Importance.high, priority: Priority.high),
      iOS: DarwinNotificationDetails(presentSound: !silent),
    );

class FlutterNotificationsGateway implements NotificationsGateway {
  final _plugin = FlutterLocalNotificationsPlugin();
  final _taps = StreamController<String>.broadcast();
  Future<void>? _init;

  @override
  Future<void> initialize() => _init ??= _plugin
      .initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@drawable/ic_stat_reminder'),
          // Quyền hỏi bằng luồng riêng của app (có màn giải thích trước), không hỏi lúc khởi tạo.
          iOS: DarwinInitializationSettings(requestAlertPermission: false, requestBadgePermission: false, requestSoundPermission: false),
        ),
        onDidReceiveNotificationResponse: (r) {
          final p = r.payload;
          if (p != null) _taps.add(p);
        },
      )
      .then((_) {});

  @override
  Future<List<PendingNotification>> pending() async => [for (final p in await _plugin.pendingNotificationRequests()) PendingNotification(id: p.id, payload: p.payload)];

  @override
  Future<void> schedule({required int id, required String title, required DateTime fireAtUtc, required String payload, bool silent = false}) => _plugin.zonedSchedule(
        id: id,
        title: title,
        scheduledDate: tz.TZDateTime.from(fireAtUtc, tz.UTC),
        notificationDetails: reminderNotificationDetails(silent: silent),
        // Không dùng báo thức chính xác (cần quyền riêng): có thể lệch vài phút khi máy ở chế độ tiết kiệm pin.
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: payload,
      );

  @override
  Future<void> cancel(int id) => _plugin.cancel(id: id);

  @override
  Future<bool> isEnabled() async {
    final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) return await android.areNotificationsEnabled() ?? false;
    final ios = _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
    if (ios != null) return (await ios.checkPermissions())?.isEnabled ?? false;
    return false;
  }

  @override
  Future<bool> requestPermission() async {
    final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) return await android.requestNotificationsPermission() ?? false;
    final ios = _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
    if (ios != null) return await ios.requestPermissions(alert: true, badge: true, sound: true) ?? false;
    return false;
  }

  @override
  Future<void> openSettings() => _plugin.openAppNotificationSettings();

  @override
  Stream<String> get taps => _taps.stream;

  @override
  Future<String?> launchPayload() async {
    final d = await _plugin.getNotificationAppLaunchDetails();
    return (d?.didNotificationLaunchApp ?? false) ? d?.notificationResponse?.payload : null;
  }
}
