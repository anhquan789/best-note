import 'package:best_note/data/db/note_record.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/notes/note_actions.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('nhân đôi ghi chú giữ màu và biểu tượng', () {
    final src = NoteRecord(doc: const NoteDocument(id: 'n1', title: 'Họp', revision: 3, blocks: []), updatedAt: DateTime.utc(2026, 12, 4), colorIndex: 5, icon: 'flag');
    var n = 0;
    final copy = duplicateNote(src, newId: () => 'x${n++}', now: DateTime.utc(2026, 12, 5), actorId: 'u1');
    expect((copy.colorIndex, copy.icon), (5, 'flag'));
  });
}
