import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/fake/fake_notification_inbox_repository.dart';
import 'package:best_note/data/notifications/inbox.dart';
import 'package:best_note/data/notifications/notification_prefs.dart';
import 'package:best_note/data/providers/inbox_providers.dart';
import 'package:best_note/data/providers/notification_prefs_providers.dart';
import 'package:best_note/data/providers/reminder_providers.dart' show releaseModeProvider;
import 'package:best_note/data/reminders/reminder_permission.dart';
import 'package:best_note/data/repositories/notification_inbox_repository.dart';
import 'package:best_note/features/notifications/notifications_page.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_fonts.dart';

final vi = lookupAppLocalizations(const Locale('vi'));

class _Offline extends OfflineNotifier {
  _Offline(this.v);
  final bool v;
  @override
  bool build() => v;
}

class _FailMark extends FakeNotificationInboxRepository {
  _FailMark(super.s, super.now);
  @override
  Future<void> markRead(String id) async => throw Exception('mạng');
  @override
  Future<void> markAllRead() async => throw Exception('mạng');
}

final t0 = DateTime.utc(2026, 12, 10, 3); // 10:00 giờ Việt Nam

Future<ProviderContainer> pump(
  WidgetTester tester, {
  FakeInboxScenario s = FakeInboxScenario.normal,
  bool offline = false,
  ReminderPermission perm = ReminderPermission.granted,
  bool release = false,
  NotificationInboxRepository? repo,
  bool dark = false,
  double scale = 1,
}) async {
  await tester.binding.setSurfaceSize(const Size(402, 1200));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final c = ProviderContainer(overrides: [
    if (!release) inboxRepositoryProvider.overrideWithValue(repo ?? FakeNotificationInboxRepository(s, t0)),
    offlineProvider.overrideWith(() => _Offline(offline)),
    notificationPermissionProvider.overrideWith((ref) async => perm),
    releaseModeProvider.overrideWithValue(release),
    clockProvider.overrideWithValue(() => t0),
  ]);
  addTearDown(c.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(
    container: c,
    child: MaterialApp(
      theme: buildTheme(dark ? Brightness.dark : Brightness.light),
      builder: (context, child) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)), child: child!),
      home: const NotificationsPage(),
    ),
  ));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump();
  return c;
}

void main() {
  // Q356: đánh dấu đã đọc hỏng thì trước đây chỉ lặng lẽ trở lại chưa đọc.
  for (final (ten, key) in [('tất cả', 'mark-all'), ('một mục', 'dot-n1')]) {
    testWidgets('đánh dấu đã đọc hỏng ($ten) thì nói rõ', (tester) async {
      await pump(tester, repo: _FailMark(FakeInboxScenario.normal, t0));
      await tester.tap(find.byKey(Key(key)));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(tester.takeException(), isNull);
      expect(find.text(lookupAppLocalizations(const Locale('vi')).errActionFailed), findsOneWidget);
    });
  }

  setUpAll(loadTestFonts);

  group('InboxNotifier', () {
    ProviderContainer boot({NotificationPrefs? prefs, NotificationInboxRepository? repo, bool release = false}) {
      final c = ProviderContainer(overrides: [
        if (!release) inboxRepositoryProvider.overrideWithValue(repo ?? FakeNotificationInboxRepository(FakeInboxScenario.normal, t0)),
        releaseModeProvider.overrideWithValue(release),
        notificationPrefsProvider.overrideWith(() => _Prefs(prefs ?? const NotificationPrefs())),
      ]);
      addTearDown(c.dispose);
      return c;
    }

    test('tải: mới nhất trước, đếm chưa đọc', () async {
      final c = boot();
      final items = await c.read(inboxProvider.future);
      expect(items.first.id, 'n1');
      expect(items, hasLength(6));
      expect(c.read(inboxUnreadProvider), 4);
    });
    test('loại đã tắt trong cài đặt thì không hiện trong hộp', () async {
      final c = boot(prefs: const NotificationPrefs().withKind(NotifyKind.mention, false));
      final items = await c.read(inboxProvider.future);
      expect(items.any((e) => e.kind == NotifyKind.mention), isFalse);
    });
    test('đánh dấu đã đọc một mục và tất cả', () async {
      final c = boot();
      await c.read(inboxProvider.future);
      await c.read(inboxProvider.notifier).markRead('n1');
      expect(c.read(inboxUnreadProvider), 3);
      await c.read(inboxProvider.notifier).markRead('n1');
      expect(c.read(inboxUnreadProvider), 3, reason: 'đánh dấu lại không đổi');
      await c.read(inboxProvider.notifier).markRead('khong-co');
      await c.read(inboxProvider.notifier).markAllRead();
      expect(c.read(inboxUnreadProvider), 0);
      await c.read(inboxProvider.notifier).markAllRead();
    });
    test('lưu lỗi thì hoàn lại chưa đọc', () async {
      final c = boot(repo: _FailMark(FakeInboxScenario.normal, t0));
      await c.read(inboxProvider.future);
      await c.read(inboxProvider.notifier).markRead('n1');
      expect(c.read(inboxUnreadProvider), 4);
      await c.read(inboxProvider.notifier).markAllRead();
      expect(c.read(inboxUnreadProvider), 4);
    });
    test('release chưa có cổng: lỗi unavailable; bản giả lỗi: loadFailed', () async {
      final r = boot(release: true);
      await expectLater(r.read(inboxProvider.future), throwsA(isA<InboxException>().having((e) => e.error, 'error', InboxError.unavailable)));
      expect(r.read(inboxUnreadProvider), 0);
      final e = boot(repo: FakeNotificationInboxRepository(FakeInboxScenario.error, t0));
      await expectLater(e.read(inboxProvider.future), throwsA(isA<InboxException>().having((x) => x.error, 'error', InboxError.loadFailed)));
    });
    test('lỗi lạ khi tải được bọc thành loadFailed', () async {
      final c = boot(repo: _Boom());
      await expectLater(c.read(inboxProvider.future), throwsA(isA<InboxException>()));
    });
    test('bản giả: kịch bản rỗng, và đánh dấu bền qua lần tải sau', () async {
      expect(await FakeNotificationInboxRepository(FakeInboxScenario.empty, t0).load(), isEmpty);
      final r = FakeNotificationInboxRepository(FakeInboxScenario.normal, t0);
      await r.markRead('n1');
      expect((await r.load()).firstWhere((e) => e.id == 'n1').read, isTrue);
      await r.markAllRead();
      expect((await r.load()).every((e) => e.read), isTrue);
    });
  });

  group('SCR-NOTIF-LIST', () {
    testWidgets('nhóm Hôm nay / Hôm qua / Trước đó, mục chưa đọc có chấm', (tester) async {
      await pump(tester);
      expect(find.text(vi.notifToday.toUpperCase()), findsOneWidget);
      expect(find.text(vi.notifYesterday.toUpperCase()), findsOneWidget);
      expect(find.text(vi.notifEarlier.toUpperCase()), findsOneWidget);
      expect(find.byKey(const Key('dot-n1')), findsOneWidget);
      expect(find.byKey(const Key('dot-n3')), findsNothing, reason: 'n3 đã đọc');
      expect(find.text('Từ 15:00 sang 16:00 hôm nay'), findsOneWidget);
    });
    testWidgets('chạm chấm xanh đánh dấu đã đọc; nút trên cùng đánh dấu tất cả rồi biến mất', (tester) async {
      final c = await pump(tester);
      await tester.tap(find.byKey(const Key('dot-n1')));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byKey(const Key('dot-n1')), findsNothing);
      expect(c.read(inboxUnreadProvider), 3);
      await tester.tap(find.byKey(const Key('mark-all')));
      await tester.pump(const Duration(milliseconds: 300));
      expect(c.read(inboxUnreadProvider), 0);
      expect(find.byKey(const Key('mark-all')), findsNothing);
    });
    testWidgets('vuốt sang phải đánh dấu đã đọc', (tester) async {
      final c = await pump(tester);
      await tester.fling(find.byKey(const Key('inbox-n2')), const Offset(400, 0), 2000);
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(c.read(inboxProvider).requireValue.firstWhere((e) => e.id == 'n2').read, isTrue);
      await tester.pump(const Duration(seconds: 1));
    });
    testWidgets('chạm một mục thường: đánh dấu đã đọc', (tester) async {
      final c = await pump(tester);
      await tester.tap(find.byKey(const Key('inbox-n4')));
      await tester.pump(const Duration(milliseconds: 300));
      expect(c.read(inboxProvider).requireValue.firstWhere((e) => e.id == 'n4').read, isTrue);
    });
    testWidgets('mục mất quyền: chỉ câu bảo vệ, tuyệt đối không có nội dung gốc; chạm mở bảng giải thích', (tester) async {
      await pump(tester);
      expect(find.text('Bạn không còn quyền xem mục này'), findsOneWidget);
      expect(find.textContaining('Bí mật'), findsNothing);
      expect(find.text('Nội dung đã bị gỡ khỏi bạn'), findsNothing);
      await tester.ensureVisible(find.byKey(const Key('inbox-n6')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('inbox-n6')));
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(find.byKey(const Key('hidden-title')), findsOneWidget);
      await tester.tap(find.text(vi.notifUnderstood));
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(find.byKey(const Key('hidden-title')), findsNothing);
      await tester.pump(const Duration(seconds: 1));
    });
    testWidgets('ngoại tuyến và thông báo đẩy tắt: có hai biểu ngữ; đã bật thì không có biểu ngữ đẩy', (tester) async {
      await pump(tester, offline: true, perm: ReminderPermission.permanentlyDenied);
      expect(find.byKey(const Key('offline-note')), findsOneWidget);
      expect(find.byKey(const Key('push-off-note')), findsOneWidget);
      expect(find.byKey(const Key('how-to-enable')), findsOneWidget);
    });
    testWidgets('có mạng và thông báo đẩy đã bật: không có biểu ngữ nào', (tester) async {
      await pump(tester);
      expect(find.byKey(const Key('offline-note')), findsNothing);
      expect(find.byKey(const Key('push-off-note')), findsNothing);
    });
    testWidgets('rỗng: báo chưa có thông báo, không có nút đánh dấu', (tester) async {
      await pump(tester, s: FakeInboxScenario.empty);
      expect(find.text(vi.notifEmptyTitle), findsOneWidget);
      expect(find.byKey(const Key('mark-all')), findsNothing);
    });
    testWidgets('lỗi tải: báo lỗi và Thử lại', (tester) async {
      await pump(tester, s: FakeInboxScenario.error);
      expect(find.text(vi.notifErrorTitle), findsOneWidget);
      expect(find.text(vi.notifRetry), findsOneWidget);
    });
    testWidgets('đang tải: có nhãn trợ năng', (tester) async {
      final h = tester.ensureSemantics();
      await tester.binding.setSurfaceSize(const Size(402, 1200));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(ProviderScope(
        overrides: [inboxRepositoryProvider.overrideWithValue(FakeNotificationInboxRepository(FakeInboxScenario.loading, t0)), notificationPermissionProvider.overrideWith((ref) async => ReminderPermission.granted)],
        child: MaterialApp(theme: buildTheme(Brightness.light), home: const NotificationsPage()),
      ));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.bySemanticsLabel(vi.notifLoading), findsOneWidget);
      h.dispose();
    });
    testWidgets('release chưa có cổng: báo chưa khả dụng, không có Thử lại', (tester) async {
      await pump(tester, release: true);
      expect(find.text(vi.notifUnavailable), findsOneWidget);
      expect(find.text(vi.notifRetry), findsNothing);
    });
    testWidgets('chữ 200%, giao diện tối không tràn', (tester) async {
      await pump(tester, scale: 2, dark: true);
      expect(tester.takeException(), isNull);
    });
  });
}

class _Prefs extends NotificationPrefsNotifier {
  _Prefs(this.p);
  final NotificationPrefs p;
  @override
  NotificationPrefs build() => p;
}

class _Boom extends FakeNotificationInboxRepository {
  _Boom() : super(FakeInboxScenario.normal, null);
  @override
  Future<List<InboxItem>> load() async => throw StateError('lạ');
}
