import 'package:best_note/core/router/guards.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/recent_notes_providers.dart';
import 'package:best_note/data/providers/workspace_admin_providers.dart';
import 'package:best_note/features/editor/editor_page.dart';
import 'package:best_note/features/notes/pinned_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/test_fonts.dart';

/// Q253: dải "Mở gần đây" là những ghi chú đã thật sự mở.
class _Ws extends CurrentWorkspaceIdNotifier {
  _Ws(this.id);
  final String id;
  @override
  String build() => id;
}

/// Một lần chạy app: kho tùy chọn giữ nguyên giữa các lần gọi trong cùng test.
Future<(ProviderContainer, GoRouter)> _app(WidgetTester tester, {String ws = 'w1', String uid = 'u1'}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final prefs = await SharedPreferences.getInstance();
  final c = ProviderContainer(overrides: [
    sharedPreferencesProvider.overrideWithValue(prefs),
    currentWorkspaceIdProvider.overrideWith(() => _Ws(ws)),
    currentUserIdProvider.overrideWithValue(uid),
  ]);
  addTearDown(c.dispose);
  final router = GoRouter(routes: [
    GoRoute(path: '/', builder: (_, _) => const PinnedPage()),
    GoRoute(path: '/notes/edit/:id', builder: (_, s) => Scaffold(body: EditorRoute(noteId: s.pathParameters['id']!))),
  ]);
  addTearDown(router.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(key: UniqueKey(), container: c, child: MaterialApp.router(theme: buildTheme(Brightness.light), routerConfig: router)));
  await _settle(tester);
  return (c, router);
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 400));
  }
}

Future<void> _openAndBack(WidgetTester tester, GoRouter router, String id) async {
  router.push('/notes/edit/$id');
  await _settle(tester);
  router.pop();
  await _settle(tester);
}

/// Thứ tự thẻ trong dải "Mở gần đây", trái sang phải.
List<String> _strip(WidgetTester tester) {
  final cards = find.byWidgetPredicate((w) => w.key is ValueKey<String> && (w.key! as ValueKey<String>).value.startsWith('rec-')).evaluate().toList();
  cards.sort((a, b) => tester.getTopLeft(find.byKey(a.widget.key!)).dx.compareTo(tester.getTopLeft(find.byKey(b.widget.key!)).dx));
  return [for (final e in cards) (e.widget.key! as ValueKey<String>).value.substring(4)];
}

Future<void> _close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 5));
}

void main() {
  setUpAll(loadTestFonts);
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('chưa mở ghi chú nào thì không có dải', (tester) async {
    await _app(tester);
    expect(find.text('Mở gần đây'), findsNothing);
    expect(_strip(tester), isEmpty);
    await _close(tester);
  });

  testWidgets('mở ghi chú nào thì ghi chú đó lên đầu dải; nhớ qua lần mở app sau', (tester) async {
    final (_, router) = await _app(tester);
    await _openAndBack(tester, router, 'n3');
    expect(find.text('Mở gần đây'), findsOneWidget);
    await _openAndBack(tester, router, 'n1');
    expect(_strip(tester), ['n1', 'n3']);
    await _openAndBack(tester, router, 'n3');
    expect(_strip(tester), ['n3', 'n1']);
    await _close(tester);
    await _app(tester);
    expect(_strip(tester), ['n3', 'n1']);
    await _close(tester);
  });

  testWidgets('riêng từng không gian và tài khoản', (tester) async {
    final (_, router) = await _app(tester);
    await _openAndBack(tester, router, 'n2');
    await _close(tester);
    await _app(tester, ws: 'w2');
    expect(_strip(tester), isEmpty);
    await _close(tester);
    await _app(tester, uid: 'u2');
    expect(_strip(tester), isEmpty);
    await _close(tester);
    await _app(tester);
    expect(_strip(tester), ['n2']);
    await _close(tester);
  });

  testWidgets('ghi chú không còn trong danh sách (đã xóa, mất quyền) thì không hiện; nhiều nhất 5 thẻ', (tester) async {
    final (c, _) = await _app(tester);
    final recent = c.read(recentNotesProvider.notifier);
    for (final id in ['n1', 'n2', 'n3', 'n4', 'n5', 'n6', 'da-xoa']) {
      recent.opened(id);
    }
    await _settle(tester);
    expect(_strip(tester), ['n6', 'n5', 'n4', 'n3', 'n2']);
    await _close(tester);
  });

  testWidgets('đăng xuất thì xóa, kể cả khi màn Ghim chưa mở trong lần chạy đó', (tester) async {
    final (c, router) = await _app(tester);
    await _openAndBack(tester, router, 'n1');
    await _close(tester);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getKeys().where((k) => k.startsWith('pref.recentNotes.')), isNotEmpty);
    final fresh = ProviderContainer(overrides: [sharedPreferencesProvider.overrideWithValue(prefs)]);
    addTearDown(fresh.dispose);
    fresh.listen(recentNotesCleanupProvider, (_, _) {});
    fresh.read(sessionProvider.notifier).signIn();
    fresh.read(sessionProvider.notifier).signOut();
    await tester.pump();
    expect(prefs.getKeys().where((k) => k.startsWith('pref.recentNotes.')), isEmpty);
    expect(c, isNotNull);
  });
}
