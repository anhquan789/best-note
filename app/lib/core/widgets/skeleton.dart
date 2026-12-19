import 'package:flutter/material.dart';

import '../theme/tokens.dart';
import 'app_widgets.dart';
import '../../l10n/l10n.dart';

/// Khung xương khi đang tải (`.skel`): 3 dòng ghi chú, kèm dòng giải thích.
class NotesSkeleton extends StatelessWidget {
  const NotesSkeleton({super.key, this.caption});

  /// Dòng chú thích dưới khung xương; mở app lần đầu thì không có dữ liệu đã lưu nên đổi chữ.
  /// Chú thích dưới khung xương; không truyền thì dùng câu mặc định theo ngôn ngữ.
  final String? caption;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    Widget bar(double f, double h) => FractionallySizedBox(
          widthFactor: f,
          alignment: Alignment.centerLeft,
          child: Container(height: h, decoration: BoxDecoration(color: t.surface3, borderRadius: BorderRadius.circular(AppTokens.d6))),
        );
    Widget row(double a, double b) => Padding(
          padding: const EdgeInsets.all(AppTokens.s4),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [bar(a, 16), const SizedBox(height: AppTokens.s2), bar(b, 12)]),
        );
    return Semantics(
      container: true,
      label: context.l10n.skeletonLoadingNotes,
      child: Column(children: [
        Container(
          margin: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s2, AppTokens.s4, 0),
          decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line)),
          child: Column(children: [
            row(.6, .9),
            Divider(height: 1, color: t.line),
            row(.45, .8),
            Divider(height: 1, color: t.line),
            row(.7, .6),
          ]),
        ),
        const SizedBox(height: AppTokens.s4),
        Text(caption ?? context.l10n.skeletonCaption, textAlign: TextAlign.center, style: ts(t.ink3, AppTokens.tXs)),
      ]),
    );
  }
}
