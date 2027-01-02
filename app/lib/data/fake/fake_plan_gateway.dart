import '../plans/plans.dart';
import '../repositories/plan_gateway.dart';

enum FakePlanScenario { normal, over, error }

/// Bản giả: gói Miễn phí với mức dùng theo prototype (6 thành viên, 0,72 GB); `over` là team đã vượt giới hạn do hạ gói. Chỉ debug và test.
class FakePlanGateway implements PlanGateway {
  FakePlanGateway([this.scenario = FakePlanScenario.normal, DateTime Function()? now]) : _now = now ?? DateTime.now;
  final FakePlanScenario scenario;
  final DateTime Function() _now;
  PlanId? _plan;

  @override
  Future<PlanSnapshot> load() async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    if (scenario == FakePlanScenario.error) throw const PlanException(PlanError.failed);
    final over = scenario == FakePlanScenario.over;
    return PlanSnapshot(
      plan: _plan ?? PlanId.free,
      usage: PlanUsage(workspaces: 2, members: over ? 12 : 6, storageBytes: over ? (1.1 * bytesPerGb).round() : (0.72 * bytesPerGb).round()),
      fetchedAtUtc: _now().toUtc(),
    );
  }

  @override
  Future<PlanSnapshot> change(PlanId to) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    _plan = to;
    return load();
  }
}
