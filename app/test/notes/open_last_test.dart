import 'dart:convert';

import 'package:best_note/bootstrap.dart';
import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/router/app_router.dart';
import 'package:best_note/core/router/guards.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/widgets/open_last.dart';
import 'package:best_note/data/fake/fake_note_documents_repository.dart';
import 'package:best_note/data/fake/fake_notes_repository.dart';
import 'package:best_note/data/meeting/event_note_series.dart' show EventNoteLinkState;
import 'package:best_note/data/providers/editor_providers.dart';
import 'package:best_note/data/providers/event_note_series_providers.dart';
import 'package:best_note/data/providers/event_note_source_providers.dart';
import 'package:best_note/data/providers/last_note_providers.dart';
import 'package:best_note/data/providers/notes_providers.dart';
import 'package:best_note/data/providers/scoped_settings_providers.dart';
import 'package:best_note/data/settings/notes_prefs.dart';
import 'package:best_note/data/settings/setting_scopes.dart';
import 'package:best_note/features/editor/editor_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/test_fonts.dart';

class _Role extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

class _Session extends SessionNotifier {
  @override
  SessionState build() => const SessionState(signedIn: true, consented: true, workspaceChosen: true);
}

/// Q90: "Mở lại ghi chú đang sửa dở" (SCR-SET-NOTES `openLast`): bật thì mở app quay lại ghi chú sửa gần nhất.
/// Mã một ghi chú có trong dữ liệu mẫu (không đọc kho giả ở đây: nó dùng hẹn giờ thật nên không chạy được trong vùng giả lập thời gian của testWidgets).
Future<String> _firstNoteId() async => 'n3';

Future<(ProviderContainer, GoRouter)> _pumpHost(WidgetTester tester, {bool openLast = true, String? last, ProviderContainer? reuse}) async {
  SharedPreferences.setMockInitialValues({'pref.lastEditedNote': ?last});
  final p = await SharedPreferences.getInstance();
  final c = reuse ?? ProviderContainer(overrides: [sharedPreferencesProvider.overrideWithValue(p), notesRepositoryProvider.overrideWithValue(const FakeNotesRepository())]);
  if (reuse == null) addTearDown(c.dispose);
  c.read(scopedSettingsProvider.notifier).set(defNotesOpenLast, openLast);
  final router = GoRouter(initialLocation: '/', routes: [
    GoRoute(path: '/', builder: (_, _) => const OpenLastHost(child: Scaffold(body: Text('HOME')))),
    GoRoute(path: '/notes/edit/:id', builder: (_, s) => Scaffold(body: Text('EDITOR ${s.pathParameters['id']}'))),
  ]);
  addTearDown(router.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(container: c, child: MaterialApp.router(routerConfig: router, theme: buildTheme(Brightness.light))));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump(const Duration(milliseconds: 500));
  return (c, router);
}

void main() {
  setUpAll(loadTestFonts);

  test('ghi nhớ ghi chú sửa gần nhất: đặt rồi đọc lại sau khi mở lại kho tùy chọn', () async {
    SharedPreferences.setMockInitialValues({});
    final p = await SharedPreferences.getInstance();
    final c = ProviderContainer(overrides: [sharedPreferencesProvider.overrideWithValue(p)]);
    addTearDown(c.dispose);
    expect(c.read(lastEditedNoteProvider), isNull);
    c.read(lastEditedNoteProvider.notifier).set('n7');
    expect(c.read(lastEditedNoteProvider), 'n7');
    final c2 = ProviderContainer(overrides: [sharedPreferencesProvider.overrideWithValue(p)]);
    addTearDown(c2.dispose);
    expect(c2.read(lastEditedNoteProvider), 'n7');
    c2.read(lastEditedNoteProvider.notifier).set('n7'); // đặt lại cùng giá trị không lỗi
    c2.read(lastEditedNoteProvider.notifier).clear();
    expect(c2.read(lastEditedNoteProvider), isNull);
  });

  testWidgets('bật + có ghi chú sửa dở còn tồn tại: mở thẳng ghi chú đó', (tester) async {
    final id = await _firstNoteId();
    await _pumpHost(tester, last: id);
    expect(find.text('EDITOR $id'), findsOneWidget);
  });

  testWidgets('tắt: không nhảy, vẫn ở danh sách', (tester) async {
    final id = await _firstNoteId();
    await _pumpHost(tester, openLast: false, last: id);
    expect(find.text('HOME'), findsOneWidget);
  });

  testWidgets('ghi chú đã xóa hoặc vào thùng rác (không còn trong danh sách): về danh sách', (tester) async {
    await _pumpHost(tester, last: 'da-xoa-hoac-trong-thung-rac');
    expect(find.text('HOME'), findsOneWidget);
  });

  testWidgets('chưa từng sửa ghi chú nào: không nhảy', (tester) async {
    await _pumpHost(tester);
    expect(find.text('HOME'), findsOneWidget);
  });

  testWidgets('chỉ một lần mỗi lần mở app: dựng lại khung điều hướng không nhảy lần nữa', (tester) async {
    final id = await _firstNoteId();
    final (c, router) = await _pumpHost(tester, last: id);
    expect(find.text('EDITOR $id'), findsOneWidget);
    router.go('/');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('HOME'), findsOneWidget);
    expect(c.read(lastEditedNoteProvider), id);
  });

  testWidgets('chưa đăng nhập: không áp dụng (ứng dụng thật dừng ở màn chào dù đã bật và có ghi chú sửa dở)', (tester) async {
    tester.view.physicalSize = const Size(402, 874);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final id = await _firstNoteId();
    SharedPreferences.setMockInitialValues({'pref.lastEditedNote': id});
    final p = await SharedPreferences.getInstance();
    await tester.pumpWidget(ProviderScope(overrides: [sharedPreferencesProvider.overrideWithValue(p)], child: const BestNoteApp()));
    await tester.pump(const Duration(seconds: 1));
    final c = ProviderScope.containerOf(tester.element(find.byType(BestNoteApp)));
    c.read(scopedSettingsProvider.notifier).set(defNotesOpenLast, true);
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 400));
    }
    expect(c.read(routerProvider).routerDelegate.currentConfiguration.last.matchedLocation, '/welcome');
  });

  testWidgets('trong ứng dụng thật: đã đăng nhập, bật, có ghi chú sửa dở thì vào Ghi chú là mở thẳng ghi chú đó', (tester) async {
    tester.view.physicalSize = const Size(402, 874);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final id = await _firstNoteId();
    // Cài đặt phải có sẵn lúc mở app (bật sau khi đã vào app thì không nhảy).
    SharedPreferences.setMockInitialValues({'pref.lastEditedNote': id, 'pref.scoped': jsonEncode(const ScopedValues().set(defNotesOpenLast, true).toJson())});
    final p = await SharedPreferences.getInstance();
    final prefsContainerOverrides = [sharedPreferencesProvider.overrideWithValue(p), sessionProvider.overrideWith(_Session.new), currentRoleProvider.overrideWith(_Role.new)];
    await tester.pumpWidget(ProviderScope(overrides: prefsContainerOverrides, child: const BestNoteApp()));
    final c = ProviderScope.containerOf(tester.element(find.byType(BestNoteApp)));
    c.read(routerProvider).go('/notes');
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 400));
    }
    expect(c.read(routerProvider).routerDelegate.currentConfiguration.last.matchedLocation, '/notes/edit/$id');
  });

  group('trình soạn thảo ghi nhớ ghi chú vừa sửa', () {
    const args = EditorArgs(noteId: 'n1');
    Future<ProviderContainer> pumpEditor(WidgetTester tester) async {
      await tester.binding.setSurfaceSize(const Size(402, 874));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final c = ProviderContainer(overrides: [
        eventNoteSourceProvider.overrideWith((ref, id) => null),
        eventNoteLinkStateProvider.overrideWith((ref, id) => EventNoteLinkState.none),
        noteDocumentsRepositoryProvider.overrideWithValue(FakeNoteDocumentsRepository()),
        currentRoleProvider.overrideWith(_Role.new),
      ]);
      addTearDown(c.dispose);
      final router = GoRouter(initialLocation: '/home', routes: [
        GoRoute(path: '/home', builder: (_, _) => const SizedBox()),
        GoRoute(path: '/page', builder: (_, _) => const Scaffold(body: EditorPage(args: args))),
        GoRoute(path: '/notes', builder: (_, _) => const Text('LIST')),
      ]);
      addTearDown(router.dispose);
      await tester.pumpWidget(UncontrolledProviderScope(container: c, child: MaterialApp.router(routerConfig: router, theme: buildTheme(Brightness.light))));
      router.go('/page');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump();
      return c;
    }

    testWidgets('chỉ mở xem thì chưa ghi nhớ; sửa chữ thì ghi nhớ đúng ghi chú', (tester) async {
      final c = await pumpEditor(tester);
      expect(c.read(lastEditedNoteProvider), isNull);
      await tester.enterText(find.descendant(of: find.byKey(const Key('block-b2')), matching: find.byType(TextField)), 'đã sửa');
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(c.read(lastEditedNoteProvider), 'n1');
    });
  });
}
