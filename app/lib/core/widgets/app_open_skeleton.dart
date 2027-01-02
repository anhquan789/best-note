import 'dart:async';

import 'package:flutter/material.dart';

import '../../data/sync/connectivity_states.dart';
import '../theme/tokens.dart';
import 'app_widgets.dart';
import 'load_phase.dart';
import 'skeleton.dart';
import '../../l10n/l10n.dart';

/// SCR-SYNC-LOADING — khung chờ khi mở app. Chỉ dùng cho [LoadPhase.firstLaunch] (chưa có dữ liệu trên máy): khung xương, và nếu chờ lâu hơn [explainAfter]
/// thì thêm lời giải thích "Lần đầu mở…". Khi đã có dữ liệu đã lưu thì KHÔNG dùng khung này: dữ liệu hiện ngay, mạng cập nhật sau.
class AppOpenSkeleton extends StatefulWidget {
  const AppOpenSkeleton({super.key, this.explainAfter = const Duration(milliseconds: 1200), this.phase = LoadPhase.firstLaunch});
  final Duration explainAfter;

  /// Pha tải thật (xem `loadPhase`): quyết định dòng chú thích dưới khung xương.
  final LoadPhase phase;

  @override
  State<AppOpenSkeleton> createState() => _AppOpenSkeletonState();
}

class _AppOpenSkeletonState extends State<AppOpenSkeleton> {
  Timer? _timer;
  bool _slow = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer(widget.explainAfter, () {
      if (mounted) setState(() => _slow = true);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(children: [
        NotesSkeleton(caption: loadPhaseText(context.l10n, widget.phase)),
        if (_slow) Padding(padding: EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s2, AppTokens.s4, 0), child: NoteBox(key: Key('first-launch-note'), icon: 'cloud_sync', tone: NoteTone.info, text: '${context.l10n.connectivityFirstLaunchTitle}. ${context.l10n.connectivityFirstLaunchText}')),
      ]);
}
