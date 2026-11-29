import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_widgets.dart';

/// Banner ngoại tuyến (`.banner.warn.offline-banner`) kèm nút "Chi tiết" cao ≥ 44.
class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key, required this.onDetails});
  final VoidCallback onDetails;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      padding: const EdgeInsets.only(left: 16),
      decoration: BoxDecoration(color: t.warnSoft, borderRadius: BorderRadius.circular(AppTokens.rMd)),
      child: Row(children: [
        AppIcon.sm('cloud_off', color: t.warn),
        const SizedBox(width: 8),
        Expanded(child: Text('Ngoại tuyến — thay đổi sẽ đồng bộ khi có mạng', style: ts(t.warn, 14, w: FontWeight.w600, h: 1.4))),
        Semantics(
          button: true,
          label: 'Chi tiết',
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onDetails,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
              child: Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Center(child: Text('Chi tiết', style: ts(t.warn, 14, w: FontWeight.w800)))),
            ),
          ),
        ),
      ]),
    );
  }
}

/// Khung xương khi đang tải (`.skel`): 3 dòng ghi chú, kèm dòng giải thích.
class NotesSkeleton extends StatelessWidget {
  const NotesSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    Widget bar(double f, double h) => FractionallySizedBox(
          widthFactor: f,
          alignment: Alignment.centerLeft,
          child: Container(height: h, decoration: BoxDecoration(color: t.surface3, borderRadius: BorderRadius.circular(6))),
        );
    Widget row(double a, double b) => Padding(
          padding: const EdgeInsets.all(16),
          child: Column(children: [bar(a, 16), const SizedBox(height: 8), bar(b, 12)]),
        );
    return Semantics(
      container: true,
      label: 'Đang tải ghi chú',
      child: Column(children: [
        Container(
          margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line)),
          child: Column(children: [
            row(.6, .9),
            Divider(height: 1, color: t.line),
            row(.45, .8),
            Divider(height: 1, color: t.line),
            row(.7, .6),
          ]),
        ),
        const SizedBox(height: 16),
        Text('Đang hiện dữ liệu đã lưu trên máy…', textAlign: TextAlign.center, style: ts(t.ink3, 12)),
      ]),
    );
  }
}
