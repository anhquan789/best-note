import '../plans/plans.dart';

/// Ảnh chụp gói của không gian: gói hiện tại, mức dùng và lúc tải (để hiện "đã tải lúc … có thể chưa mới" khi ngoại tuyến).
class PlanSnapshot {
  const PlanSnapshot({required this.plan, required this.usage, required this.fetchedAtUtc});
  final PlanId plan;
  final PlanUsage usage;
  final DateTime fetchedAtUtc;

  PlanSnapshot copyWith({PlanId? plan}) => PlanSnapshot(plan: plan ?? this.plan, usage: usage, fetchedAtUtc: fetchedAtUtc);
}

enum PlanError { unavailable, forbidden, needsNetwork, failed }

class PlanException implements Exception {
  const PlanException(this.error);
  final PlanError error;
  @override
  String toString() => 'PlanException($error)';
}

/// Cổng gói. M4: bản thật đọc từ Firestore/máy chủ và mua qua cửa hàng (App Store/Google Play); chưa có thanh toán nên release không có cổng.
abstract class PlanGateway {
  Future<PlanSnapshot> load();

  /// Nâng/đổi gói. Quyền (chỉ Chủ sở hữu) PHẢI do máy chủ thực thi; kiểm ở notifier chỉ để báo lỗi sớm.
  Future<PlanSnapshot> change(PlanId to);
}
