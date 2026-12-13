import 'dart:ui' show Tristate;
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
  String lang = 'vi',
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
      locale: Locale(lang),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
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


Finder k(String key) => find.byKey(Key(key));
Finder chip(String key, String text) => find.descendant(of: k(key), matching: find.text(text));

Future<void> tap(WidgetTester tester, String key) async {
  await tester.tap(k(key));
  await tester.pump(const Duration(milliseconds: 400));
}

/// Q132: chip lọc "Tất cả" và "Chưa đọc · N" ở đầu hộp thông báo (prototype notif-list.html).
void main() {
  setUpAll(loadTestFonts);

  testWidgets('mặc định "Tất cả" được chọn, thấy mọi dòng; chip Chưa đọc ghi số chưa đọc thật', (tester) async {
    final sem = tester.ensureSemantics();
    await pump(tester);
    expect(tester.getSemantics(k('notif-filter-all')).flagsCollection.isSelected, Tristate.isTrue);
    expect(tester.getSemantics(k('notif-filter-unread')).flagsCollection.isSelected, Tristate.isFalse);
    expect(chip('notif-filter-unread', 'Chưa đọc · 4'), findsOneWidget);
    for (final id in ['n1', 'n2', 'n3', 'n4', 'n5', 'n6']) {
      expect(k('inbox-$id'), findsOneWidget, reason: id);
    }
    sem.dispose();
  });

  testWidgets('bấm "Chưa đọc": chỉ còn các dòng chưa đọc', (tester) async {
    await pump(tester);
    await tap(tester, 'notif-filter-unread');
    for (final id in ['n1', 'n2', 'n4', 'n6']) {
      expect(k('inbox-$id'), findsOneWidget, reason: id);
    }
    expect(k('inbox-n3'), findsNothing);
    expect(k('inbox-n5'), findsNothing);
    await tap(tester, 'notif-filter-all');
    expect(k('inbox-n3'), findsOneWidget);
  });

  testWidgets('đọc một dòng: số N giảm và dòng rời khỏi danh sách "Chưa đọc"', (tester) async {
    await pump(tester);
    await tap(tester, 'notif-filter-unread');
    await tester.tap(k('dot-n1'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(chip('notif-filter-unread', 'Chưa đọc · 3'), findsOneWidget);
    expect(k('inbox-n1'), findsNothing);
    expect(k('inbox-n2'), findsOneWidget);
  });

  testWidgets('đọc hết: "Chưa đọc" rỗng riêng ("Bạn đã đọc hết"), "Tất cả" vẫn đủ dòng', (tester) async {
    await pump(tester);
    await tap(tester, 'notif-filter-unread');
    await tap(tester, 'mark-all');
    expect(chip('notif-filter-unread', 'Chưa đọc · 0'), findsOneWidget);
    expect(find.text('Bạn đã đọc hết'), findsOneWidget);
    expect(find.text('Chưa có thông báo nào'), findsNothing);
    await tap(tester, 'notif-filter-all');
    expect(find.text('Bạn đã đọc hết'), findsNothing);
    expect(k('inbox-n1'), findsOneWidget);
  });

  testWidgets('hộp rỗng thật: không có chip lọc, vẫn là "Chưa có thông báo nào"', (tester) async {
    await pump(tester, s: FakeInboxScenario.empty);
    expect(k('notif-filter-all'), findsNothing);
    expect(find.text('Chưa có thông báo nào'), findsOneWidget);
  });

  for (final (lang, all, unread, caught) in [('en', 'All', 'Unread · 4', 'You’re all caught up'), ('ja', 'すべて', '未読 · 4', 'すべて既読です'), ('vi', 'Tất cả', 'Chưa đọc · 4', 'Bạn đã đọc hết')]) {
    testWidgets('nhãn $lang', (tester) async {
      await pump(tester, lang: lang);
      expect(chip('notif-filter-all', all), findsOneWidget);
      expect(chip('notif-filter-unread', unread), findsOneWidget);
      await tap(tester, 'mark-all');
      await tap(tester, 'notif-filter-unread');
      expect(find.text(caught), findsOneWidget);
    });
  }

  testWidgets('vùng chạm ≥ 44; tối và chữ 200% không tràn', (tester) async {
    await pump(tester, dark: true, scale: 2);
    for (final key in ['notif-filter-all', 'notif-filter-unread']) {
      expect(tester.getSize(k(key)).height, greaterThanOrEqualTo(44), reason: key);
    }
    expect(tester.takeException(), isNull);
  });
}
