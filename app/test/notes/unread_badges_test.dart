import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/widgets/unread_badge.dart';
import 'package:best_note/data/providers/inbox_providers.dart';
import 'package:best_note/features/notes/notes_page.dart';
import 'package:best_note/features/notes/widgets/notes_header.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_fonts.dart';

/// Q76: huy hiệu số chưa đọc trên chuông ở đầu trang (SCR-NOTIF-LIST) và trên nút chuyển không gian (SCR-WS-SWITCHER):
/// 0 thì ẩn, quá 99 hiện "99+", nhãn đọc được số thật theo ngôn ngữ.
Widget _host(Widget child, {String lang = 'vi', Brightness b = Brightness.light, double scale = 1}) => MaterialApp(
      theme: buildTheme(b),
      locale: Locale(lang),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (ctx, w) => MediaQuery(data: MediaQuery.of(ctx).copyWith(textScaler: TextScaler.linear(scale)), child: w!),
      home: Scaffold(body: child),
    );

Widget _bar({int unread = 0, int elsewhere = 0}) => NotesAppBar(workspaceName: 'Studio', workspaceInitial: 'S', workspaceColor: Colors.teal, unread: unread, unreadElsewhere: elsewhere);

class _Role extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

String? _label(WidgetTester tester, Finder f) => tester.getSemantics(f).label;

void main() {
  setUpAll(loadTestFonts);

  test('chữ trên huy hiệu: 0 ẩn, 1..99 giữ số, > 99 là 99+', () {
    expect([for (final n in [-3, 0, 1, 9, 99, 100, 5000]) UnreadBadge.text(n)], ['', '', '1', '9', '99', '99+', '99+']);
  });

  testWidgets('UnreadBadge: 0 không dựng gì; có số thì hiện chữ', (tester) async {
    await tester.pumpWidget(_host(const Column(children: [UnreadBadge(key: Key('b0'), count: 0), UnreadBadge(key: Key('b5'), count: 5), UnreadBadge(key: Key('b150'), count: 150)])));
    expect(find.descendant(of: find.byKey(const Key('b0')), matching: find.byType(Text)), findsNothing);
    expect(find.descendant(of: find.byKey(const Key('b5')), matching: find.text('5')), findsOneWidget);
    expect(find.descendant(of: find.byKey(const Key('b150')), matching: find.text('99+')), findsOneWidget);
  });

  testWidgets('chuông: 0 chưa đọc thì không có huy hiệu và nhãn là "Thông báo"', (tester) async {
    final h = tester.ensureSemantics();
    await tester.pumpWidget(_host(_bar()));
    expect(find.byKey(const Key('bell-badge')), findsNothing);
    expect(_label(tester, find.byKey(const Key('bell'))), 'Thông báo');
    h.dispose();
  });

  testWidgets('chuông: có huy hiệu, quá 99 hiện 99+ nhưng nhãn đọc số thật', (tester) async {
    final h = tester.ensureSemantics();
    await tester.pumpWidget(_host(_bar(unread: 3)));
    expect(find.descendant(of: find.byKey(const Key('bell-badge')), matching: find.text('3')), findsOneWidget);
    expect(_label(tester, find.byKey(const Key('bell'))), contains('3 chưa đọc'));
    await tester.pumpWidget(_host(_bar(unread: 150)));
    expect(find.descendant(of: find.byKey(const Key('bell-badge')), matching: find.text('99+')), findsOneWidget);
    expect(_label(tester, find.byKey(const Key('bell'))), contains('150 chưa đọc'));
    h.dispose();
  });

  testWidgets('chuông: nhãn theo ngôn ngữ en (số ít/số nhiều) và ja', (tester) async {
    final h = tester.ensureSemantics();
    await tester.pumpWidget(_host(_bar(unread: 1), lang: 'en'));
    expect(_label(tester, find.byKey(const Key('bell'))), 'Notifications, 1 unread');
    await tester.pumpWidget(_host(_bar(unread: 4), lang: 'en'));
    expect(_label(tester, find.byKey(const Key('bell'))), 'Notifications, 4 unread');
    await tester.pumpWidget(_host(_bar(unread: 4), lang: 'ja'));
    expect(_label(tester, find.byKey(const Key('bell'))), '通知, 未読4件');
    h.dispose();
  });

  testWidgets('nút chuyển không gian: huy hiệu tổng chưa đọc ở không gian khác, 0 thì ẩn, nhãn nêu số', (tester) async {
    final h = tester.ensureSemantics();
    await tester.pumpWidget(_host(_bar()));
    expect(find.byKey(const Key('workspace-badge')), findsNothing);
    await tester.pumpWidget(_host(_bar(elsewhere: 7)));
    expect(find.descendant(of: find.byKey(const Key('workspace-badge')), matching: find.text('7')), findsOneWidget);
    expect(_label(tester, find.byKey(const Key('workspace-chip'))), contains('7 chưa đọc ở không gian khác'));
    await tester.pumpWidget(_host(_bar(elsewhere: 120), lang: 'en'));
    expect(find.descendant(of: find.byKey(const Key('workspace-badge')), matching: find.text('99+')), findsOneWidget);
    expect(_label(tester, find.byKey(const Key('workspace-chip'))), contains('120 unread in other workspaces'));
    h.dispose();
  });

  for (final lang in ['vi', 'ja']) {
    for (final dark in [false, true]) {
      testWidgets('$lang ${dark ? 'tối' : 'sáng'} chữ 200%: thanh trên có huy hiệu không tràn', (tester) async {
        tester.view.physicalSize = const Size(402, 874);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(_host(_bar(unread: 120, elsewhere: 7), lang: lang, b: dark ? Brightness.dark : Brightness.light, scale: 2));
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('NotesPage nối dữ liệu thật: chuông theo inboxUnreadProvider, nút không gian theo tổng chưa đọc của không gian khác (dữ liệu giả: 3)', (tester) async {
    tester.view.physicalSize = const Size(402, 874);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(
      overrides: [currentRoleProvider.overrideWith(_Role.new), inboxUnreadProvider.overrideWithValue(5)],
      child: _host(const NotesPage()),
    ));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.descendant(of: find.byKey(const Key('bell-badge')), matching: find.text('5')), findsOneWidget);
    expect(find.descendant(of: find.byKey(const Key('workspace-badge')), matching: find.text('3')), findsOneWidget);
  });
}
