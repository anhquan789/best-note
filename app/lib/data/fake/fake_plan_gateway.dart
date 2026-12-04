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
  Future<PlanSnapshot> load() => throw UnimplementedError();

  @override
  Future<PlanSnapshot> change(PlanId to) => throw UnimplementedError();
}
