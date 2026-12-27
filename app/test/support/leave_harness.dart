import 'dart:async';

import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

/// Khung dùng chung cho Q343: kho giả bị giữ lại, người dùng rời màn (và có thể mở lại), rồi kho mới trả lời.
final vi = lookupAppLocalizations(const Locale('vi'));

/// Cổng của một test: lần ghi ĐẦU TIÊN chờ cổng rồi xong hoặc ném; các lần sau chạy ngay (là thao tác của màn mở lại).
class Gate {
  final _gate = Completer<void>();
  var fail = false;
  var held = 0, done = 0;

  Future<void> pass([Object Function()? error]) async {
    if (held++ == 0) {
      await _gate.future;
      if (fail) throw (error ?? () => StateError('hỏng'))();
    }
    done++;
  }

  bool get waiting => held > 0 && !_gate.isCompleted;
}

class Owner extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

Future<void> wait(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 300));
  }
}

/// Mở [page] đè lên trang nhà.
/// [owner] false khi test tự đặt vai trò trong [overrides].
Future<GoRouter> openPage(WidgetTester tester, Widget Function(BuildContext) page, [List<Override> overrides = const [], bool owner = true]) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final router = GoRouter(initialLocation: '/home', routes: [
    GoRoute(path: '/home', builder: (_, _) => const Scaffold(body: Text('HOME'))),
    GoRoute(path: '/page', builder: (c, _) => Scaffold(body: page(c))),
  ]);
  addTearDown(router.dispose);
  await tester.pumpWidget(ProviderScope(
    overrides: [if (owner) currentRoleProvider.overrideWith(Owner.new), ...overrides],
    child: MaterialApp.router(theme: buildTheme(Brightness.light), routerConfig: router),
  ));
  router.push('/page');
  await wait(tester);
  return router;
}

/// Trang chỉ có nút mở bảng trượt [open].
/// [watch] là những gì trang nền đang xem trong app thật (lịch, việc...), để thao tác ghi có dữ liệu đã nạp.
Widget opener(void Function(BuildContext, WidgetRef) open, {void Function(WidgetRef)? watch}) => Consumer(builder: (context, ref, _) {
      watch?.call(ref);
      return Center(child: TextButton(onPressed: () => open(context, ref), child: const Text('MỞ')));
    });

Future<void> press(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.pump();
  await tester.tap(f);
  await wait(tester);
}

Future<void> leave(WidgetTester tester, GoRouter router) async {
  router.go('/home');
  await wait(tester);
  expect(find.text('HOME'), findsOneWidget);
}

Future<void> reopen(WidgetTester tester, GoRouter router) async {
  router.push('/page');
  await wait(tester);
}

/// Cho lần ghi bị giữ chạy tiếp; không được có lỗi ngầm.
Future<void> release(WidgetTester tester, Gate gate, {bool fail = false}) async {
  expect(gate.waiting, isTrue, reason: 'thao tác ghi phải đã chạy tới kho và đang chờ');
  gate.fail = fail;
  gate._gate.complete();
  await wait(tester);
  expect(tester.takeException(), isNull);
}
