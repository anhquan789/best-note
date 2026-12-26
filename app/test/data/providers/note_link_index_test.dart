import 'package:best_note/core/utils/note_time.dart';
import 'package:best_note/data/models/note.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/providers/editor_providers.dart';
import 'package:best_note/data/providers/note_link_providers.dart';
import 'package:best_note/data/providers/notes_providers.dart';
import 'package:best_note/data/repositories/note_documents_repository.dart';
import 'package:best_note/data/repositories/notes_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

NoteItem item(String id) => NoteItem(id: id, title: 'tiêu đề cũ $id', preview: '', time: NoteTime.none, pinned: false, folderId: '', tagIds: const [], by: const NoteUser('A', 'A', 0), collab: 0, colorIndex: 0);

class _Notes implements NotesRepository {
  @override
  Future<NotesSnapshot> loadNotes() async => NotesSnapshot(notes: [item('n1'), item('n2'), item('n3'), item('bad')]);
}

class _Docs implements NoteDocumentsRepository {
  @override
  Future<NoteDocument> load(String id) async => switch (id) {
        'n1' => const NoteDocument(id: 'n1', title: 'Họp kế hoạch', revision: 1, blocks: [
            DocBlock(id: 'a', kind: DocBlockKind.paragraph, text: 'Xem [[Retro sprint]] và [[Bản đã xóa]] và [[họp ke hoach]].'),
          ]),
        'n2' => const NoteDocument(id: 'n2', title: 'Retro sprint', revision: 1, blocks: [
            DocBlock(id: 'a', kind: DocBlockKind.paragraph, text: 'Chốt trong [[Họp kế hoạch]] trước thứ 6'),
          ]),
        'n3' => const NoteDocument(id: 'n3', title: 'Onboarding', revision: 1, blocks: [
            DocBlock(id: 'a', kind: DocBlockKind.table, cells: [
              ['Mục', 'Ghi chú'],
              ['Buổi đầu', 'xem [[Họp kế hoạch]]'],
            ]),
          ]),
        _ => throw const DocumentException('không đọc được'),
      };
  @override
  Future<NoteDocument> create(NoteDocument d) async => d;
  @override
  Future<NoteDocument> save(NoteDocument d) async => d;
  @override
  Future<void> discard(String id) async {}
}

Future<NoteLinkIndex> index() async {
  final c = ProviderContainer(overrides: [
    notesRepositoryProvider.overrideWithValue(_Notes()),
    noteDocumentsRepositoryProvider.overrideWithValue(_Docs()),
  ]);
  addTearDown(c.dispose);
  return c.read(noteLinkIndexProvider.future);
}

/// Chỉ mục liên kết giữa ghi chú: tiêu đề lấy từ nội dung hiện tại, bỏ ghi chú không đọc được, tra liên kết và liên kết ngược.
void main() {
  test('đích và nguồn gồm các ghi chú đọc được, tiêu đề lấy từ tài liệu (không phải tiêu đề cũ trong danh sách)', () async {
    final i = await index();
    expect({for (final t in i.targets) t.id: t.title}, {'n1': 'Họp kế hoạch', 'n2': 'Retro sprint', 'n3': 'Onboarding'});
    expect(i.sources.map((s) => s.id).toList(), ['n1', 'n2', 'n3']);
    expect(i.titleOf('n2'), 'Retro sprint');
    expect(i.titleOf('bad'), isNull);
  });

  test('linksIn: liên kết tra tới ghi chú đích, liên kết tới ghi chú không còn có noteId null, bỏ liên kết về chính nó', () async {
    final i = await index();
    expect([for (final l in i.linksIn('n1')) (l.title, l.noteId)], [('Retro sprint', 'n2'), ('Bản đã xóa', null)]);
    expect(i.linksIn('n2').map((l) => l.noteId).toList(), ['n1']);
    expect(i.linksIn('zz'), isEmpty);
  });

  test('backlinksTo: ghi chú nhắc tới đích, kể cả trong ô bảng; bỏ chính nó; sắp theo tiêu đề', () async {
    final i = await index();
    expect(i.backlinksTo('n1').map((b) => b.noteId).toList(), ['n3', 'n2']);
    expect(i.backlinksTo('n3'), isEmpty);
    expect(i.backlinksTo('zz'), isEmpty);
  });
}
