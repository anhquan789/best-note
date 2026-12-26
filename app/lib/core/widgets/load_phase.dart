import 'package:flutter/material.dart';
import '../theme/tokens.dart';

import '../../data/sync/connectivity_states.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/l10n.dart';

/// Chữ nói pha tải hiện tại (SCR-SYNC-LOADING). Pha lỗi không có chữ vì khối lỗi tự nói.
String? loadPhaseText(AppLocalizations l, LoadPhase p) => switch (p) {
      LoadPhase.firstLaunch => l.connectivityFirstLaunchCaption,
      LoadPhase.cachedUpdating => l.loadPhaseUpdating,
      LoadPhase.cachedOffline => l.loadPhaseCachedOffline,
      LoadPhase.ready => l.loadPhaseDone,
      LoadPhase.error => null,
    };

/// Vùng thông báo (liveRegion) không nhìn thấy: khi pha đổi, trình đọc màn hình đọc chữ của pha mới
/// ("đang tải lần đầu" → "đã tải xong"). Pha lỗi không dựng gì.
class LoadPhaseAnnouncer extends StatelessWidget {
  const LoadPhaseAnnouncer({super.key, required this.phase});
  final LoadPhase phase;

  @override
  Widget build(BuildContext context) {
    final text = loadPhaseText(context.l10n, phase);
    if (text == null) return const SizedBox.shrink();
    return Semantics(key: const Key('load-phase-announcer'), liveRegion: true, label: text, child: const SizedBox(width: AppTokens.dPx, height: AppTokens.dPx));
  }
}
