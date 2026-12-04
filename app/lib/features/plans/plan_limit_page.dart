import 'package:flutter/material.dart';

import '../../data/plans/plans.dart';

/// SCR-PLAN-LIMIT — chạm giới hạn gói. Chưa cài đặt.
class PlanLimitPage extends StatelessWidget {
  const PlanLimitPage({super.key, required this.kind, this.overflow = 0});
  final LimitKind kind;
  final int overflow;
  @override
  Widget build(BuildContext context) => const SizedBox();
}
