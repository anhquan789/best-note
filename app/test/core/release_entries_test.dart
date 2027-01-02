import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/router/guards.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/router/app_router.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/data/fake/fake_plan_gateway.dart';
import 'package:best_note/data/fake/fake_members_repository.dart';
import 'package:best_note/data/providers/members_providers.dart';
import 'package:best_note/data/providers/plan_providers.dart';
import 'package:best_note/data/providers/reminder_providers.dart' show releaseModeProvider;
import 'package:best_note/l10n/app_localizations.dart';
import 'package:best_note/bootstrap.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/test_fonts.dart';

/// Q262: bản phát hành không đưa người dùng tới trang "chưa khả dụng ở bản này".
class _SignedIn extends SessionNotifier {
  @override
  SessionState build() => const SessionState(signedIn: true, consented: true, workspaceChosen: true);
}

/// Chủ sở hữu: người xem vốn không thấy nút mời nên không chứng minh được gì.
class _Owner extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

final vi = lookupAppLocalizations(const Locale('vi'));

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 400));
  }
}

Future<void> _go(WidgetTester tester, String route, {List<Object> extra = const []}) async {
  tester.view.physicalSize = const Size(402, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({});
  final p = await SharedPreferences.getInstance();
  await tester.pumpWidget(ProviderScope(
    key: UniqueKey(),
    overrides: [sharedPreferencesProvider.overrideWithValue(p), sessionProvider.overrideWith(_SignedIn.new), currentRoleProvider.overrideWith(_Owner.new), releaseModeProvider.overrideWithValue(true), ...extra.cast()],
    child: const BestNoteApp(),
  ));
  await tester.pump(const Duration(seconds: 1));
  ProviderScope.containerOf(tester.element(find.byType(BestNoteApp))).read(routerProvider).go(route);
  await _settle(tester);
}

Future<void> _close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 5));
}

Finder _k(String key) => find.byKey(Key(key));

void main() {
  setUpAll(loadTestFonts);

  testWidgets('Cài đặt: không còn chip, hàng hồ sơ, mục danh sách hay kết quả tìm của tính năng chưa có', (tester) async {
    await _go(tester, '/settings');
    expect(_k('quick-plan'), findsNothing);
    expect(_k('prof-plan'), findsNothing);
    final card = tester.widget<Column>(find.ancestor(of: _k('prof-sync'), matching: find.byType(Column)).first).children;
    for (var i = 1; i < card.length; i++) {
      expect(identical(card[i], card[i - 1]), isFalse, reason: 'hai đường kẻ dính nhau');
    }
    for (final title in [vi.settingsCatItemPlanTitle, vi.settingsCatItemGcalTitle, vi.settingsCatItemDevicesTitle, vi.settingsCatItemImeLabTitle, vi.settingsCatItemMergeLabTitle]) {
      expect(find.text(title), findsNothing, reason: title);
    }
    for (final (query, title) in [('nang cap', vi.settingsCatItemPlanTitle), ('google', vi.settingsCatItemGcalTitle), ('thiet bi', vi.settingsCatItemDevicesTitle), ('telex', vi.settingsCatItemImeLabTitle), ('xung dot', vi.settingsCatItemMergeLabTitle)]) {
      await tester.enterText(find.byType(TextField).first, query);
      await _settle(tester);
      expect(find.text(title), findsNothing, reason: query);
    }
    await _close(tester);
  });

  testWidgets('có cổng thật thì lối vào tự hiện lại (theo provider, không theo cờ cứng)', (tester) async {
    await _go(tester, '/settings', extra: [planGatewayProvider.overrideWithValue(FakePlanGateway())]);
    expect(_k('quick-plan'), findsOneWidget);
    expect(find.text(vi.settingsCatItemPlanTitle), findsWidgets);
    await _close(tester);
  });

  testWidgets('Bảo mật, Ghi chú, trình soạn, Lịch, Thành viên, Cài đặt không gian: không còn nút dẫn tới "chưa khả dụng"', (tester) async {
    await _go(tester, '/settings/security');
    expect(_k('security-devices'), findsNothing);
    await _close(tester);

    await _go(tester, '/notes');
    expect(_k('bell'), findsNothing);
    await _close(tester);

    await _go(tester, '/notes/edit/n1');
    expect(_k('attach-chips'), findsOneWidget);
    expect(_k('chip-comments'), findsNothing);
    expect(_k('hdr-comments'), findsNothing);
    expect(find.bySemanticsLabel(vi.shareShare), findsNothing);
    await tester.tap(find.text(vi.edMoreChip));
    await _settle(tester);
    expect(_k('chip-export'), findsOneWidget);
    expect(_k('chip-versions'), findsNothing);
    await _close(tester);

    await _go(tester, '/calendar/event/e1');
    expect(find.bySemanticsLabel(vi.calShare), findsNothing);
    await _close(tester);

    await _go(tester, '/settings/members');
    expect(find.bySemanticsLabel(vi.membersPageInvite), findsNothing);
    expect(find.text(vi.membersPageInvite), findsNothing);
    await _close(tester);

    await _go(tester, '/settings/workspace');
    expect(_k('row-invite-links'), findsNothing);
    await _close(tester);
  });

  testWidgets('Thành viên khi mới có mình bạn: không rủ mời nếu chưa mời được', (tester) async {
    await _go(tester, '/settings/members', extra: [meIdProvider.overrideWithValue(FakeMembersRepository.meId), membersRepositoryProvider.overrideWithValue(FakeMembersRepository(FakeMembersScenario.empty))]);
    expect(find.text(vi.membersPageAloneTitle), findsOneWidget);
    expect(find.text(vi.membersPageAloneText), findsNothing);
    expect(find.text(vi.membersPageAloneSoloText), findsOneWidget);
    await _close(tester);
  });

  testWidgets('Bố cục: không cho chọn thanh 4 mục khi mục thứ tư (Thông báo) chưa có', (tester) async {
    await _go(tester, '/settings/layout');
    expect(_k('layout-current'), findsOneWidget);
    expect(_k('layout-nav-4'), findsNothing);
    await _close(tester);
  });

  testWidgets('mở thẳng địa chỉ vẫn không lỗi', (tester) async {
    for (final route in ['/settings/plan', '/settings/gcal', '/settings/devices', '/notifications', '/notes/edit/n1/versions', '/notes/edit/n1/comments', '/settings/members/invite', '/settings/ime', '/settings/merge-lab']) {
      await _go(tester, route);
      expect(tester.takeException(), isNull, reason: route);
      await _close(tester);
    }
  });
}
