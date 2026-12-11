import 'dart:ui' show SemanticsFlag;
import 'package:best_note/l10n/error_l10n.dart';
import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/errors/err_code.dart';
import 'package:best_note/data/fake/fake_members_repository.dart';
import 'package:best_note/data/providers/members_providers.dart';
import 'package:best_note/features/workspace_admin/ws_member_detail_page.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_fonts.dart';

class _Role extends CurrentRoleNotifier {
  _Role(this.r);
  final WorkspaceRole r;
  @override
  WorkspaceRole build() => r;
}

/// Q78: nút "Xóa thành viên" ở SCR-WS-MEMBER-DETAIL kiểm quyền bằng `checkRemoveMember`:
/// được thì nút bật; không được thì nút tắt kèm lý do đọc được (chữ và Semantics); chính mình / chủ sở hữu thì không có nút.
Future<void> _pump(WidgetTester tester, {required String id, required WorkspaceRole role, String lang = 'vi', Brightness b = Brightness.light, double scale = 1}) async {
  await tester.binding.setSurfaceSize(const Size(402, 1400));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(ProviderScope(
    key: UniqueKey(),
    overrides: [currentRoleProvider.overrideWith(() => _Role(role)), membersRepositoryProvider.overrideWithValue(FakeMembersRepository())],
    child: MaterialApp(
      theme: buildTheme(b),
      locale: Locale(lang),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, c) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)), child: c!),
      home: Scaffold(body: WsMemberDetailPage(memberId: id)),
    ),
  ));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump();
}

const _enabled = Key('remove-member');
const _locked = Key('remove-member-locked');
const _reason = Key('remove-member-reason');

String _reasonText(String lang, ErrCode c) => lookupAppLocalizations(Locale(lang)).errText(c);

void main() {
  setUpAll(loadTestFonts);

  testWidgets('chủ sở hữu xóa được mọi vai trò còn lại: nút bật, không có lý do', (tester) async {
    for (final id in ['u2', 'u3', 'u4', 'u5']) {
      await _pump(tester, id: id, role: WorkspaceRole.owner);
      expect(find.byKey(_enabled), findsOneWidget, reason: id);
      expect(find.byKey(_locked), findsNothing, reason: id);
      expect(find.byKey(_reason), findsNothing, reason: id);
    }
  });

  testWidgets('quản trị viên xóa được editor/commenter/viewer, không xóa được quản trị viên khác', (tester) async {
    for (final id in ['u3', 'u4', 'u5']) {
      await _pump(tester, id: id, role: WorkspaceRole.admin);
      expect(find.byKey(_enabled), findsOneWidget, reason: id);
    }
    await _pump(tester, id: 'u2', role: WorkspaceRole.admin);
    expect(find.byKey(_enabled), findsNothing);
    expect(find.byKey(_locked), findsOneWidget);
    expect(find.descendant(of: find.byKey(_reason), matching: find.text(_reasonText('vi', ErrCode.ruleNoPermRemoveThis))), findsOneWidget);
  });

  for (final r in [WorkspaceRole.editor, WorkspaceRole.commenter, WorkspaceRole.viewer]) {
    testWidgets('${r.name}: nút xóa bị tắt, có lý do; chạm vào không mở xác nhận', (tester) async {
      await _pump(tester, id: 'u3', role: r);
      expect(find.byKey(_enabled), findsNothing);
      expect(find.byKey(_locked), findsOneWidget);
      expect(find.byKey(_reason), findsOneWidget);
      await tester.ensureVisible(find.byKey(_locked));
      await tester.pump();
      await tester.tap(find.byKey(_locked), warnIfMissed: false);
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.byKey(const Key('remove-title')), findsNothing);
    });
  }

  testWidgets('Semantics: nút tắt báo enabled=false và lý do nằm trong cây ngữ nghĩa', (tester) async {
    final h = tester.ensureSemantics();
    await _pump(tester, id: 'u3', role: WorkspaceRole.viewer);
    final reason = _reasonText('vi', ErrCode.ruleNoPermRemoveThis);
    expect(find.bySemanticsLabel(RegExp(RegExp.escape(reason))), findsWidgets);
    final node = tester.getSemantics(find.byKey(_locked));
    expect(node.hasFlag(SemanticsFlag.hasEnabledState) && !node.hasFlag(SemanticsFlag.isEnabled), isTrue);
    h.dispose();
  });

  testWidgets('chính mình và chủ sở hữu khác: không có nút xóa cũng không có nút tắt', (tester) async {
    await _pump(tester, id: 'u1', role: WorkspaceRole.owner); // mình
    expect(find.byKey(_enabled), findsNothing);
    expect(find.byKey(_locked), findsNothing);
    await _pump(tester, id: 'u1', role: WorkspaceRole.admin); // mình đang là admin, xem chủ sở hữu (u1 là "mình" theo meId nên đổi sang đối tượng owner khác không có trong dữ liệu mẫu)
    expect(find.byKey(_enabled), findsNothing);
  });

  testWidgets('lý do theo ngôn ngữ en và ja', (tester) async {
    await _pump(tester, id: 'u3', role: WorkspaceRole.viewer, lang: 'en');
    expect(find.text(_reasonText('en', ErrCode.ruleNoPermRemoveThis)), findsOneWidget);
    await _pump(tester, id: 'u3', role: WorkspaceRole.viewer, lang: 'ja');
    expect(find.text(_reasonText('ja', ErrCode.ruleNoPermRemoveThis)), findsOneWidget);
  });

  testWidgets('200% và nền tối: nút tắt kèm lý do không tràn', (tester) async {
    await _pump(tester, id: 'u3', role: WorkspaceRole.viewer, scale: 2, b: Brightness.dark);
    expect(tester.takeException(), isNull);
    expect(find.byKey(_locked), findsOneWidget);
  });
}
