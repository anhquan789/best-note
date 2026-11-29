import 'package:flutter/material.dart';

import '../theme/tokens.dart';
import 'app_widgets.dart';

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
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [bar(a, 16), const SizedBox(height: 8), bar(b, 12)]),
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
