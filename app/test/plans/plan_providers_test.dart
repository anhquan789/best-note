import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/data/fake/fake_plan_gateway.dart';
import 'package:best_note/data/plans/plans.dart';
import 'package:best_note/data/providers/plan_providers.dart';
import 'package:best_note/data/providers/reminder_providers.dart' show releaseModeProvider;
import 'package:best_note/data/repositories/plan_gateway.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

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

class _FailChange extends FakePlanGateway {
  @override
  Future<PlanSnapshot> change(PlanId to) async => throw Exception('mạng');
}

final t0 = DateTime.utc(2026, 12, 10, 3);

ProviderContainer boot({WorkspaceRole role = WorkspaceRole.owner, bool offline = false, bool release = false, PlanGateway? gateway}) {
  final c = ProviderContainer(overrides: [
    currentRoleProvider.overrideWith(() => _Role(role)),
    offlineProvider.overrideWith(() => _Offline(offline)),
    releaseModeProvider.overrideWithValue(release),
    if (!release) planGatewayProvider.overrideWithValue(gateway ?? FakePlanGateway(FakePlanScenario.normal, () => t0)),
  ]);
  addTearDown(c.dispose);
  c.listen(planProvider, (_, _) {});
  return c;
}

Future<void> expectPlanError(Future<void> f, PlanError e) => expectLater(f, throwsA(isA<PlanException>().having((x) => x.error, 'error', e)));

/// Bản giả và trạng thái gói (SCR-PLAN-CURRENT / SCR-PLAN-UPGRADE).
void main() {
  group('FakePlanGateway', () {
    test('mặc định: gói Miễn phí, mức dùng trong giới hạn, có giờ tải', () async {
      final s = await FakePlanGateway(FakePlanScenario.normal, () => t0).load();
      expect(s.plan, PlanId.free);
      expect(s.fetchedAtUtc, t0);
      expect(overLimitKinds(s.usage, planLimits(s.plan)), isEmpty);
      expect(s.usage.members, 6);
    });
    test('kịch bản vượt giới hạn: có loại vượt nhưng dữ liệu còn nguyên (mức dùng không bị giảm)', () async {
      final s = await FakePlanGateway(FakePlanScenario.over, () => t0).load();
      expect(overLimitKinds(s.usage, planLimits(s.plan)), isNotEmpty);
      expect(s.usage.members, greaterThan(planLimits(s.plan).members));
    });
    test('kịch bản lỗi ném lỗi tải', () async {
      await expectLater(FakePlanGateway(FakePlanScenario.error, () => t0).load(), throwsA(isA<PlanException>()));
    });
    test('đổi gói: lần tải sau thấy gói mới, mức dùng giữ nguyên', () async {
      final g = FakePlanGateway(FakePlanScenario.normal, () => t0);
      final before = await g.load();
      final after = await g.change(PlanId.team);
      expect(after.plan, PlanId.team);
      expect((await g.load()).plan, PlanId.team);
      expect(after.usage.members, before.usage.members);
    });
  });

  group('PlanNotifier', () {
    test('tải gói và mức dùng', () async {
      final c = boot();
      final s = await c.read(planProvider.future);
      expect(s.plan, PlanId.free);
    });
    test('Chủ sở hữu nâng gói được; danh sách phản ánh gói mới', () async {
      final c = boot();
      await c.read(planProvider.future);
      await c.read(planProvider.notifier).change(PlanId.team);
      expect(c.read(planProvider).requireValue.plan, PlanId.team);
    });
    test('Quản trị viên, editor, commenter, viewer không đổi được gói', () async {
      for (final r in [WorkspaceRole.admin, WorkspaceRole.editor, WorkspaceRole.commenter, WorkspaceRole.viewer]) {
        final c = boot(role: r);
        await c.read(planProvider.future);
        await expectPlanError(c.read(planProvider.notifier).change(PlanId.team), PlanError.forbidden);
        expect(c.read(planProvider).requireValue.plan, PlanId.free, reason: r.name);
      }
    });
    test('ngoại tuyến: cần mạng, gói không đổi', () async {
      final c = boot(offline: true);
      await c.read(planProvider.future);
      await expectPlanError(c.read(planProvider.notifier).change(PlanId.team), PlanError.needsNetwork);
      expect(c.read(planProvider).requireValue.plan, PlanId.free);
    });
    test('cổng lỗi khi đổi: giữ gói cũ và báo failed', () async {
      final c = boot(gateway: _FailChange());
      await c.read(planProvider.future);
      await expectPlanError(c.read(planProvider.notifier).change(PlanId.team), PlanError.failed);
      expect(c.read(planProvider).requireValue.plan, PlanId.free);
    });
    test('release chưa có cổng/thanh toán: báo unavailable ở cả tải lẫn đổi', () async {
      final c = boot(release: true);
      await expectLater(c.read(planProvider.future), throwsA(isA<PlanException>().having((e) => e.error, 'error', PlanError.unavailable)));
      await expectPlanError(c.read(planProvider.notifier).change(PlanId.team), PlanError.unavailable);
    });
    test('lỗi lạ khi tải được bọc thành PlanException(failed)', () async {
      final c = boot(gateway: FakePlanGateway(FakePlanScenario.error, () => t0));
      await expectLater(c.read(planProvider.future), throwsA(isA<PlanException>()));
    });
  });
}
