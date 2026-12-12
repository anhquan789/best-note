import 'package:best_note/data/drift/drift_note_actions_repository.dart';
import 'package:best_note/data/drift/drift_notes_repository.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/notes/note_actions.dart';
import 'package:best_note/data/search/note_search_index.dart';
import 'package:best_note/data/sync/rejected_resolver.dart';
import 'package:flutter_test/flutter_test.dart';

import '../data/db/db_helper.dart';

/// Kiểu chữ, tô sáng và bảng không được mất khi nhân đôi ghi chú, và bảng phải tìm/xem trước được.
void main() {
  const blocks = [
    DocBlock(id: 'a', kind: DocBlockKind.subheading, text: 'Phụ', highlight: 3),
    DocBlock(id: 'b', kind: DocBlockKind.mono, text: 'flutter test'),
    DocBlock(id: 'c', kind: DocBlockKind.table, cells: [
      ['Hạng mục', 'Giá'],
      ['In ấn', '45.000'],
    ], headerRow: false),
  ];

  void expectSame(List<DocBlock> copy) {
    expect(copy.map((b) => b.kind), [DocBlockKind.subheading, DocBlockKind.mono, DocBlockKind.table]);
    expect(copy[0].highlight, 3);
    expect(copy[2].cells, blocks[2].cells);
    expect(copy[2].headerRow, isFalse);
  }

  test('duplicateNote (logic) giữ kiểu chữ, tô sáng và bảng; id khối mới', () {
    var n = 0;
    final copy = duplicateNote(note('n1', blocks: blocks), newId: () => 'id${n++}', now: DateTime.utc(2026, 12, 4), actorId: 'u1');
    expectSame(copy.doc.blocks);
    expect(copy.doc.blocks.map((b) => b.id), ['id1', 'id2', 'id3']);
  });

  test('duplicate (Drift) giữ kiểu chữ, tô sáng và bảng sau khi lưu và đọc lại', () async {
    final db = memoryDb();
    var n = 0;
    final repo = DriftNoteActionsRepository(db, now: () => DateTime.utc(2026, 12, 4), actorId: () => 'u1', newId: () => 'copy-${++n}');
    await db.notes.insert(note('n1', blocks: blocks));
    final id = await repo.duplicate('n1');
    expectSame((await db.notes.byId(id))!.doc.blocks);
  });

  test('tìm ghi chú tìm được chữ nằm trong ô của bảng', () {
    final index = NoteSearchIndex.build([note('n1', title: 'Báo giá', blocks: blocks)]);
    expect(index.search('45.000').map((h) => h.note.id), ['n1']);
  });

  test('xem trước ở danh sách ghi chú gồm cả chữ trong bảng', () async {
    final db = memoryDb();
    await db.notes.insert(note('n1', blocks: const [DocBlock(id: 'c', kind: DocBlockKind.table, cells: [['Giá'], ['45.000']])]));
    final repo = DriftNotesRepository(db, now: () => DateTime.utc(2026, 12, 4), timeZone: () => 'Asia/Ho_Chi_Minh');
    final snap = await repo.loadNotes();
    expect(snap.notes.single.preview, contains('45.000'));
  });

  test('dòng bản nháp bị từ chối (RejectedResolver.lineOf) gồm chữ trong bảng', () {
    expect(RejectedResolver.lineOf(blocks[2]), contains('45.000'));
  });
}
