import 'package:best_note/core/router/guards.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/fake/fake_notes_repository.dart';
import 'package:best_note/data/providers/notes_providers.dart';
import 'package:best_note/features/search/search_page.dart';
import 'package:best_note/features/search/search_providers.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/test_fonts.dart';

class _SignedIn extends SessionNotifier {
  @override
  SessionState build() => const SessionState(signedIn: true, consented: true, workspaceChosen: true);
}

Future<ProviderContainer> pump(WidgetTester tester, {List<String> recents = const [], bool dark = false, double scale = 1, String lang = 'vi'}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  SharedPreferences.setMockInitialValues({if (recents.isNotEmpty) 'pref.recentSearches': recents});
  final sp = await SharedPreferences.getInstance();
  late ProviderContainer c;
  await tester.pumpWidget(ProviderScope(
    key: UniqueKey(),
    overrides: [
      sharedPreferencesProvider.overrideWithValue(sp),
      sessionProvider.overrideWith(_SignedIn.new),
      notesRepositoryProvider.overrideWithValue(FakeNotesRepository()),
    ],
    child: Builder(builder: (context) {
      c = ProviderScope.containerOf(context);
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildTheme(dark ? Brightness.dark : Brightness.light),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale(lang),
        builder: (context, w) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale), disableAnimations: true), child: w!),
        home: const Scaffold(body: SearchPage()),
      );
    }),
  ));
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 400));
  }
  return c;
}

Future<void> type(WidgetTester tester, String q) async {
  await tester.enterText(find.byType(TextField), q);
  await tester.pump();
}

/// Q119: màn tìm kiếm khi chưa gõ theo prototype `srch-home.html`: Gần đây (xóa từng mục), Thử ngay (4 thẻ mẫu), dòng quyền riêng tư;
/// danh sách tất cả ghi chú chỉ hiện khi đã gõ hoặc đã chọn bộ lọc.
void main() {
  setUpAll(loadTestFonts);

  testWidgets('chưa gõ, chưa có lịch sử: có "Thử ngay" và dòng quyền riêng tư, không có danh sách tất cả ghi chú', (tester) async {
    await pump(tester);
    expect(find.text('THỬ NGAY'), findsOneWidget);
    for (var i = 0; i < 4; i++) {
      expect(find.byKey(Key('try-$i')), findsOneWidget);
    }
    expect(find.byKey(const Key('search-privacy')), findsOneWidget);
    expect(find.text('Chỉ tìm trong ghi chú bạn có quyền xem ở Studio Hoa Mai.'), findsOneWidget);
    expect(find.text('TÌM GẦN ĐÂY'), findsNothing, reason: 'chưa có lịch sử thì không hiện khối Gần đây');
    expect(find.text('TẤT CẢ GHI CHÚ'), findsNothing);
    expect(find.text('Họp kế hoạch quý 4'), findsNothing, reason: 'danh sách ghi chú ẩn khi chưa gõ');
  });

  testWidgets('có lịch sử: hiện khối Gần đây (đọc từ bộ nhớ máy), mỗi mục có nút xóa', (tester) async {
    await pump(tester, recents: ['hop nhom', '会議', 'ke hoach']);
    expect(find.text('TÌM GẦN ĐÂY'), findsOneWidget);
    expect(find.byKey(const Key('recent-0')), findsOneWidget);
    expect(find.byKey(const Key('recent-2')), findsOneWidget);
    expect(find.byKey(const Key('recent-remove-1')), findsOneWidget);
  });

  testWidgets('xóa từng mục chỉ bỏ mục đó và được lưu; "Xóa" bỏ hết khối Gần đây', (tester) async {
    final c = await pump(tester, recents: ['hop nhom', '会議', 'ke hoach']);
    await tester.tap(find.byKey(const Key('recent-remove-1')));
    await tester.pump();
    expect(c.read(recentSearchesProvider), ['hop nhom', 'ke hoach']);
    expect((await SharedPreferences.getInstance()).getStringList('pref.recentSearches'), ['hop nhom', 'ke hoach']);
    expect(find.text('会議'), findsNothing);
    await tester.tap(find.text('Xóa'));
    await tester.pump();
    expect(find.text('TÌM GẦN ĐÂY'), findsNothing);
    expect(c.read(recentSearchesProvider), isEmpty);
  });

  testWidgets('chọn mục gần đây hoặc thẻ "Thử ngay" điền vào ô tìm và hiện kết quả', (tester) async {
    await pump(tester, recents: ['ke hoach']);
    await tester.tap(find.byKey(const Key('recent-0')));
    await tester.pump();
    expect(find.widgetWithText(TextField, 'ke hoach'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Xóa từ khóa'));
    await tester.pump();
    await tester.tap(find.byKey(const Key('try-0')));
    await tester.pump();
    expect(find.widgetWithText(TextField, 'hop nhom'), findsOneWidget);
    expect(find.text('THỬ NGAY'), findsNothing, reason: 'đã gõ thì ẩn khối gợi ý');
    expect(find.textContaining('KẾT QUẢ').evaluate().isNotEmpty || find.textContaining('Không có kết quả').evaluate().isNotEmpty, isTrue, reason: 'hiện kết quả hoặc báo không có kết quả cho câu mẫu');
  });

  testWidgets('gửi tìm kiếm (Enter) lưu câu vào Gần đây; câu không an toàn thì không', (tester) async {
    final c = await pump(tester);
    await type(tester, 'họp tuần');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pump();
    expect(c.read(recentSearchesProvider), ['họp tuần']);
    await type(tester, 'linh@example.com');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pump();
    expect(c.read(recentSearchesProvider), ['họp tuần']);
  });

  testWidgets('chọn bộ lọc thẻ khi chưa gõ vẫn hiện danh sách đã lọc', (tester) async {
    await pump(tester);
    await tester.ensureVisible(find.text('#retro'));
    await tester.pump();
    await tester.tap(find.text('#retro'));
    await tester.pump();
    expect(find.text('Retro sprint 12'), findsOneWidget);
    expect(find.text('THỬ NGAY'), findsNothing);
  });

  testWidgets('xóa hết chữ đã gõ đưa về khối gợi ý', (tester) async {
    await pump(tester);
    await type(tester, 'họp');
    expect(find.text('THỬ NGAY'), findsNothing);
    await tester.tap(find.bySemanticsLabel('Xóa từ khóa'));
    await tester.pump();
    expect(find.text('THỬ NGAY'), findsOneWidget);
  });

  for (final lang in ['en', 'ja']) {
    testWidgets('chuỗi mới ở $lang', (tester) async {
      await pump(tester, lang: lang, recents: ['x1']);
      final l = await AppLocalizations.delegate.load(Locale(lang));
      expect(find.text(l.searchTryNow), findsOneWidget);
      expect(find.text(l.searchTry0Hint), findsOneWidget);
      expect(find.text(l.searchPrivacyScope('Studio Hoa Mai')), findsOneWidget);
      expect(find.bySemanticsLabel(l.searchRecentRemove('x1')), findsOneWidget);
    });
  }

  for (final dark in [false, true]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('khối gợi ý không tràn (dark=$dark, chữ x$scale)', (tester) async {
        await pump(tester, recents: ['hop nhom', '会議', 'ke hoach'], dark: dark, scale: scale);
        expect(find.text('THỬ NGAY'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
