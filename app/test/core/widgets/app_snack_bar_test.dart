import 'dart:io';

import 'package:best_note/core/router/guards.dart';
import 'package:best_note/core/widgets/app_snack_bar.dart';
import 'package:best_note/data/providers/app_lock_providers.dart';
import 'package:best_note/data/providers/workspace_admin_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Q297: thanh có nút ("Hoàn tác") phải tự tắt và không sống qua đổi không gian, đăng xuất hay khóa app (bấm lúc đó ghi nhầm chỗ).
class _Lock extends AppLockNotifier {
  @override
  AppLockState build() => const AppLockState(enabled: true);
  void lock() => state = const AppLockState(enabled: true, locked: true, obscure: true);
  void unlockNow() => state = const AppLockState(enabled: true);
}

/// Mọi `SnackBar(` trong [source] có tham số `action:` (đếm ngoặc để lấy đúng phần đối số).
List<String> snackBarsWithAction(String source) {
  final out = <String>[];
  for (final m in RegExp(r'(?<![A-Za-z0-9_])SnackBar\(').allMatches(source)) {
    var depth = 1, i = m.end;
    for (; i < source.length && depth > 0; i++) {
      if (source[i] == '(') depth++;
      if (source[i] == ')') depth--;
    }
    final body = source.substring(m.end, i);
    if (RegExp(r'(?<![A-Za-z0-9_])action:').hasMatch(body)) out.add(body);
  }
  return out;
}

void main() {
  late ProviderContainer c;
  var pressed = 0;

  Future<ScaffoldMessengerState> show(WidgetTester tester, {bool accessible = false}) async {
    pressed = 0;
    c = ProviderContainer(overrides: [appLockProvider.overrideWith(_Lock.new)]);
    addTearDown(c.dispose);
    final key = GlobalKey<ScaffoldMessengerState>();
    await tester.pumpWidget(UncontrolledProviderScope(
      container: c,
      child: MaterialApp(
        scaffoldMessengerKey: key,
        builder: (context, child) => MediaQuery(data: MediaQuery.of(context).copyWith(accessibleNavigation: accessible), child: child!),
        home: const Scaffold(body: SizedBox.expand()),
      ),
    ));
    return key.currentState!;
  }

  Future<void> showUndo(WidgetTester tester, ScaffoldMessengerState m) async {
    showAppSnackBar(m, 'Đã xóa', action: SnackBarAction(label: 'Hoàn tác', onPressed: () => pressed++));
    await tester.pumpAndSettle();
    expect(find.text('Đã xóa'), findsOneWidget);
  }

  testWidgets('thanh có nút tự tắt sau ít giây; nút vẫn bấm được trước đó', (tester) async {
    final m = await show(tester);
    await showUndo(tester, m);
    await tester.tap(find.text('Hoàn tác'));
    expect(pressed, 1);
    await tester.pumpAndSettle();
    await showUndo(tester, m);
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
    expect(find.text('Đã xóa'), findsNothing);
  });

  testWidgets('đang dùng trình đọc màn hình thì thanh ở lại để kịp bấm', (tester) async {
    final m = await show(tester, accessible: true);
    await showUndo(tester, m);
    await tester.pump(const Duration(seconds: 30));
    expect(find.text('Đã xóa'), findsOneWidget);
  });

  final changes = <String, void Function()>{
    'đổi không gian': () => c.read(currentWorkspaceIdProvider.notifier).set('khac'),
    'đăng xuất': () => c.read(sessionProvider.notifier).signOut(),
    'khóa app rồi mở lại': () {
      (c.read(appLockProvider.notifier) as _Lock).lock();
      (c.read(appLockProvider.notifier) as _Lock).unlockNow();
    },
  };
  for (final e in changes.entries) {
    for (final accessible in [false, true]) {
      testWidgets('${e.key} thì thanh bị gỡ${accessible ? ' (kể cả với trình đọc màn hình)' : ''}', (tester) async {
        final m = await show(tester, accessible: accessible);
        c.read(sessionProvider.notifier).signIn(uid: 'u1');
        await showUndo(tester, m);
        e.value();
        await tester.pumpAndSettle();
        expect(find.text('Đã xóa'), findsNothing);
      });
    }
  }

  testWidgets('chỉ gỡ thanh có nút: thông báo thường xếp sau vẫn hiện', (tester) async {
    final m = await show(tester);
    await showUndo(tester, m);
    showAppSnackBar(m, 'Bạn không còn ở không gian đó');
    c.read(currentWorkspaceIdProvider.notifier).set('khac');
    await tester.pumpAndSettle();
    expect(find.text('Đã xóa'), findsNothing);
    expect(find.text('Bạn không còn ở không gian đó'), findsOneWidget);
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
  });

  test('cấu trúc: không tạo SnackBar có nút ngoài hàm dùng chung', () {
    expect(snackBarsWithAction("x(SnackBar(content: Text(m), action: a)); SnackBarAction(label: 'b')"), hasLength(1), reason: 'bộ dò phải bắt được');
    final bad = [
      for (final f in Directory('lib').listSync(recursive: true).whereType<File>())
        if (f.path.endsWith('.dart') && !f.path.endsWith('core/widgets/app_snack_bar.dart') && snackBarsWithAction(f.readAsStringSync()).isNotEmpty) f.path,
    ];
    expect(bad, isEmpty);
  });
}
