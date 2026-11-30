import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/features/auth/intro_page.dart';
import 'package:best_note/features/auth/session_expired_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

Widget host(Widget home, {required bool reduce}) => ProviderScope(
      child: MaterialApp(
        theme: buildTheme(Brightness.light),
        builder: (context, c) => MediaQuery(data: MediaQuery.of(context).copyWith(disableAnimations: reduce), child: c!),
        home: home,
      ),
    );

void main() {
  group('màn hình thật theo giảm chuyển động', () {
    testWidgets('Intro: bình thường trượt sang trang 2 mất thời gian; giảm chuyển động thì sang ngay', (tester) async {
      await tester.pumpWidget(host(const IntroPage(), reduce: false));
      await tester.tap(find.text('Tiếp'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(tester.hasRunningAnimations, isTrue);
      await tester.pumpAndSettle();
      expect(find.text('Lịch và ghi chú đi liền nhau'), findsOneWidget);
    });

    testWidgets('Intro với giảm chuyển động: hoàn tất ngay, không còn animation chạy', (tester) async {
      await tester.pumpWidget(host(const IntroPage(), reduce: true));
      await tester.tap(find.text('Tiếp'));
      await tester.pump();
      await tester.pump();
      expect(find.text('Lịch và ghi chú đi liền nhau'), findsOneWidget);
      expect(tester.hasRunningAnimations, isFalse);
    });

    double arc(WidgetTester tester) => tester.widget<CircularProgressIndicator>(find.byType(CircularProgressIndicator)).value!;

    testWidgets('Hết phiên: vòng đếm ngược chạy 2 giây bình thường', (tester) async {
      await tester.pumpWidget(host(const SessionExpiredPage(), reduce: false));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump(const Duration(milliseconds: 600));
      expect(arc(tester), inExclusiveRange(0, 1));
      await tester.pump(const Duration(seconds: 3));
    });

    testWidgets('Hết phiên với giảm chuyển động: vòng về 0 ngay khi bắt đầu', (tester) async {
      await tester.pumpWidget(host(const SessionExpiredPage(), reduce: true));
      await tester.pump(const Duration(milliseconds: 150));
      await tester.pump(const Duration(milliseconds: 16));
      expect(arc(tester), 0);
      await tester.pump(const Duration(seconds: 3));
    });
  });
}
