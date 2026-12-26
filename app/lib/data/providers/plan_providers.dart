import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/state/app_state.dart';
import '../fake/fake_plan_gateway.dart';
import '../plans/plans.dart';
import '../repositories/plan_gateway.dart';
import 'reminder_providers.dart' show releaseModeProvider;

/// Release chưa có thanh toán/cổng thật (TODO(chờ chủ dự án): nối máy chủ) nên null → giao diện báo "chưa khả dụng".
final planGatewayProvider = Provider<PlanGateway?>((ref) => ref.watch(releaseModeProvider) ? null : FakePlanGateway());

/// Gói và mức dùng của không gian đang mở. Đổi gói: chỉ Chủ sở hữu, cần mạng; lỗi thì giữ nguyên gói cũ (không lạc quan vì liên quan thanh toán).
class PlanNotifier extends AsyncNotifier<PlanSnapshot> {
  @override
  Future<PlanSnapshot> build() async {
    final g = ref.watch(planGatewayProvider);
    if (g == null) throw const PlanException(PlanError.unavailable);
    try {
      return await g.load();
    } on PlanException {
      rethrow;
    } catch (_) {
      throw const PlanException(PlanError.failed);
    }
  }

  Future<void> change(PlanId to) async {
    final g = ref.read(planGatewayProvider);
    if (g == null) throw const PlanException(PlanError.unavailable);
    if (!canManagePlan(ref.read(currentRoleProvider))) throw const PlanException(PlanError.forbidden);
    if (ref.read(offlineProvider)) throw const PlanException(PlanError.needsNetwork);
    await future;
    try {
      state = AsyncData(await g.change(to));
    } on PlanException {
      rethrow;
    } catch (_) {
      throw const PlanException(PlanError.failed);
    }
  }
}

final planProvider = AsyncNotifierProvider<PlanNotifier, PlanSnapshot>(PlanNotifier.new, retry: (_, _) => null);
