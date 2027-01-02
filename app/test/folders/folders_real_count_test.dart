import 'dart:async';

import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/fake/fake_folders_repository.dart';
import 'package:best_note/data/fake/fake_notes_repository.dart';
import 'package:best_note/data/models/note.dart';
import 'package:best_note/data/providers/folders_providers.dart';
import 'package:best_note/data/providers/notes_providers.dart';
import 'package:best_note/features/folders/folders_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_fonts.dart';

class _Role extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

/// Kho ghi chú với đúng [notes] (ghi chú trong thùng rác không nằm trong danh sách này, như kho thật).
class _Notes extends FakeNotesRepository {
  _Notes(this.notes, {this.loading = false, this.fail = false});
  final List<NoteItem> notes;
  final bool loading, fail;

  @override
  Future<NotesSnapshot> loadNotes() async {
    if (loading) return Completer<NotesSnapshot>().future;
    if (fail) throw Exception('hỏng');
    return NotesSnapshot(notes: notes);
  }
}

Future<List<NoteItem>> _sample(List<String> folderIds) async {
  final base = (await FakeNotesStore().loadNotes()).notes.first;
  return [for (final (i, f) in folderIds.indexed) base.copyWith(id: 'x$i', folderId: f)];
}

Future<void> _pump(WidgetTester tester, _Notes notes) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(ProviderScope(
    key: UniqueKey(),
    overrides: [
      foldersRepositoryProvider.overrideWithValue(FakeFoldersRepository()),
      notesRepositoryProvider.overrideWithValue(notes),
      currentRoleProvider.overrideWith(_Role.new),
    ],
    child: MaterialApp(theme: buildTheme(Brightness.light), home: const Scaffold(body: FoldersPage())),
  ));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump(const Duration(milliseconds: 400));
}

String? _count(WidgetTester tester, String key) {
  final f = find.byKey(Key(key));
  return f.evaluate().isEmpty ? null : tester.widget<Text>(f).data;
}

void main() {
  setUpAll(loadTestFonts);

  testWidgets('đếm từ ghi chú thật: tất cả và không thư mục', (tester) async {
    late List<NoteItem> notes;
    await tester.runAsync(() async => notes = await _sample(['', '', 'f1', 'f2', 'f3']));
    await _pump(tester, _Notes(notes));
    expect(_count(tester, 'folders-all-count'), '5');
    expect(_count(tester, 'folders-none-count'), '2');
  });

  testWidgets('chưa có ghi chú nào: 0, không phải số mẫu', (tester) async {
    await _pump(tester, _Notes(const []));
    expect(_count(tester, 'folders-all-count'), '0');
    expect(_count(tester, 'folders-none-count'), '0');
  });

  testWidgets('ghi chú chưa tải xong: không hiện số', (tester) async {
    await _pump(tester, _Notes(const [], loading: true));
    expect(find.text('Tất cả ghi chú'), findsOneWidget);
    expect(_count(tester, 'folders-all-count'), isNull);
    expect(_count(tester, 'folders-none-count'), isNull);
  });

  testWidgets('ghi chú tải lỗi: không hiện số', (tester) async {
    await _pump(tester, _Notes(const [], fail: true));
    expect(find.text('Không thư mục'), findsOneWidget);
    expect(_count(tester, 'folders-all-count'), isNull);
    expect(_count(tester, 'folders-none-count'), isNull);
  });
}
