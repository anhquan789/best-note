import 'package:best_note/core/services/device_time_zone.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/utils/calendar_labels.dart';
import 'package:best_note/core/utils/zoned_time.dart';
import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/fake/fake_reminder_permission_service.dart';
import 'package:best_note/data/fake/fake_reminder_scheduler.dart';
import 'package:best_note/data/providers/calendar_providers.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/reminder_providers.dart';
import 'package:best_note/data/reminders/reminder_coordinator.dart';
import 'package:best_note/data/reminders/reminder_permission.dart';
import 'package:best_note/data/repositories/calendar_repository.dart';
import 'package:best_note/features/auth/profile_page.dart';
import 'package:best_note/features/calendar/timezone_sheet.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/settle_until.dart';
import '../support/test_fonts.dart';

/// Q323: máy không cho biết tên múi giờ thì theo độ lệch hiện tại của máy, không rơi về Hà Nội.
final _now = DateTime.utc(2026, 11, 1);

Future<ProviderContainer> _container(FakeDeviceTimeZone device, {String? saved, DateTime? now}) async {
  device.at = now ?? _now;
  SharedPreferences.setMockInitialValues({'pref.viewerTz': ?saved});
  final prefs = await SharedPreferences.getInstance();
  final c = ProviderContainer(overrides: [sharedPreferencesProvider.overrideWithValue(prefs), deviceTimeZoneProvider.overrideWithValue(device)]);
  addTearDown(c.dispose);
  c.listen(viewerTzProvider, (_, _) {});
  await Future<void>.delayed(Duration.zero);
  return c;
}

Duration _min(int m) => Duration(minutes: m);

void main() {
  setUpAll(loadTestFonts);

  test('dạng độ lệch mà máy trả về (GMT+9, UTC+05:30, -0330) được hiểu đúng', () async {
    for (final (name, minutes) in [('GMT+09:00', 540), ('GMT+9', 540), ('GMT+0900', 540), ('UTC+05:30', 330), ('-03:30', -210), ('GMT-05:00', -300), ('GMT+05:45', 345), ('GMT+00:00', 0)]) {
      // Tháng 12: Newfoundland đã hết giờ mùa hè nên có múi giờ lệch đúng -3:30.
      final at = DateTime.utc(2026, 12, 1);
      final zone = (await _container(FakeDeviceTimeZone(name), now: at)).read(viewerTzProvider);
      expect(zoneOffsetMinutes(zone, at), minutes, reason: '$name → $zone');
    }
  });

  test('tên lạ, rỗng hoặc không đọc được: theo độ lệch hiện tại của máy', () async {
    for (final name in ['Mars/Olympus', '', null]) {
      for (final minutes in [540, -480, 330, 0]) {
        final zone = (await _container(FakeDeviceTimeZone(name, offset: _min(minutes)))).read(viewerTzProvider);
        expect(zoneOffsetMinutes(zone, _now), minutes, reason: '"$name" lệch $minutes → $zone');
      }
    }
  });

  test('không có múi giờ nào lệch đúng thì lấy giờ chẵn gần nhất, không về Hà Nội', () async {
    final zone = (await _container(FakeDeviceTimeZone('GMT-03:30'), now: DateTime.utc(2026, 7, 1))).read(viewerTzProvider);
    expect((zoneOffsetMinutes(zone, DateTime.utc(2026, 7, 1)) - -210).abs(), lessThanOrEqualTo(30), reason: zone);
  });

  test('không có plugin (test, nền tảng lạ) thì không đoán độ lệch', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final device = PluginDeviceTimeZone();
    expect(await device.current(), isNull);
    expect(device.currentOffset(), isNull);
  });

  test('plugin có nhưng báo lỗi thì dùng độ lệch của máy', () async {
    final messenger = TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
    const channel = MethodChannel('flutter_timezone');
    messenger.setMockMethodCallHandler(channel, (_) async => throw PlatformException(code: 'x'));
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    final device = PluginDeviceTimeZone();
    expect(await device.current(), isNull);
    expect(device.currentOffset(), DateTime.now().timeZoneOffset);
  });

  test('lệch đúng như Hà Nội thì vẫn gọi là Hà Nội', () async {
    expect((await _container(FakeDeviceTimeZone('', offset: _min(420)))).read(viewerTzProvider), defaultViewerTz);
  });

  test('tên hiểu được và lựa chọn trong Hồ sơ đứng trên độ lệch', () async {
    expect((await _container(FakeDeviceTimeZone('Asia/Seoul', offset: _min(-480)))).read(viewerTzProvider), 'Asia/Seoul');
    expect((await _container(FakeDeviceTimeZone('', offset: _min(540)), saved: 'Asia/Singapore')).read(viewerTzProvider), 'Asia/Singapore');
  });

  test('độ lệch đổi (giờ mùa hè, đi lại) thì đọc lại theo độ lệch mới; đã có tên rồi mà đọc lỗi thì giữ tên', () async {
    final device = FakeDeviceTimeZone(null, offset: _min(-300));
    final c = await _container(device);
    device.offset = _min(-240);
    await c.read(deviceTzProvider.notifier).refresh();
    expect(zoneOffsetMinutes(c.read(viewerTzProvider), _now), -240);
    device.zone = 'Europe/Paris';
    await c.read(deviceTzProvider.notifier).refresh();
    device.zone = null;
    await c.read(deviceTzProvider.notifier).refresh();
    expect(c.read(viewerTzProvider), 'Europe/Paris');
  });

  test('tên hiển thị của múi giờ theo độ lệch không lộ dấu ngược của mã Etc', () {
    expect(offsetZoneLabel('Etc/GMT-9'), 'UTC+9');
    expect(offsetZoneLabel('Etc/GMT+8'), 'UTC−8');
    expect(offsetZoneLabel('Asia/Tokyo'), isNull);
    expect(zoneForOffset(_min(17), _now), isNull, reason: 'không có múi giờ nào lệch như vậy');
  });

  test('lời nhắc sự kiện cả ngày nổ 09:00 đúng độ lệch của máy', () async {
    final s = FakeReminderScheduler();
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final event = CalendarEvent.allDay(id: 'ngay', title: 'Nghỉ', startDate: DateTime.utc(2026, 11, 3), reminders: const [0]);
    final c = ProviderContainer(overrides: [
      deviceTimeZoneProvider.overrideWithValue(FakeDeviceTimeZone('GMT+09:00')..at = _now),
      appDatabaseProvider.overrideWithValue(db),
      baseDatabaseProvider.overrideWithValue(db),
      clockProvider.overrideWithValue(() => _now),
      calendarRepositoryProvider.overrideWithValue(_Calendar([event])),
      reminderCoordinatorProvider.overrideWithValue(ReminderCoordinator(scheduler: s, gate: ReminderPermissionGate(FakeReminderPermissionService(ReminderPermission.granted)))),
    ]);
    addTearDown(c.dispose);
    c.listen(reminderAutoSyncProvider, (_, _) {});
    await c.read(deviceTzProvider.notifier).refresh();
    await settleUntil(() => s.scheduledReminders.length == 1 && s.scheduledReminders.single.fireAtUtc == DateTime.utc(2026, 11, 3, 0), atLeast: const Duration(milliseconds: 400));
    expect(s.scheduledReminders.single.fireAtUtc, DateTime.utc(2026, 11, 3, 0));
  });

  testWidgets('Hồ sơ cho thấy đang dùng UTC+9', (tester) async {
    await tester.binding.setSurfaceSize(const Size(402, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final c = await tester.runAsync(() => _container(FakeDeviceTimeZone('GMT+09:00')));
    await tester.pumpWidget(UncontrolledProviderScope(container: c!, child: MaterialApp(theme: buildTheme(Brightness.light), home: const Scaffold(body: ProfilePage()))));
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(milliseconds: 400));
    }
    expect(find.textContaining('UTC+9'), findsOneWidget);
    expect(find.textContaining('Etc/'), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('bảng múi giờ: cả hai phía hiện UTC+9, không lộ mã Etc, không thừa dấu chấm giữa', (tester) async {
    await tester.binding.setSurfaceSize(const Size(402, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(MaterialApp(
      theme: buildTheme(Brightness.light),
      home: Scaffold(body: TimeZoneSheet(current: 'Etc/GMT-9', viewerTz: 'Etc/GMT-9', atUtc: _now, canEdit: true, labels: const CalendarLabels(Locale('vi')))),
    ));
    await tester.pump(const Duration(milliseconds: 400));
    final card = find.byKey(const Key('tz-card'));
    expect(find.descendant(of: card, matching: find.textContaining('Etc/')), findsNothing);
    expect(find.descendant(of: card, matching: find.textContaining('UTC+9')), findsNWidgets(2));
    expect(find.descendant(of: card, matching: find.text('UTC+9')), findsOneWidget);
  });
}

class _Calendar implements CalendarRepository {
  _Calendar(this.events);
  final List<CalendarEvent> events;

  @override
  Future<CalendarData> load(DateTime around) async => CalendarData(events: events, from: DateTime(2026, 8, 1), to: DateTime(2027, 3, 1));

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError('${invocation.memberName}');
}
