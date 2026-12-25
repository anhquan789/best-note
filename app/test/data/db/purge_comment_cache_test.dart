import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/note_record.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

final _t0 = DateTime.utc(2026, 5, 1);

/// Q216: xóa hẳn ghi chú phải gỡ luôn bình luận đã lưu (`comment_cache`) trong cùng giao dịch; ghi chú khác và không gian khác giữ nguyên.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AppDatabase base, shared;

  setUp(() {
    base = AppDatabase(NativeDatabase.memory(), workspaceId: 'p_u1');
    addTearDown(base.close);
    shared = AppDatabase.view(base, 'w1');
  });

  Future<void> note(AppDatabase db, String id, {DateTime? deletedAt}) async {
    await db.notes.insert(NoteRecord(doc: NoteDocument(id: id, title: id, revision: 1, blocks: const []), updatedAt: _t0, authorId: 'u1', colorIndex: 0, deletedAt: deletedAt, deletedBy: deletedAt == null ? '' : 'u1'));
    await db.comments.put(id, 'c-$id', {'body': 'riêng tư của $id', 'at': _t0});
  }

  Future<Set<String>> cached(AppDatabase db, List<String> ids) async => {
        for (final id in ids)
          if ((await db.comments.load(id)).isNotEmpty) id,
      };

  test('xóa hẳn một ghi chú gỡ bình luận đã lưu của nó, giữ của ghi chú khác và của không gian khác', () async {
    await note(base, 'a');
    await note(base, 'b');
    await note(shared, 's'); // không gian khác (mã ghi chú là khóa chính toàn cục)
    expect(await base.notes.purge('a'), 1);
    expect(await cached(base, ['a', 'b']), {'b'});
    expect(await cached(shared, ['s']), {'s'}, reason: 'không gian khác không bị đụng');
  });

  test('dọn thùng rác quá hạn gỡ bình luận của đúng các ghi chú bị xóa', () async {
    await note(base, 'old', deletedAt: _t0);
    await note(base, 'new', deletedAt: _t0.add(const Duration(days: 40)));
    await note(base, 'live');
    await note(shared, 'old2', deletedAt: _t0);
    expect(await base.notes.purgeTrashedBefore(_t0.add(const Duration(days: 30))), 1);
    expect(await cached(base, ['old', 'new', 'live']), {'new', 'live'});
    expect(await cached(shared, ['old2']), {'old2'});
  });

  test('xóa hẳn ghi chú không có bình luận vẫn chạy bình thường; ghi chú không tồn tại trả 0 và không đụng bình luận mồ côi của ghi chú khác', () async {
    await base.notes.insert(NoteRecord(doc: NoteDocument(id: 'x', title: 'x', revision: 1, blocks: const []), updatedAt: _t0, authorId: 'u1', colorIndex: 0));
    expect(await base.notes.purge('x'), 1);
    await base.comments.put('other', 'c', {'body': 'y', 'at': _t0});
    expect(await base.notes.purge('khong-co'), 0);
    expect(await cached(base, ['other']), {'other'});
  });
}
