import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/fake/fake_plan_gateway.dart';
import 'package:best_note/data/plans/plans.dart';
import 'package:best_note/data/providers/plan_providers.dart';
import 'package:best_note/data/providers/reminder_providers.dart' show releaseModeProvider;
import 'package:best_note/features/plans/plan_current_page.dart';
import 'package:best_note/features/plans/plan_limit_page.dart';
import 'package:best_note/features/plans/plan_upgrade_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/test_fonts.dart';

class _Role extends CurrentRoleNotifier {
  _Role(this.r);
  final WorkspaceRole r;
  @override
  WorkspaceRole build() => r;
}

class _Offline extends OfflineNotifier {
  _Offline(this.v);
  final bool v;
  @override
  bool build() => v;
}

final t0 = DateTime.utc(2026, 12, 10, 3);

Future<ProviderContainer> pump(
  WidgetTester tester,
  Widget page, {
  WorkspaceRole role = WorkspaceRole.owner,
  bool offline = false,
  bool release = false,
  FakePlanScenario scenario = FakePlanScenario.normal,
  bool dark = false,
  double scale = 1,
}) async {
  await tester.binding.setSurfaceSize(const Size(402, 1500));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final c = ProviderContainer(overrides: [
    currentRoleProvider.overrideWith(() => _Role(role)),
    offlineProvider.overrideWith(() => _Offline(offline)),
    releaseModeProvider.overrideWithValue(release),
    if (!release) planGatewayProvider.overrideWithValue(FakePlanGateway(scenario, () => t0)),
  ]);
  addTearDown(c.dispose);
  final router = GoRouter(routes: [
    GoRoute(path: '/', builder: (_, _) => page),
    GoRoute(path: '/settings', builder: (_, _) => const Scaffold(body: Text('SETTINGS'))),
    GoRoute(path: '/settings/plan', builder: (_, _) => const Scaffold(body: Text('PLAN-CURRENT'))),
    GoRoute(path: '/settings/plan/upgrade', builder: (_, _) => const Scaffold(body: Text('PLAN-UPGRADE'))),
    GoRoute(path: '/settings/plan/limit', builder: (_, st) => Scaffold(body: Text('PLAN-LIMIT ${st.uri.queryParameters['kind']}'))),
    GoRoute(path: '/settings/members', builder: (_, _) => const Scaffold(body: Text('MEMBERS'))),
  ]);
  await tester.pumpWidget(UncontrolledProviderScope(
    container: c,
    child: MaterialApp.router(
      routerConfig: router,
      theme: buildTheme(dark ? Brightness.dark : Brightness.light),
      builder: (context, child) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)), child: child!),
    ),
  ));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump(const Duration(milliseconds: 500));
  return c;
}

Future<void> settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 600));
  await tester.pump(const Duration(milliseconds: 600));
}

Future<void> tapKey(WidgetTester tester, String key) async {
  final f = find.byKey(Key(key));
  await tester.ensureVisible(f);
  await tester.pump();
  await tester.tap(f);
  await settle(tester);
}

String textOf(WidgetTester tester, String key) => tester.widget<Text>(find.byKey(Key(key))).data!;

/// SCR-PLAN-CURRENT / SCR-PLAN-UPGRADE / SCR-PLAN-LIMIT. Số liệu là minh họa: màn luôn ghi "chờ G1", không có giá.
void main() {
  setUpAll(loadTestFonts);

  group('SCR-PLAN-CURRENT', () {
    testWidgets('gói Miễn phí, ghi rõ chờ G1/số liệu minh họa, ba thanh giới hạn với đúng số dùng/giới hạn', (tester) async {
      await pump(tester, const PlanCurrentPage());
      expect(textOf(tester, 'plan-name'), 'Miễn phí');
      expect(find.byKey(const Key('plan-banner-g1')), findsOneWidget);
      expect(textOf(tester, 'meter-members-value'), '6 / 10');
      expect(textOf(tester, 'meter-workspaces-value'), '2 / 3');
      expect(textOf(tester, 'meter-storage-value'), contains('1 GB'));
      expect(find.byKey(const Key('plan-over-banner')), findsNothing);
    });
    testWidgets('thanh giới hạn có nhãn mức độ bằng chữ (không chỉ màu): 6/10 và 0,72/1 GB đều còn thoải mái', (tester) async {
      await pump(tester, const PlanCurrentPage());
      expect(find.descendant(of: find.byKey(const Key('meter-members')), matching: find.text('Còn thoải mái')), findsOneWidget);
      expect(find.descendant(of: find.byKey(const Key('meter-storage')), matching: find.text('Còn thoải mái')), findsOneWidget);
    });
    testWidgets('team đang vượt giới hạn do hạ gói: báo dữ liệu vẫn nguyên, chỉ chặn thêm mới', (tester) async {
      await pump(tester, const PlanCurrentPage(), scenario: FakePlanScenario.over);
      expect(find.byKey(const Key('plan-over-banner')), findsOneWidget);
      expect(find.textContaining('Dữ liệu vẫn nguyên'), findsOneWidget);
      expect(find.descendant(of: find.byKey(const Key('meter-members')), matching: find.text('Đã đạt giới hạn — chặn thêm mới')), findsOneWidget);
    });
    testWidgets('Chủ sở hữu thấy nút Nâng cấp dẫn tới so sánh gói; Quản lý và Khôi phục chưa có màn nên ẩn', (tester) async {
      await pump(tester, const PlanCurrentPage());
      expect(find.byKey(const Key('plan-manage')), findsNothing);
      expect(find.byKey(const Key('plan-restore')), findsNothing);
      await tapKey(tester, 'plan-upgrade');
      expect(find.text('PLAN-UPGRADE'), findsOneWidget);
    });
    testWidgets('Quản trị viên: thấy mức dùng nhưng không có nút nâng cấp, có ghi chú chỉ Chủ sở hữu', (tester) async {
      await pump(tester, const PlanCurrentPage(), role: WorkspaceRole.admin);
      expect(find.byKey(const Key('meter-members')), findsOneWidget);
      expect(find.byKey(const Key('plan-upgrade')), findsNothing);
      expect(find.byKey(const Key('plan-owner-only')), findsOneWidget);
    });
    testWidgets('editor/commenter/viewer: chỉ thấy tên gói, không thấy mức dùng', (tester) async {
      for (final r in [WorkspaceRole.editor, WorkspaceRole.commenter, WorkspaceRole.viewer]) {
        await pump(tester, const PlanCurrentPage(), role: r);
        expect(textOf(tester, 'plan-name'), 'Miễn phí', reason: r.name);
        expect(find.byKey(const Key('meter-members')), findsNothing, reason: r.name);
        expect(find.byKey(const Key('plan-no-usage')), findsOneWidget, reason: r.name);
        expect(find.byKey(const Key('plan-upgrade')), findsNothing, reason: r.name);
      }
    });
    testWidgets('ngoại tuyến: biểu ngữ "đang hiện thông tin gói đã tải"', (tester) async {
      await pump(tester, const PlanCurrentPage(), offline: true);
      expect(find.byKey(const Key('plan-offline')), findsOneWidget);
    });
    testWidgets('lỗi tải: báo dữ liệu trong app vẫn an toàn và có Thử lại', (tester) async {
      await pump(tester, const PlanCurrentPage(), scenario: FakePlanScenario.error);
      expect(find.byKey(const Key('plan-error')), findsOneWidget);
      expect(find.byKey(const Key('plan-retry')), findsOneWidget);
    });
    testWidgets('release chưa có cổng: báo chưa khả dụng, không có Thử lại', (tester) async {
      await pump(tester, const PlanCurrentPage(), release: true);
      expect(find.byKey(const Key('plan-unavailable')), findsOneWidget);
      expect(find.byKey(const Key('plan-retry')), findsNothing);
    });
    testWidgets('không có giá tiền ở bất kỳ đâu trên màn', (tester) async {
      await pump(tester, const PlanCurrentPage());
      expect(find.textContaining('₫'), findsNothing);
      expect(find.textContaining(r'$'), findsNothing);
      expect(find.textContaining('đ/'), findsNothing);
    });
    testWidgets('chữ 200% và giao diện tối không tràn', (tester) async {
      await pump(tester, const PlanCurrentPage(), scale: 2, dark: true);
      expect(tester.takeException(), isNull);
    });
  });

  group('SCR-PLAN-UPGRADE', () {
    testWidgets('bảng so sánh hai gói với giới hạn minh họa, ghi rõ chờ G1, không có giá', (tester) async {
      await pump(tester, const PlanUpgradePage());
      expect(find.byKey(const Key('compare-free')), findsOneWidget);
      expect(find.byKey(const Key('compare-team')), findsOneWidget);
      expect(find.byKey(const Key('plan-banner-g1')), findsOneWidget);
      expect(find.textContaining('₫'), findsNothing);
      expect(find.textContaining('Đọc, xuất và khôi phục luôn miễn phí'), findsOneWidget);
    });
    testWidgets('Chủ sở hữu chọn gói Team: đổi gói thành công và báo đã chuyển', (tester) async {
      final c = await pump(tester, const PlanUpgradePage());
      await tapKey(tester, 'choose-team');
      expect(c.read(planProvider).requireValue.plan, PlanId.team);
      expect(find.text('Đã chuyển sang gói Team'), findsOneWidget);
    });
    testWidgets('không phải Chủ sở hữu: báo chỉ Chủ sở hữu mới nâng cấp, không có nút chọn', (tester) async {
      await pump(tester, const PlanUpgradePage(), role: WorkspaceRole.admin);
      expect(find.byKey(const Key('upgrade-owner-only')), findsOneWidget);
      expect(find.byKey(const Key('choose-team')), findsNothing);
      await tapKey(tester, 'upgrade-back');
      expect(find.text('SETTINGS'), findsOneWidget);
    });
    testWidgets('ngoại tuyến: báo cần mạng để nâng cấp, nút tắt', (tester) async {
      final c = await pump(tester, const PlanUpgradePage(), offline: true);
      expect(find.byKey(const Key('upgrade-offline')), findsOneWidget);
      await tapKey(tester, 'choose-team');
      expect(c.read(planProvider).requireValue.plan, PlanId.free);
    });
    testWidgets('release chưa có thanh toán: nút báo chưa khả dụng, gói không đổi', (tester) async {
      await pump(tester, const PlanUpgradePage(), release: true);
      expect(find.byKey(const Key('upgrade-unavailable')), findsOneWidget);
      expect(find.byKey(const Key('choose-team')), findsNothing);
    });
    testWidgets('đang ở gói Team: đánh dấu gói hiện tại, không có nút chọn lại', (tester) async {
      final c = await pump(tester, const PlanUpgradePage());
      await tapKey(tester, 'choose-team');
      expect(find.byKey(const Key('choose-team')), findsNothing);
      expect(find.byKey(const Key('current-team')), findsOneWidget);
      expect(c.read(planProvider).requireValue.plan, PlanId.team);
    });
    testWidgets('chữ 200% tối không tràn', (tester) async {
      await pump(tester, const PlanUpgradePage(), scale: 2, dark: true);
      expect(tester.takeException(), isNull);
    });
  });

  group('SCR-PLAN-LIMIT', () {
    testWidgets('nói rõ dữ liệu không mất, vẫn đọc/sửa/bình luận/xuất; Chủ sở hữu có nâng cấp và dọn bớt', (tester) async {
      await pump(tester, const PlanLimitPage(kind: LimitKind.members));
      expect(find.byKey(const Key('limit-data-safe')), findsOneWidget);
      expect(find.textContaining('Không mất gì cả'), findsOneWidget);
      await tapKey(tester, 'limit-upgrade');
      expect(find.text('PLAN-UPGRADE'), findsOneWidget);
    });
    testWidgets('tiêu đề theo loại giới hạn (thành viên, không gian, dung lượng)', (tester) async {
      for (final (k, text) in [(LimitKind.members, 'thành viên'), (LimitKind.workspaces, 'không gian'), (LimitKind.storage, 'dung lượng')]) {
        await pump(tester, PlanLimitPage(kind: k));
        expect(textOf(tester, 'limit-title'), contains(text), reason: k.name);
      }
    });
    testWidgets('có mục tạo khi ngoại tuyến vượt giới hạn: báo số mục được giữ lại', (tester) async {
      await pump(tester, const PlanLimitPage(kind: LimitKind.members, overflow: 3));
      expect(find.byKey(const Key('limit-overflow')), findsOneWidget);
      expect(find.textContaining('3 mục'), findsOneWidget);
      await pump(tester, const PlanLimitPage(kind: LimitKind.members));
      expect(find.byKey(const Key('limit-overflow')), findsNothing);
    });
    testWidgets('không phải Chủ sở hữu: không có nâng cấp; có sao chép lời nhắn gửi Chủ sở hữu và dọn bớt', (tester) async {
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') copied = (call.arguments as Map)['text'] as String;
        return null;
      });
      addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
      await pump(tester, const PlanLimitPage(kind: LimitKind.members), role: WorkspaceRole.editor);
      expect(find.byKey(const Key('limit-upgrade')), findsNothing);
      expect(find.byKey(const Key('limit-cleanup')), findsOneWidget);
      await tapKey(tester, 'limit-copy');
      expect(copied, isNotNull);
      expect(copied, contains('nâng cấp'));
    });
    testWidgets('"Dọn bớt để có chỗ" dẫn tới danh sách tương ứng (thành viên → Thành viên)', (tester) async {
      await pump(tester, const PlanLimitPage(kind: LimitKind.members));
      await tapKey(tester, 'limit-cleanup');
      expect(find.text('MEMBERS'), findsOneWidget);
    });
    testWidgets('ngoại tuyến: ghi rõ nội dung tạo vẫn giữ trên máy và đồng bộ khi có mạng', (tester) async {
      await pump(tester, const PlanLimitPage(kind: LimitKind.members), offline: true);
      expect(find.byKey(const Key('limit-offline')), findsOneWidget);
    });
    testWidgets('chữ 200% tối không tràn', (tester) async {
      await pump(tester, const PlanLimitPage(kind: LimitKind.storage, overflow: 2), scale: 2, dark: true);
      expect(tester.takeException(), isNull);
    });
  });
}
