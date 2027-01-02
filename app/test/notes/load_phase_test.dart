import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/widgets/app_open_skeleton.dart';
import 'package:best_note/core/widgets/load_phase.dart';
import 'package:best_note/data/providers/notes_providers.dart';
import 'package:best_note/data/sync/connectivity_states.dart';
import 'package:best_note/features/notes/notes_page.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_fonts.dart';

AppLocalizations _l(String lang) => lookupAppLocalizations(Locale(lang));

class _Offline extends OfflineNotifier {
  _Offline(this.v);
  final bool v;
  @override
  bool build() => v;
}

Widget _host(Widget child, {String lang = 'vi', bool dark = false, double scale = 1, bool offline = false}) => ProviderScope(
      key: UniqueKey(),
      overrides: [offlineProvider.overrideWith(() => _Offline(offline))],
      child: MaterialApp(
        theme: buildTheme(dark ? Brightness.dark : Brightness.light),
        locale: Locale(lang),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, c) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)), child: c!),
        home: Scaffold(body: child),
      ),
    );

const _announcer = Key('load-phase-announcer');

({String label, bool live}) _sem(WidgetTester tester) {
  final n = tester.getSemantics(find.byKey(_announcer));
  return (label: n.label, live: n.flagsCollection.isLiveRegion);
}

/// Q82: SCR-SYNC-LOADING đọc pha tải thật (`loadPhase`) thay vì chữ cố định; mỗi pha có chữ riêng và được đọc qua vùng liveRegion.
void main() {
  setUpAll(loadTestFonts);

  test('mỗi pha có chữ riêng theo ngôn ngữ; pha lỗi không có chữ (khối lỗi đã tự nói)', () {
    for (final lang in ['vi', 'en', 'ja']) {
      final l = _l(lang);
      expect(loadPhaseText(l, LoadPhase.firstLaunch), l.connectivityFirstLaunchCaption);
      expect(loadPhaseText(l, LoadPhase.cachedUpdating), l.loadPhaseUpdating);
      expect(loadPhaseText(l, LoadPhase.cachedOffline), l.loadPhaseCachedOffline);
      expect(loadPhaseText(l, LoadPhase.ready), l.loadPhaseDone);
      expect(loadPhaseText(l, LoadPhase.error), isNull);
      expect({for (final p in LoadPhase.values.where((p) => p != LoadPhase.error)) loadPhaseText(l, p)}, hasLength(4), reason: lang);
    }
    expect(_l('vi').loadPhaseUpdating, 'Đang cập nhật dữ liệu…');
    expect(_l('vi').loadPhaseDone, 'Đã tải xong');
  });

  testWidgets('AppOpenSkeleton: pha lần đầu nói tải lần đầu, pha có dữ liệu đã lưu nói đang cập nhật', (tester) async {
    await tester.pumpWidget(_host(const AppOpenSkeleton()));
    expect(find.text(_l('vi').connectivityFirstLaunchCaption), findsOneWidget);
    await tester.pumpWidget(_host(const AppOpenSkeleton(phase: LoadPhase.cachedUpdating)));
    expect(find.text(_l('vi').loadPhaseUpdating), findsOneWidget);
    expect(find.text(_l('vi').connectivityFirstLaunchCaption), findsNothing);
    await tester.pump(const Duration(seconds: 2));
  });

  for (final p in [LoadPhase.firstLaunch, LoadPhase.cachedUpdating, LoadPhase.cachedOffline, LoadPhase.ready]) {
    testWidgets('vùng thông báo (${p.name}): liveRegion và nhãn đúng chữ của pha', (tester) async {
      final h = tester.ensureSemantics();
      await tester.pumpWidget(_host(LoadPhaseAnnouncer(phase: p)));
      final s = _sem(tester);
      expect(s.live, isTrue);
      expect(s.label, loadPhaseText(_l('vi'), p));
      h.dispose();
    });
  }

  testWidgets('vùng thông báo ở pha lỗi không đọc gì', (tester) async {
    final h = tester.ensureSemantics();
    await tester.pumpWidget(_host(const LoadPhaseAnnouncer(phase: LoadPhase.error)));
    expect(find.byKey(_announcer), findsNothing);
    h.dispose();
  });

  testWidgets('Ghi chú: đang tải lần đầu → "tải lần đầu", tải xong → "Đã tải xong"', (tester) async {
    final h = tester.ensureSemantics();
    await tester.binding.setSurfaceSize(const Size(402, 874));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(_host(const NotesPage()));
    await tester.pump();
    expect(_sem(tester).label, _l('vi').connectivityFirstLaunchCaption);
    expect(_sem(tester).live, isTrue);
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump();
    expect(_sem(tester).label, _l('vi').loadPhaseDone);
    h.dispose();
  });

  testWidgets('Ghi chú: đã có dữ liệu mà tải lại → "Đang cập nhật dữ liệu…", rồi "Đã tải xong"; danh sách vẫn hiện', (tester) async {
    final h = tester.ensureSemantics();
    await tester.binding.setSurfaceSize(const Size(402, 874));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(_host(const NotesPage()));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump();
    ProviderScope.containerOf(tester.element(find.byType(NotesPage))).invalidate(notesProvider);
    await tester.pump(const Duration(milliseconds: 50));
    expect(_sem(tester).label, _l('vi').loadPhaseUpdating);
    expect(find.byType(AppOpenSkeleton), findsNothing);
    expect(find.text('Họp kế hoạch quý 4'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump();
    expect(_sem(tester).label, _l('vi').loadPhaseDone);
    h.dispose();
  });

  testWidgets('Ghi chú: có dữ liệu nhưng ngoại tuyến → nhãn "đang dùng dữ liệu đã lưu"', (tester) async {
    final h = tester.ensureSemantics();
    await tester.binding.setSurfaceSize(const Size(402, 874));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(_host(const NotesPage(), offline: true));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump();
    expect(_sem(tester).label, _l('vi').loadPhaseCachedOffline);
    h.dispose();
  });

  testWidgets('Ghi chú: lỗi tải → không có vùng thông báo pha (khối lỗi tự nói)', (tester) async {
    await tester.binding.setSurfaceSize(const Size(402, 874));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(_host(const NotesPage(scenario: 'error')));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump();
    expect(find.byKey(_announcer), findsNothing);
  });

  testWidgets('ja/en và 200% nền tối: chữ pha theo ngôn ngữ, không tràn', (tester) async {
    await tester.pumpWidget(_host(const AppOpenSkeleton(phase: LoadPhase.cachedUpdating), lang: 'ja', dark: true, scale: 2));
    expect(find.text(_l('ja').loadPhaseUpdating), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(_host(const AppOpenSkeleton(phase: LoadPhase.cachedUpdating), lang: 'en'));
    expect(find.text(_l('en').loadPhaseUpdating), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
  });
}
