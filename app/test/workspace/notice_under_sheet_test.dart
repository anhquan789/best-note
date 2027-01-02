import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/core/theme/app_motion.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/widgets/workspace_notice_host.dart';
import 'package:best_note/data/providers/reminder_failure_provider.dart';
import 'package:best_note/data/providers/reminder_tap_providers.dart';
import 'package:best_note/data/providers/workspace_guard_providers.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Q324: câu báo phát ra lúc một bảng hoặc hộp thoại đang mở vẫn phải thấy được; câu có thay đổi bị mất đứng tới khi người dùng tắt.
void main() {
  final vi = lookupAppLocalizations(const Locale('vi'));
  late ProviderContainer c;
  late BuildContext page, nested;

  Future<void> boot(WidgetTester tester) async {
    c = ProviderContainer();
    addTearDown(c.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: c,
      child: MaterialApp(
        theme: buildTheme(Brightness.light),
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => WorkspaceNoticeHost(child: child!),
        home: Builder(builder: (context) {
          page = context;
          // Navigator con như nhánh của thanh điều hướng.
          return Navigator(onGenerateRoute: (_) => MaterialPageRoute<void>(builder: (context) {
            nested = context;
            return const Scaffold(body: Text('HOME'));
          }));
        }),
      ),
    ));
  }

  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  }

  Widget sheet(BuildContext _) => const SizedBox(height: 700, child: Center(child: Text('SHEET')));

  final opens = <String, Future<void> Function()>{
    'bảng kéo lên': () => showModalBottomSheet<void>(context: page, isScrollControlled: true, useRootNavigator: true, builder: sheet),
    'hộp thoại': () => showDialog<void>(context: page, builder: (_) => const AlertDialog(content: Text('SHEET'))),
    'bảng ở navigator con': () => showModalBottomSheet<void>(context: nested, isScrollControlled: true, builder: sheet),
  };

  final messages = <String, (void Function(), String)>{
    'mất quyền': (() => c.read(workspaceNoticeProvider.notifier).set('Studio'), vi.wsLostNotice('Studio')),
    'mất ở nơi khác': (() => c.read(lostUnsentElsewhereProvider.notifier).set(2), vi.wsLostUnsentElsewhere(2)),
    'không lưu được tùy chọn': (() => c.read(prefsFailureProvider.notifier).report(), vi.prefsSaveFailed),
    'không đặt được lời nhắc': (() => c.read(reminderFailureProvider.notifier).set(true), vi.reminderScheduleFailed),
    'chạm lời nhắc': (() => c.read(reminderTapNoticeProvider.notifier).raise(ReminderTapNotice.gone), vi.reminderWorkspaceGone),
  };

  for (final o in opens.entries) {
    testWidgets('${o.key} đang mở: mọi câu đều thấy được và có trong cây ngữ nghĩa', (tester) async {
      final semantics = tester.ensureSemantics();
      await boot(tester);
      o.value();
      await settle(tester);
      for (final m in messages.entries) {
        m.value.$1();
        await settle(tester);
        expect(find.text(m.value.$2).hitTestable(), findsOneWidget, reason: m.key);
        expect(find.semantics.byLabel(m.value.$2), findsOne, reason: m.key);
        await tester.tap(find.text(m.value.$2));
        await settle(tester);
      }
      semantics.dispose();
    });
  }

  Future<void> loseInSheet(WidgetTester tester) async {
    await boot(tester);
    opens['bảng kéo lên']!();
    await settle(tester);
    c.read(lostUnsentElsewhereProvider.notifier).set(2);
    await settle(tester);
  }

  testWidgets('câu mất thay đổi đứng tới khi chạm tắt, câu khác đến sau không đè mất', (tester) async {
    await loseInSheet(tester);
    c.read(prefsFailureProvider.notifier).report();
    await settle(tester);
    expect(find.text(vi.wsLostUnsentElsewhere(2)).hitTestable(), findsOneWidget);
    expect(find.text(vi.prefsSaveFailed).hitTestable(), findsOneWidget);
    await tester.pump(AppMotion.toast * 3);
    await settle(tester);
    expect(find.text(vi.prefsSaveFailed), findsNothing);
    expect(find.text(vi.wsLostUnsentElsewhere(2)).hitTestable(), findsOneWidget);
    await tester.tap(find.text(vi.wsLostUnsentElsewhere(2)));
    await settle(tester);
    expect(find.text(vi.wsLostUnsentElsewhere(2)), findsNothing);
  });

  testWidgets('không có gì đang mở: câu mất thay đổi vẫn còn sau lâu và sau khi màn khác tắt SnackBar, bấm đóng mới mất', (tester) async {
    await boot(tester);
    c.read(lostUnsentElsewhereProvider.notifier).set(2);
    await settle(tester);
    await tester.pump(const Duration(minutes: 1));
    ScaffoldMessenger.of(page).hideCurrentSnackBar();
    await settle(tester);
    await settle(tester);
    expect(find.text(vi.wsLostUnsentElsewhere(2)), findsOneWidget);
    // Câu của màn khác (nhất là "Hoàn tác") vẫn hiện ngay, không phải xếp hàng sau câu đang đứng.
    ScaffoldMessenger.of(page).showSnackBar(const SnackBar(content: Text('CÂU KHÁC')));
    await settle(tester);
    expect(find.text('CÂU KHÁC').hitTestable(), findsOneWidget);
    expect(find.text(vi.wsLostUnsentElsewhere(2)).hitTestable(), findsOneWidget);
    await tester.tap(find.text(vi.wsLostUnsentElsewhere(2)));
    await settle(tester);
    await settle(tester);
    expect(find.text(vi.wsLostUnsentElsewhere(2)), findsNothing);
  });

  testWidgets('câu thường tự tắt thì câu đang đứng giữ nguyên, trình đọc không phải nghe lại', (tester) async {
    await loseInSheet(tester);
    c.read(prefsFailureProvider.notifier).report();
    await settle(tester);
    final before = tester.element(find.text(vi.wsLostUnsentElsewhere(2)));
    await tester.pump(AppMotion.toast * 2);
    await settle(tester);
    expect(find.text(vi.prefsSaveFailed), findsNothing);
    expect(tester.element(find.text(vi.wsLostUnsentElsewhere(2))), same(before));
    await tester.tap(find.text(vi.wsLostUnsentElsewhere(2)));
    await settle(tester);
  });

  testWidgets('không có gì đang mở: câu thường là SnackBar tự tắt như cũ', (tester) async {
    await boot(tester);
    c.read(workspaceNoticeProvider.notifier).set('Studio');
    await settle(tester);
    expect(find.byType(SnackBar), findsOneWidget);
    await tester.pump(const Duration(seconds: 6));
    await settle(tester);
    expect(find.byType(SnackBar), findsNothing);
  });
}
