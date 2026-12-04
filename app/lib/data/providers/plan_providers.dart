import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../fake/fake_plan_gateway.dart';
import '../plans/plans.dart';
import '../repositories/plan_gateway.dart';
import 'reminder_providers.dart' show releaseModeProvider;

final planGatewayProvider = Provider<PlanGateway?>((ref) => ref.watch(releaseModeProvider) ? null : FakePlanGateway());

class PlanNotifier extends AsyncNotifier<PlanSnapshot> {
  @override
  Future<PlanSnapshot> build() => throw UnimplementedError();

  Future<void> change(PlanId to) => throw UnimplementedError();
}

final planProvider = AsyncNotifierProvider<PlanNotifier, PlanSnapshot>(PlanNotifier.new, retry: (_, _) => null);
