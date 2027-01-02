import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/providers/editor_providers.dart';
import 'package:best_note/data/repositories/note_documents_repository.dart';
import 'package:best_note/features/editor/editor_page.dart';
import 'package:best_note/features/notes/quick_note_page.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/test_fonts.dart';

/// Q293: app xuống nền thì chữ đang chờ được ghi ngay, không đợi hẹn giờ 600 ms (hệ điều hành có thể đóng app trước đó).
class _Repo implements NoteDocumentsRepository, NoteFateSource {
  var saves = 0, creates = 0;
  var doc = const NoteDocument(id: 'n1', title: 'A', folderId: '', revision: 1, blocks: [DocBlock(id: 'b', kind: DocBlockKind.paragraph, text: 'cũ')]);
  Object? error;
  var noteFate = NoteFate.active;

  String get text => doc.blocks.single.text;

  @override
  Future<NoteDocument> load(String id) async => doc;
  @override
  Future<NoteDocument> create(NoteDocument draft) async {
    creates++;
    return doc = draft.copyWith(revision: 1);
  }

  @override
  Future<NoteDocument> save(NoteDocument d) async {
    saves++;
    if (error != null) throw error!;
    return doc = d.copyWith(revision: doc.revision + 1);
  }

  @override
  Future<void> discard(String id) async {}
  @override
  Future<NoteFate> fate(String id) async => noteFate;
  @override
  Future<void> restore(String id) async {}
}

class _Role extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

const args = EditorArgs(noteId: 'n1');

void main() {
  setUpAll(loadTestFonts);
  const states = [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused];

  Future<ProviderContainer> show(WidgetTester tester, Widget page, _Repo repo) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final c = ProviderContainer(overrides: [currentRoleProvider.overrideWith(_Role.new), sharedPreferencesProvider.overrideWithValue(prefs), noteDocumentsRepositoryProvider.overrideWithValue(repo)]);
    addTearDown(c.dispose);
    await tester.binding.setSurfaceSize(const Size(402, 874));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(UncontrolledProviderScope(
      container: c,
      child: MaterialApp(theme: buildTheme(Brightness.light), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales, locale: const Locale('vi'), home: Scaffold(body: page)),
    ));
    await tester.pumpAndSettle();
    return c;
  }

  Future<void> send(WidgetTester tester, AppLifecycleState s) async {
    tester.binding.handleAppLifecycleStateChanged(s);
    await tester.pump(); // không trôi giờ: ghi phải xảy ra ngay
  }

  /// Xuống nền lần lượt như hệ điều hành, dừng ở [to].
  Future<void> background(WidgetTester tester, AppLifecycleState to) async {
    for (final s in states.take(states.indexOf(to) + 1)) {
      await send(tester, s);
    }
  }

  /// Quay lại phải đi đúng thứ tự của hệ điều hành.
  Future<void> resume(WidgetTester tester) async {
    final from = tester.binding.lifecycleState;
    if (from == AppLifecycleState.paused) await send(tester, AppLifecycleState.hidden);
    if (from == AppLifecycleState.paused || from == AppLifecycleState.hidden) await send(tester, AppLifecycleState.inactive);
    await send(tester, AppLifecycleState.resumed);
  }

  Future<void> finish(WidgetTester tester) async {
    await resume(tester);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 5));
  }

  for (final s in states) {
    testWidgets('trình soạn: $s thì ghi ngay, một lần', (tester) async {
      final repo = _Repo();
      await show(tester, const EditorPage(args: args), repo);
      await tester.enterText(find.text('cũ'), 'mới');
      await background(tester, s);
      expect((repo.saves, repo.text), (1, 'mới'));
      await tester.pump(const Duration(seconds: 5));
      expect(repo.saves, 1, reason: 'hẹn giờ cũ không ghi lại');
      await finish(tester);
    });
  }

  testWidgets('cả chuỗi inactive → hidden → paused chỉ ghi một lần; không có gì mới thì không ghi', (tester) async {
    final repo = _Repo();
    await show(tester, const EditorPage(args: args), repo);
    for (final s in states) {
      await send(tester, s);
    }
    expect(repo.saves, 0);
    await resume(tester);
    await tester.enterText(find.text('cũ'), 'mới');
    for (final s in states) {
      await send(tester, s);
    }
    expect(repo.saves, 1);
    await finish(tester);
  });

  testWidgets('xung đột hay lưu lỗi: giữ nguyên trạng thái, không ghi thêm', (tester) async {
    for (final error in <Object>[DocumentException.conflict(const NoteDocument(id: 'n1', title: 'B', folderId: '', revision: 9, blocks: [])), StateError('hỏng')]) {
      final repo = _Repo()..error = error;
      final c = await show(tester, const EditorPage(args: args), repo);
      await tester.enterText(find.text('cũ'), 'mới');
      for (final s in states) {
        await send(tester, s);
      }
      final state = c.read(editorProvider(args)).requireValue;
      expect(repo.saves, 1);
      expect(state.save, error is DocumentException ? SaveStatus.conflict : SaveStatus.failed);
      expect(state.doc.blocks.single.text, 'mới');
      await finish(tester);
    }
  });

  testWidgets('ghi chú ở thùng rác: không ghi, trạng thái giữ nguyên', (tester) async {
    final repo = _Repo()..noteFate = NoteFate.trashed;
    final c = await show(tester, const EditorPage(args: args), repo);
    await tester.enterText(find.text('cũ'), 'mới');
    await background(tester, AppLifecycleState.paused);
    expect(repo.saves, 0);
    expect(c.read(editorProvider(args)).requireValue.fate, NoteFate.trashed);
    await finish(tester);
  });

  testWidgets('ghi chú mới chưa gõ gì thì không tạo; đã gõ thì tạo ngay', (tester) async {
    final repo = _Repo();
    await show(tester, const EditorPage(args: EditorArgs()), repo);
    await background(tester, AppLifecycleState.paused);
    expect(repo.creates, 0);
    await resume(tester);
    await tester.enterText(find.byType(TextField).first, 'tiêu đề');
    await background(tester, AppLifecycleState.paused);
    expect(repo.creates, 1);
    await finish(tester);
  });

  String? draft(ProviderContainer c) => c.read(sharedPreferencesProvider)!.getString('quick.draft');

  testWidgets('Ghi nhanh: xuống nền thì giữ nháp ngay', (tester) async {
    final c = await show(tester, const QuickNotePage(), _Repo());
    await tester.enterText(find.byType(TextField), 'ý vừa nghĩ');
    expect(draft(c), isNull);
    await send(tester, AppLifecycleState.inactive);
    expect(draft(c), 'ý vừa nghĩ');
    await finish(tester);
  });

  testWidgets('Ghi nhanh: đã Lưu thành ghi chú rồi xuống nền thì nháp không sống lại', (tester) async {
    final repo = _Repo();
    final c = await show(tester, const QuickNotePage(), repo);
    await tester.enterText(find.byType(TextField), 'ý');
    await tester.pump();
    await tester.tap(find.byKey(const Key('quick-save')));
    await tester.pump();
    expect(repo.creates, 1);
    await background(tester, AppLifecycleState.paused);
    expect(draft(c), isNull);
    await finish(tester);
  });
}
