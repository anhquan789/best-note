import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/widgets/member_widgets.dart';
import 'package:best_note/data/fake/fake_members_repository.dart';
import 'package:best_note/data/fake/fake_workspace_admin_repository.dart';
import 'package:best_note/data/models/member.dart';
import 'package:best_note/data/providers/members_providers.dart';
import 'package:best_note/data/providers/reminder_providers.dart' show releaseModeProvider;
import 'package:best_note/data/providers/workspace_admin_providers.dart';
import 'package:best_note/features/workspace_admin/ws_transfer_confirm_page.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/test_fonts.dart';

class _Role extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

class _Repo extends FakeMembersRepository {
  _Repo({required this.name, required this.email, this.otherUnnamed = false, this.meUnnamed = false}) : super(FakeMembersScenario.normal);
  final String name;
  final bool otherUnnamed, meUnnamed;
  final String? email;
  @override
  Future<List<Member>> load() async => [
        for (final m in await super.load())
          if (m.id == 'u3') Member(id: 'u3', name: name, initial: name.isEmpty ? '?' : name[0], colorIndex: 1, email: email, role: WorkspaceRole.editor)
          else if ((otherUnnamed && m.id == 'u4') || (meUnnamed && m.id == FakeMembersRepository.meId)) m.copyWith(name: '', initial: '?')
          else m,
      ];
}

Future<void> _pump(WidgetTester tester, {String lang = 'vi', String name = '', String? email = 'tanaka@example.com', double width = 402, double scale = 1, bool dark = false, bool otherUnnamed = false, bool meUnnamed = false}) async {
  await tester.binding.setSurfaceSize(Size(width, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final c = ProviderContainer(overrides: [
    currentRoleProvider.overrideWith(_Role.new),
    releaseModeProvider.overrideWithValue(false),
    meIdProvider.overrideWithValue(FakeMembersRepository.meId),
    membersRepositoryProvider.overrideWithValue(_Repo(name: name, email: email, otherUnnamed: otherUnnamed, meUnnamed: meUnnamed)),
    workspaceAdminRepositoryProvider.overrideWithValue(FakeWorkspaceAdminRepository(now: () => DateTime.utc(2026, 12, 5))),
  ]);
  addTearDown(c.dispose);
  c.listen(workspacesProvider, (_, _) {});
  c.listen(membersProvider, (_, _) {});
  // Chuyển xong màn này rời đi bằng router; màn đích vẫn đọc được trạng thái thành viên.
  final router = GoRouter(initialLocation: '/confirm', routes: [
    GoRoute(path: '/confirm', builder: (_, _) => const WsTransferConfirmPage(toId: 'u3')),
    GoRoute(path: '/settings/workspace', builder: (_, _) => const Scaffold(key: Key('after'))),
  ]);
  addTearDown(router.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(
    container: c,
    child: MaterialApp.router(
      routerConfig: router,
      debugShowCheckedModeBanner: false,
      locale: Locale(lang),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: buildTheme(dark ? Brightness.dark : Brightness.light),
      builder: (context, child) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)), child: child!),
    ),
  ));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 600));
  await tester.pump(const Duration(milliseconds: 600));
}

const _card = Key('transfer-target');

Future<void> _hold(WidgetTester tester) async {
  final f = find.byKey(const Key('transfer-hold'));
  await tester.ensureVisible(f);
  await tester.pump();
  final g = await tester.startGesture(tester.getCenter(f));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 2100));
  await g.up();
  await tester.pump(const Duration(milliseconds: 600));
  await tester.pump(const Duration(milliseconds: 600));
}

/// Vai của tôi đổi thành Quản trị viên = đã chuyển quyền (màn đang đứng không có router để rời đi).
bool _transferred(WidgetTester tester) {
  final c = ProviderScope.containerOf(tester.element(find.byType(Scaffold).first));
  return c.read(membersProvider).requireValue.firstWhere((m) => m.id == 'u3').role == WorkspaceRole.owner;
}
Finder _in(Finder f) => find.descendant(of: find.byKey(_card), matching: f);

void main() {
  setUpAll(loadTestFonts);

  for (final (lang, unnamed, role) in [('vi', 'Chưa đặt tên', 'Người chỉnh sửa'), ('en', 'No name yet', 'Editor'), ('ja', '名前未設定', '編集者')]) {
    testWidgets('người nhận chưa đặt tên: ảnh đại diện, "chưa đặt tên", vai và email ($lang)', (tester) async {
      await _pump(tester, lang: lang);
      expect(_in(find.byType(MemberAvatar)), findsOneWidget);
      expect(_in(find.text(unnamed)), findsOneWidget);
      expect(_in(find.text(role)), findsOneWidget);
      expect(_in(find.text('tanaka@example.com')), findsOneWidget);
    });

    testWidgets('không có email: ẩn hẳn dòng email, không nói gì về email ($lang)', (tester) async {
      await _pump(tester, lang: lang, email: null);
      expect(_in(find.textContaining('@')), findsNothing);
      expect(_in(find.textContaining(RegExp('email|メール', caseSensitive: false))), findsNothing);
    });
  }

  for (final (lang, reason) in [
    ('vi', 'Có nhiều thành viên chưa đặt tên nên không phân biệt được. Hãy nhờ người này đặt tên trong Hồ sơ trước.'),
    ('en', 'Several members have no name, so they can’t be told apart. Ask this person to set a name in Profile first.'),
    ('ja', '名前未設定のメンバーが複数いて区別できません。先にプロフィールで名前を設定してもらってください。'),
  ]) {
    testWidgets('từ 2 người chưa đặt tên và người nhận là một trong số đó: khóa nút giữ, nêu lý do ($lang)', (tester) async {
      await _pump(tester, lang: lang, email: null, otherUnnamed: true);
      expect(find.text(reason), findsOneWidget);
      await _hold(tester);
      expect(find.byKey(_card), findsOneWidget);
      expect(_transferred(tester), isFalse);
    });
  }

  testWidgets('chỉ một người chưa đặt tên: vẫn chuyển được', (tester) async {
    await _pump(tester, email: null);
    expect(find.byKey(const Key('transfer-unnamed')), findsNothing);
    await _hold(tester);
    expect(_transferred(tester), isTrue);
  });

  testWidgets('chủ sở hữu và người nhận đều chưa đặt tên: không thể nhầm nên vẫn chuyển được', (tester) async {
    await _pump(tester, email: null, meUnnamed: true);
    expect(find.byKey(const Key('transfer-unnamed')), findsNothing);
    await _hold(tester);
    expect(_transferred(tester), isTrue);
  });

  testWidgets('email rỗng cũng ẩn dòng email', (tester) async {
    await _pump(tester, email: '');
    expect(_in(find.text('')), findsNothing);
  });

  testWidgets('người nhận có tên thì không khóa dù người khác chưa đặt tên', (tester) async {
    await _pump(tester, name: 'Linh Trần', otherUnnamed: true);
    await _hold(tester);
    expect(_transferred(tester), isTrue);
  });

  testWidgets('có tên: hiện tên và email', (tester) async {
    await _pump(tester, name: 'Linh Trần');
    expect(_in(find.text('Linh Trần')), findsOneWidget);
    expect(_in(find.text('tanaka@example.com')), findsOneWidget);
  });

  testWidgets('trình đọc màn hình đọc người nhận trước nút giữ', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(tester);
    final labels = tester.semantics.simulatedAccessibilityTraversal().map((n) => n.label).toList();
    final who = labels.indexWhere((l) => l.contains('tanaka@example.com'));
    final hold = labels.indexWhere((l) => l.contains(lookupAppLocalizations(const Locale('vi')).wsDangerHold));
    expect(who, greaterThanOrEqualTo(0));
    expect(hold, greaterThan(who));
    handle.dispose();
  });

  for (final (width, scale) in [(300.0, 1.0), (300.0, 2.0), (402.0, 2.0)]) {
    testWidgets('không tràn ở ${width.toInt()} px chữ ${scale}x', (tester) async {
      await _pump(tester, name: 'Nguyễn Thị Phương Thảo Quỳnh Anh', email: 'nguyen.thi.phuong.thao.quynh.anh@example.com', width: width, scale: scale);
      expect(find.byKey(_card), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
