import 'package:best_note/bootstrap.dart';
import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/router/app_router.dart';
import 'package:best_note/core/router/guards.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/widgets/share_note_sheet.dart';
import 'package:best_note/data/fake/fake_share_repository.dart';
import 'package:best_note/data/plans/plans.dart';
import 'package:best_note/data/providers/share_providers.dart';
import 'package:best_note/features/plans/plans_l10n.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/test_fonts.dart';

class _S extends SessionNotifier {
  @override
  SessionState build() => const SessionState(signedIn: true, consented: true, workspaceChosen: true);
}

class _Owner extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

Future<void> open(WidgetTester tester, String route, String lang, {double scale = 1, bool dark = false}) async {
  tester.view.physicalSize = const Size(402, 874);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({'pref.language': lang, if (dark) 'pref.themeMode': 'dark', if (scale != 1) 'pref.textScale': (scale * 100).round()});
  final sp = await SharedPreferences.getInstance();
  await tester.pumpWidget(ProviderScope(overrides: [sharedPreferencesProvider.overrideWithValue(sp), sessionProvider.overrideWith(_S.new), currentRoleProvider.overrideWith(_Owner.new)], child: const BestNoteApp()));
  await tester.pump(const Duration(seconds: 1));
  ProviderScope.containerOf(tester.element(find.byType(BestNoteApp))).read(routerProvider).go(route);
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 400));
  }
}

/// WP-18 lát 3 (Gói, Thông báo, Chia sẻ): chữ đổi theo ngôn ngữ, ja không tràn ở 200% và giao diện tối.
void main() {
  setUpAll(loadTestFonts);

  test('hàm chọn chuỗi của Gói đúng ở cả ba ngôn ngữ', () {
    final vi = lookupAppLocalizations(const Locale('vi')), en = lookupAppLocalizations(const Locale('en')), ja = lookupAppLocalizations(const Locale('ja'));
    expect((vi.planLimitTitle(LimitKind.members), en.planLimitTitle(LimitKind.storage), ja.planLimitTitle(LimitKind.workspaces)), ('Đã đạt giới hạn thành viên', 'Storage limit reached', 'ワークスペース数の上限に達しました'));
    expect((vi.planName(PlanId.team), en.planName(PlanId.free), ja.planName(PlanId.free)), ('Team', 'Free', '無料'));
    expect((vi.planKindName(LimitKind.storage), en.planKindName(LimitKind.members), ja.planKindName(LimitKind.workspaces)), ('Dung lượng', 'Members', 'ワークスペース'));
    expect((vi.planHistoryText(90), vi.planHistoryText(730), en.planHistoryText(365), en.planHistoryText(30), ja.planHistoryText(730)), ('giữ 90 ngày gần nhất', 'giữ 2 năm gần nhất', 'keeps the last year', 'keeps the last 30 days', '直近2年分を保持'));
    expect(en.planOverflow(1), contains('1 item you'));
    expect(en.planOverflow(3), contains('3 items you'));
    expect((vi.shareMembers('Kuma'), en.shareMembers('Kuma'), ja.shareMembers('Kuma')), ('Thành viên của Kuma', 'Members of Kuma', 'Kumaのメンバー'));
  });

  testWidgets('Gói bằng tiếng Nhật', (tester) async {
    await open(tester, '/settings/plan', 'ja');
    expect(find.text('プラン'), findsWidgets);
  });

  testWidgets('Gói bằng tiếng Anh', (tester) async {
    await open(tester, '/settings/plan', 'en');
    expect(find.text('Plan'), findsWidgets);
  });

  testWidgets('Mời qua liên kết bằng tiếng Nhật: tên vai trò cũng theo ngôn ngữ', (tester) async {
    await open(tester, '/settings/members/invite', 'ja');
    expect(find.text('編集者'), findsOneWidget);
    expect(find.text('Người chỉnh sửa'), findsNothing);
  });

  testWidgets('Thông báo bằng tiếng Nhật', (tester) async {
    await open(tester, '/notifications', 'ja');
    expect(find.text('通知'), findsWidgets);
    expect(find.text('この項目を閲覧する権限がなくなりました'), findsWidgets, reason: 'câu bảo vệ của mục bị ẩn theo ngôn ngữ đang chọn');
    expect(tester.takeException(), isNull);
  });

  for (final route in ['/settings/plan', '/settings/plan/upgrade', '/settings/plan/limit?kind=storage&overflow=3', '/notifications', '/i/abc', '/e/abc', '/settings/members/invite']) {
    testWidgets('ja ở $route: không tràn ở chữ 200% và giao diện tối', (tester) async {
      await open(tester, route, 'ja', scale: 2, dark: true);
      expect(tester.takeException(), isNull);
    });
  }

  for (final dark in [false, true]) {
    testWidgets('bảng chia sẻ ghi chú bằng tiếng Nhật, chữ 200%, ${dark ? 'tối' : 'sáng'}: đủ chữ, không tràn', (tester) async {
      await tester.binding.setSurfaceSize(const Size(402, 874));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final c = ProviderContainer(overrides: [shareRepositoryProvider.overrideWithValue(FakeShareRepository()), currentRoleProvider.overrideWith(_Owner.new)]);
      addTearDown(c.dispose);
      await tester.pumpWidget(UncontrolledProviderScope(
        container: c,
        child: MaterialApp(
          theme: buildTheme(dark ? Brightness.dark : Brightness.light),
          locale: const Locale('ja'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: const TextScaler.linear(2)), child: child!),
          home: const Scaffold(body: ShareNoteSheet(noteId: 'n1', title: '企画会議')),
        ),
      ));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('ノートを共有'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
