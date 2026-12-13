import 'dart:ui' show Tristate;
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/fake/fake_notification_inbox_repository.dart';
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

/// Q133: dạng dòng thông báo theo prototype notif-list.html: avatar người gửi kèm biểu tượng loại, nhãn "Mới" và chấm,
/// gom nhóm trong thẻ bo góc, nền dòng chưa đọc nhạt dần.
void main() {
  setUpAll(loadTestFonts);

  testWidgets('dòng chưa đọc có nhãn "Mới" và chấm; dòng đã đọc không có', (tester) async {
    await pump(tester);
    for (final id in ['n1', 'n2', 'n4']) {
      expect(k('row-new-$id'), findsOneWidget, reason: id);
      expect(k('dot-$id'), findsOneWidget, reason: id);
    }
    for (final id in ['n3', 'n5']) {
      expect(k('row-new-$id'), findsNothing, reason: id);
      expect(k('dot-$id'), findsNothing, reason: id);
    }
    expect(find.descendant(of: k('row-new-n1'), matching: find.text('Mới')), findsOneWidget);
  });

  testWidgets('avatar người gửi (chữ cái đầu) kèm biểu tượng loại ở góc; thông báo hệ thống không có avatar người', (tester) async {
    await pump(tester);
    expect(find.descendant(of: k('row-avatar-n1'), matching: find.text('L')), findsOneWidget, reason: 'Linh Trần');
    expect(find.descendant(of: k('row-avatar-n3'), matching: find.text('M')), findsOneWidget, reason: 'Minh Nguyễn');
    expect(k('row-badge-n1'), findsOneWidget);
    expect(k('row-badge-n3'), findsOneWidget);
    expect(k('row-avatar-n6'), findsNothing, reason: 'mục đã mất quyền xem: không lộ tên người gửi');
    expect(k('row-badge-n6'), findsNothing);
  });

  testWidgets('mục mất quyền có nhãn "Không có quyền"; mục thường thì không', (tester) async {
    await pump(tester);
    expect(find.descendant(of: k('row-noaccess-n6'), matching: find.text('Không có quyền')), findsOneWidget);
    expect(k('row-noaccess-n1'), findsNothing);
  });

  testWidgets('giờ nằm cùng dòng với nhãn Mới (dòng phụ), không còn cột giờ bên phải', (tester) async {
    await pump(tester);
    final time = tester.getTopLeft(find.text('09:48'));
    final badge = tester.getTopLeft(k('row-new-n1'));
    expect((time.dy - badge.dy).abs(), lessThan(8));
    expect(time.dx, lessThan(badge.dx));
  });

  testWidgets('mỗi nhóm ngày nằm trong một thẻ bo góc: Hôm nay (n1, n2, n3), Hôm qua (n4), Trước đó (n5, n6)', (tester) async {
    await pump(tester);
    for (final (card, ids) in [('today', ['n1', 'n2', 'n3']), ('yesterday', ['n4']), ('earlier', ['n5', 'n6'])]) {
      for (final id in ids) {
        expect(find.descendant(of: k('notif-card-$card'), matching: k('inbox-$id')), findsOneWidget, reason: '$card/$id');
      }
    }
    final deco = tester.widget<Container>(k('notif-card-today')).decoration! as BoxDecoration;
    expect(deco.borderRadius, isNotNull);
  });

  testWidgets('nền dòng chưa đọc là dải nhạt dần (primarySoft → surface); dòng đã đọc không tô', (tester) async {
    await pump(tester);
    expect((tester.widget<Container>(k('row-bg-n1')).decoration! as BoxDecoration).gradient, isNotNull);
    expect((tester.widget<Container>(k('row-bg-n3')).decoration as BoxDecoration?)?.gradient, isNull);
  });

  testWidgets('Semantics: dòng chưa đọc đọc "Mới"; dòng đã đọc thì không', (tester) async {
    final sem = tester.ensureSemantics();
    await pump(tester);
    expect(tester.getSemantics(k('inbox-n1')).label, contains('Mới'));
    expect(tester.getSemantics(k('inbox-n3')).label, isNot(contains('Mới')));
    sem.dispose();
  });

  testWidgets('chạm dòng vẫn đánh dấu đã đọc, chấm vẫn dùng được (hành vi không đổi)', (tester) async {
    final c = await pump(tester);
    await tester.tap(k('inbox-n2'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(k('dot-n1'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(c.read(inboxUnreadProvider), 2);
    expect(k('row-new-n1'), findsNothing);
  });

  for (final (lang, newText, noAccess) in [('en', 'New', 'No access'), ('ja', '新着', '権限なし'), ('vi', 'Mới', 'Không có quyền')]) {
    testWidgets('nhãn $lang', (tester) async {
      await pump(tester, lang: lang);
      expect(find.descendant(of: k('row-new-n1'), matching: find.text(newText)), findsOneWidget);
      expect(find.descendant(of: k('row-noaccess-n6'), matching: find.text(noAccess)), findsOneWidget);
    });
  }

  testWidgets('tối và chữ 200% không tràn', (tester) async {
    await pump(tester, dark: true, scale: 2);
    expect(tester.takeException(), isNull);
    expect(k('row-new-n1'), findsOneWidget);
  });
}
