import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/note_record.dart';
import 'package:best_note/data/drift/drift_notes_repository.dart';
import 'package:best_note/data/models/note.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/notes_providers.dart';
import 'package:best_note/data/repositories/notes_repository.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Q288: kho lớn. Không dùng ngưỡng thời gian; khóa hai điều: đoạn xem trước không đổi, và danh sách bị che thì không đọc DB.
class _CountingRepo implements NotesRepository {
  var reads = 0;
  @override
  Future<NotesSnapshot> loadNotes() async {
    reads++;
    return const NotesSnapshot(notes: []);
  }
}

/// Đoạn xem trước theo định nghĩa: 140 ký tự (đếm theo rune) đầu của toàn văn, thêm "…" khi còn nữa.
String _expected(NoteDocument doc) {
  final runes = noteBodyText(doc).runes.toList();
  return runes.length <= 140 ? noteBodyText(doc) : '${String.fromCharCodes(runes.take(140))}…';
}

DocBlock _p(String id, String text) => DocBlock(id: id, kind: DocBlockKind.paragraph, text: text);

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('đoạn xem trước: cắt đúng ranh giới, bỏ khối trống, gộp khoảng trắng, không chẻ đôi emoji', () async {
    final db = AppDatabase(NativeDatabase.memory(), workspaceId: 'p_u');
    addTearDown(db.close);
    final cases = <String, List<DocBlock>>{
      'trong': [_p('1', ''), _p('2', '  \n ')],
      'vua-140': [_p('1', 'a' * 140)],
      '141': [_p('1', 'a' * 141)],
      'ranh-gioi-khoi': [_p('1', 'a' * 140), _p('2', ''), _p('3', 'b')],
      'khoi-rong-sau-140': [_p('1', 'a' * 140), _p('2', '   ')],
      'dau-cach-o-vi-tri-141': [_p('1', 'a' * 139), _p('2', 'bb')],
      'emoji': [_p('1', '😀' * 139), _p('2', '😀😀')],
      'khoang-trang': [_p('1', 'một \n\n hai\t\tba  '), _p('2', '  bốn')],
      'nhieu-khoi': [for (var i = 0; i < 60; i++) _p('$i', 'đoạn $i')],
      'bang': [const DocBlock(id: 't', kind: DocBlockKind.table, cells: [['Tên', 'Số'], ['', '2']]), _p('2', 'sau bảng')],
    };
    for (final e in cases.entries) {
      await db.notes.insert(NoteRecord(doc: NoteDocument(id: e.key, title: e.key, folderId: '', revision: 1, blocks: e.value), updatedAt: DateTime.utc(2026), authorId: 'u'));
    }
    final snap = await DriftNotesRepository(db).loadNotes();
    for (final e in cases.entries) {
      expect(snap.notes.firstWhere((n) => n.id == e.key).preview, _expected(NoteDocument(id: e.key, title: e.key, folderId: '', revision: 1, blocks: e.value)), reason: e.key);
    }
  });

  testWidgets('lưu liên tiếp khi danh sách đang bị che: không đọc lại DB; quay về thì đọc đúng một lần', (tester) async {
    final repo = _CountingRepo();
    final c = ProviderContainer(overrides: [notesRepositoryProvider.overrideWithValue(repo)]);
    final nav = GlobalKey<NavigatorState>();
    await tester.pumpWidget(UncontrolledProviderScope(
      container: c,
      child: MaterialApp(
        navigatorKey: nav,
        home: Consumer(builder: (_, ref, _) {
          ref.watch(notesProvider);
          return const SizedBox();
        }),
      ),
    ));
    await tester.pumpAndSettle();
    expect(repo.reads, 1);

    nav.currentState!.push(MaterialPageRoute<void>(builder: (_) => const SizedBox()));
    await tester.pumpAndSettle();
    for (var i = 0; i < 5; i++) {
      c.read(localWriteTickProvider.notifier).bump();
      await tester.pump(const Duration(milliseconds: 700));
    }
    expect(repo.reads, 1);

    nav.currentState!.pop();
    await tester.pumpAndSettle();
    expect(repo.reads, 2);

    await tester.pumpWidget(const SizedBox());
    c.dispose();
    await tester.pump(const Duration(seconds: 1));
  });
}
