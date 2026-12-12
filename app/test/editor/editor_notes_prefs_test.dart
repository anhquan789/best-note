import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/fake/fake_note_documents_repository.dart';
import 'package:best_note/data/meeting/event_note_series.dart' show EventNoteLinkState;
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/providers/editor_providers.dart';
import 'package:best_note/data/providers/event_note_series_providers.dart';
import 'package:best_note/data/providers/event_note_source_providers.dart';
import 'package:best_note/data/providers/scoped_settings_providers.dart';
import 'package:best_note/data/settings/notes_prefs.dart';
import 'package:best_note/features/editor/editor_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/test_fonts.dart';

class _Role extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

const _args = EditorArgs(noteId: 'n1');

/// Q88: trình soạn thảo đọc cỡ chữ, giãn dòng, tự thành checklist và chính tả của SCR-SET-NOTES (`notesPrefsProvider`).
Future<ProviderContainer> _pump(WidgetTester tester, {void Function(ScopedSettingsNotifier n)? prefs, bool dark = false, double scale = 1}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final c = ProviderContainer(overrides: [
    eventNoteSourceProvider.overrideWith((ref, id) => null),
    eventNoteLinkStateProvider.overrideWith((ref, id) => EventNoteLinkState.none),
    noteDocumentsRepositoryProvider.overrideWithValue(FakeNoteDocumentsRepository()),
    currentRoleProvider.overrideWith(_Role.new),
  ]);
  addTearDown(c.dispose);
  prefs?.call(c.read(scopedSettingsProvider.notifier));
  final router = GoRouter(initialLocation: '/home', routes: [
    GoRoute(path: '/home', builder: (_, _) => const SizedBox()),
    GoRoute(path: '/page', builder: (_, _) => const Scaffold(body: EditorPage(args: _args))),
    GoRoute(path: '/notes', builder: (_, _) => const Text('LIST')),
  ]);
  addTearDown(router.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(
    container: c,
    child: MaterialApp.router(
      theme: buildTheme(dark ? Brightness.dark : Brightness.light),
      routerConfig: router,
      builder: (context, w) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)), child: w!),
    ),
  ));
  router.go('/page');
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump();
  return c;
}

Finder _field(String id) => find.descendant(of: find.byKey(Key('block-$id')), matching: find.byType(TextField));
DocBlock _block(ProviderContainer c, String id) => c.read(editorProvider(_args)).requireValue.doc.blocks.firstWhere((b) => b.id == id);
double _scaleOf(WidgetTester tester, String id) => MediaQuery.textScalerOf(tester.element(_field(id))).scale(1);

Future<void> _type(WidgetTester tester, String id, String text) async {
  await tester.enterText(_field(id), text);
  await tester.pump();
  await tester.pump(const Duration(seconds: 1)); // chờ tự lưu
}

void main() {
  setUpAll(loadTestFonts);

  testWidgets('mặc định: cỡ chữ 100% và giãn dòng 1,65 ở đoạn văn và việc', (tester) async {
    await _pump(tester);
    expect(_scaleOf(tester, 'b2'), 1.0);
    expect(tester.widget<TextField>(_field('b2')).style!.height, closeTo(1.65, .001));
    expect(tester.widget<TextField>(_field('b5')).style!.height, closeTo(1.65, .001));
  });

  testWidgets('đổi cỡ chữ và giãn dòng ở Cài đặt: trình soạn thảo đổi theo (cả khi đang mở)', (tester) async {
    final c = await _pump(tester, prefs: (n) => n..set(defNotesFontScale, 130)..set(defNotesLineHeight, 190));
    expect(_scaleOf(tester, 'b2'), closeTo(1.3, .001));
    expect(tester.widget<TextField>(_field('b2')).style!.height, closeTo(1.9, .001));
    c.read(scopedSettingsProvider.notifier)
      ..set(defNotesFontScale, 85)
      ..set(defNotesLineHeight, 140);
    await tester.pump();
    expect(_scaleOf(tester, 'b2'), closeTo(.85, .001));
    expect(tester.widget<TextField>(_field('b2')).style!.height, closeTo(1.4, .001));
  });

  testWidgets('cỡ chữ nhân với cỡ chữ hệ thống (200% × 130%)', (tester) async {
    await _pump(tester, prefs: (n) => n.set(defNotesFontScale, 130), scale: 2);
    expect(_scaleOf(tester, 'b2'), closeTo(2.6, .001));
    expect(tester.takeException(), isNull);
  });

  testWidgets('đề mục giữ giãn dòng riêng (không theo cài đặt giãn dòng của nội dung)', (tester) async {
    await _pump(tester, prefs: (n) => n.set(defNotesLineHeight, 190));
    expect(tester.widget<TextField>(_field('b1')).style!.height, closeTo(1.3, .001));
  });

  testWidgets('tự thành checklist bật: gõ [] ở đầu đoạn thì thành việc, bỏ tiền tố; [x] thì đã xong', (tester) async {
    final c = await _pump(tester);
    await _type(tester, 'b2', '[] Gửi báo giá');
    var b = _block(c, 'b2');
    expect((b.kind, b.text, b.done), (DocBlockKind.task, 'Gửi báo giá', false));
    expect(tester.widget<TextField>(_field('b2')).controller!.text, 'Gửi báo giá');
    await _type(tester, 'b2', '[x] Xong rồi');
    // đã là việc: không chuyển lần nữa, chữ giữ nguyên như người dùng gõ
    b = _block(c, 'b2');
    expect(b.kind, DocBlockKind.task);
  });

  testWidgets('tự thành checklist bật: [x] ở đầu đoạn thành việc đã xong', (tester) async {
    final c = await _pump(tester);
    await _type(tester, 'b2', '[x] Đặt phòng');
    final b = _block(c, 'b2');
    expect((b.kind, b.text, b.done), (DocBlockKind.task, 'Đặt phòng', true));
  });

  testWidgets('tự thành checklist tắt: gõ [] giữ nguyên là đoạn văn', (tester) async {
    final c = await _pump(tester, prefs: (n) => n.set(defNotesAutoChecklist, false));
    await _type(tester, 'b2', '[] Gửi báo giá');
    final b = _block(c, 'b2');
    expect((b.kind, b.text), (DocBlockKind.paragraph, '[] Gửi báo giá'));
  });

  testWidgets('"- " không tự thành checklist dù bật; đề mục cũng không bị đổi bởi []', (tester) async {
    final c = await _pump(tester);
    await _type(tester, 'b2', '- một ý');
    expect(_block(c, 'b2').kind, DocBlockKind.paragraph);
    await _type(tester, 'b1', '[] Mục tiêu');
    expect(_block(c, 'b1').kind, DocBlockKind.heading);
  });

  test('spellCheckFor: tắt chính tả thì luôn tắt; bật thì chỉ bật khi hệ điều hành có dịch vụ kiểm tra', () {
    const off = SpellCheckConfiguration.disabled();
    expect(identical(spellCheckFor(enabled: false, nativeAvailable: true), off) || spellCheckFor(enabled: false, nativeAvailable: true).spellCheckEnabled == false, isTrue);
    expect(spellCheckFor(enabled: true, nativeAvailable: false).spellCheckEnabled, isFalse);
    expect(spellCheckFor(enabled: true, nativeAvailable: true).spellCheckEnabled, isTrue);
  });

  testWidgets('tắt chính tả ở Cài đặt: ô soạn thảo không bật kiểm tra chính tả', (tester) async {
    await _pump(tester, prefs: (n) => n.set(defNotesSpell, false));
    expect(tester.widget<TextField>(_field('b2')).spellCheckConfiguration?.spellCheckEnabled ?? false, isFalse);
  });

  testWidgets('200% nền tối với cỡ chữ 130% và giãn dòng 190%: không tràn', (tester) async {
    await _pump(tester, prefs: (n) => n..set(defNotesFontScale, 130)..set(defNotesLineHeight, 190), dark: true, scale: 2);
    expect(tester.takeException(), isNull);
  });
}
