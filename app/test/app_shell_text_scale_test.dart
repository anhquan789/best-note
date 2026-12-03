import 'package:best_note/core/router/app_shell.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'support/test_fonts.dart';

/// Thanh tab đáy phải co giãn theo cỡ chữ (85–200%): không tràn, mỗi mục vẫn cao ≥ 44dp và nhãn không bị cắt.
void main() {
  setUpAll(loadTestFonts);

  for (final scale in [0.85, 1.0, 1.3, 2.0]) {
    for (final dark in [false, true]) {
      testWidgets('thanh tab đáy ở ${(scale * 100).round()}% ${dark ? 'tối' : 'sáng'} không tràn, mục ≥ 44dp', (tester) async {
        await tester.binding.setSurfaceSize(const Size(402, 874));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        final router = GoRouter(routes: [
          StatefulShellRoute.indexedStack(
            builder: (_, _, shell) => AppShell(shell: shell),
            branches: [
              for (final n in ['notes', 'calendar', 'settings'])
                StatefulShellBranch(routes: [GoRoute(path: '/$n', builder: (_, _) => Scaffold(body: Text('trang $n')))]),
            ],
          ),
        ], initialLocation: '/notes');
        addTearDown(router.dispose);
        await tester.pumpWidget(ProviderScope(
          child: MaterialApp.router(
            theme: buildTheme(dark ? Brightness.dark : Brightness.light),
            routerConfig: router,
            builder: (context, child) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)), child: child!),
          ),
        ));
        await tester.pump(const Duration(milliseconds: 400));
        expect(tester.takeException(), isNull);
        for (final label in ['Ghi chú', 'Lịch', 'Cài đặt']) {
          final box = tester.getRect(find.text(label));
          expect(box.bottom, lessThanOrEqualTo(874), reason: '$label nằm trong màn hình');
          final itemBox = tester.getSize(find.ancestor(of: find.text(label), matching: find.byType(GestureDetector)).first);
          expect(itemBox.height, greaterThanOrEqualTo(44), reason: label);
        }
      });
    }
  }
}
