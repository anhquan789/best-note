import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/widgets/state_block.dart';
import 'package:best_note/data/fake/fake_notes_repository.dart';
import 'package:best_note/data/providers/notes_providers.dart';
import 'package:best_note/features/search/search_page.dart';
import 'package:best_note/features/search/search_providers.dart';
import 'package:best_note/core/router/guards.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/golden_comparator.dart';
import '../support/test_fonts.dart';

class _SeededRecents extends RecentSearchesNotifier {
  @override
  List<String> build() => const ['hop nhom', '会議', 'ke hoach'];
}

class _Offline extends OfflineNotifier {
  _Offline(this.v);
  final bool v;
  @override
  bool build() => v;
}

Future<void> pump(
  WidgetTester tester, {
  FakeNotesScenario scenario = FakeNotesScenario.normal,
  bool offline = false,
  bool noAccess = false,
  bool dark = false,
  double scale = 1,
}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(ProviderScope(
    key: UniqueKey(),
    overrides: [
      notesRepositoryProvider.overrideWithValue(FakeNotesRepository(scenario)),
      offlineProvider.overrideWith(() => _Offline(offline)),
      recentSearchesProvider.overrideWith(_SeededRecents.new),
    ],
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildTheme(dark ? Brightness.dark : Brightness.light),
      builder: (context, c) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)), child: c!),
      home: Scaffold(body: SearchPage(noAccess: noAccess)),
    ),
  ));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump();
  // Thư mục (foldersProvider) chỉ bắt đầu tải sau khi ghi chú tải xong.
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump();
}

Future<void> type(WidgetTester tester, String q) async {
  await tester.enterText(find.byType(TextField), q);
  await tester.pump();
}

void main() {
  setUpAll(() async {
    await loadTestFonts();
    useTolerantGoldenComparator();
  });

  const cases = <String, ({FakeNotesScenario s, bool offline, bool noAccess, String q})>{
    'default': (s: FakeNotesScenario.normal, offline: false, noAccess: false, q: ''),
    'results': (s: FakeNotesScenario.normal, offline: false, noAccess: false, q: 'hop'),
    'no-results': (s: FakeNotesScenario.normal, offline: false, noAccess: false, q: 'zzzz'),
    'offline': (s: FakeNotesScenario.normal, offline: true, noAccess: false, q: 'hop'),
    'loading': (s: FakeNotesScenario.loading, offline: false, noAccess: false, q: ''),
    'error': (s: FakeNotesScenario.error, offline: false, noAccess: false, q: ''),
    'noaccess': (s: FakeNotesScenario.normal, offline: false, noAccess: true, q: ''),
  };

  for (final e in cases.entries) {
    for (final dark in [false, true]) {
      testWidgets('golden search ${e.key} ${dark ? 'dark' : 'light'}', (tester) async {
        await pump(tester, scenario: e.value.s, offline: e.value.offline, noAccess: e.value.noAccess, dark: dark);
        if (e.value.q.isNotEmpty) await type(tester, e.value.q);
        await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/search_${e.key}_${dark ? 'dark' : 'light'}.png'));
      });
    }
    testWidgets('search ${e.key} ở 200% không tràn', (tester) async {
      await pump(tester, scenario: e.value.s, offline: e.value.offline, noAccess: e.value.noAccess, scale: 2);
      if (e.value.q.isNotEmpty) await type(tester, e.value.q);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('gõ không dấu ra kết quả có dấu, kèm nhãn "đã bỏ dấu" và số kết quả', (tester) async {
    await pump(tester);
    await type(tester, 'hop');
    expect(find.textContaining('KẾT QUẢ'), findsOneWidget);
    expect(find.textContaining('đã bỏ dấu'), findsWidgets);
  });

  testWidgets('không có kết quả: hiện từ khóa người dùng gõ', (tester) async {
    await pump(tester);
    await type(tester, 'zzzz');
    expect(find.text('Không có kết quả cho “zzzz”'), findsOneWidget);
  });

  testWidgets('xóa từ khóa đưa về danh sách đầy đủ và tìm gần đây', (tester) async {
    await pump(tester);
    expect(find.text('TÌM GẦN ĐÂY'), findsOneWidget);
    await type(tester, 'hop');
    expect(find.text('TÌM GẦN ĐÂY'), findsNothing);
    await tester.tap(find.bySemanticsLabel('Xóa từ khóa'));
    await tester.pump();
    expect(find.text('TÌM GẦN ĐÂY'), findsOneWidget);
  });

  testWidgets('chọn từ khóa gần đây điền vào ô tìm', (tester) async {
    await pump(tester);
    await tester.tap(find.text('ke hoach'));
    await tester.pump();
    expect(find.widgetWithText(TextField, 'ke hoach'), findsOneWidget);
  });

  testWidgets('lọc theo thẻ: chỉ còn ghi chú có thẻ đó', (tester) async {
    await pump(tester);
    await tester.ensureVisible(find.text('#retro'));
    await tester.pump();
    await tester.tap(find.text('#retro'));
    await tester.pump();
    expect(find.text('Retro sprint 12'), findsOneWidget);
    expect(find.text('Họp kế hoạch quý 4'), findsNothing);
  });

  testWidgets('đang tải và lỗi không hiện tab; lỗi có thử lại', (tester) async {
    await pump(tester, scenario: FakeNotesScenario.loading);
    expect(find.text('Sự kiện'), findsNothing);
    await pump(tester, scenario: FakeNotesScenario.error);
    expect(find.text('Chưa tìm được lúc này'), findsOneWidget);
    expect(find.text('Thử lại'), findsOneWidget);
  });

  testWidgets('tab Sự kiện chưa gõ: gợi ý tìm sự kiện (Q118, thay cho "chờ tab Lịch")', (tester) async {
    await pump(tester);
    await tester.tap(find.text('Sự kiện'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Tìm sự kiện'), findsOneWidget);
    expect(find.text('Chưa tìm được sự kiện'), findsNothing);
  });

  testWidgets('vùng chạm các nút ≥ 44dp ở mọi trạng thái', (tester) async {
    final handle = tester.ensureSemantics();
    for (final e in cases.entries) {
      await pump(tester, scenario: e.value.s, offline: e.value.offline, noAccess: e.value.noAccess);
      if (e.value.q.isNotEmpty) await type(tester, e.value.q);
      final buttons = tester.semantics.simulatedAccessibilityTraversal().where((n) => n.flagsCollection.isButton).toList();
      expect(buttons, isNotEmpty, reason: e.key);
      for (final n in buttons) {
        final clipped = n.rect.bottom >= 874 - 0.5 || n.rect.top <= 0.5;
        if (clipped) continue;
        expect(n.rect.height, greaterThanOrEqualTo(44), reason: '${e.key}: ${n.label}');
      }
    }
    handle.dispose();
  });

  test('tìm gần đây mặc định rỗng và bị xóa khi đăng xuất', () {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    expect(c.read(recentSearchesProvider), isEmpty);
    c.read(sessionProvider.notifier).signIn();
    c.read(recentSearchesProvider.notifier).add('hop');
    c.read(recentSearchesProvider.notifier).add('ke hoach');
    expect(c.read(recentSearchesProvider), ['ke hoach', 'hop']);
    c.read(sessionProvider.notifier).signOut();
    expect(c.read(recentSearchesProvider), isEmpty);
  });

  testWidgets('chưa có lịch sử tìm thì không hiện mục "Tìm gần đây"', (tester) async {
    await tester.binding.setSurfaceSize(const Size(402, 874));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(ProviderScope(
      overrides: [notesRepositoryProvider.overrideWithValue(const FakeNotesRepository())],
      child: MaterialApp(theme: buildTheme(Brightness.light), home: const Scaffold(body: SearchPage())),
    ));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('TÌM GẦN ĐÂY'), findsNothing);
  });

  for (final scale in [1.0, 2.0]) {
    for (final tab in ['Ghi chú', 'Sự kiện']) {
      testWidgets('không có kết quả ($tab, chữ ${scale}x): biểu tượng và chữ nằm giữa màn (Q246)', (tester) async {
        await pump(tester, scale: scale);
        await type(tester, 'zzzz');
        await tester.tap(find.text(tab));
        await tester.pump(const Duration(milliseconds: 600));
        await tester.pump(const Duration(milliseconds: 600));
        final block = find.byType(StateBlock);
        expect(block, findsOneWidget);
        for (final f in [find.descendant(of: block, matching: find.byType(ToneArt)), find.textContaining('zzzz').last, find.descendant(of: block, matching: find.byType(Text)).last]) {
          expect(tester.getCenter(f).dx, moreOrLessEquals(201, epsilon: 1));
        }
        expect(tester.takeException(), isNull);
      });
    }
  }

}
