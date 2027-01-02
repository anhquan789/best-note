import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/note_record.dart';
import 'package:best_note/data/models/note_attachment.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

final _t0 = DateTime.utc(2026, 5, 1);

Future<void> _note(AppDatabase db, String id, Map<String, String> files) async {
  await db.notes.insert(NoteRecord(doc: NoteDocument(id: id, title: id, revision: 1, blocks: const []), updatedAt: _t0, authorId: 'u1', colorIndex: 0));
  for (final f in files.entries) {
    await db.attachments.insert(NoteAttachment(id: f.key, noteId: id, name: f.key, sizeBytes: 1, addedBy: 'u1', addedAt: _t0, status: AttachmentStatus.values.first, localPath: f.value));
  }
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AppDatabase base, shared;
  late List<String> removed;

  setUp(() async {
    base = AppDatabase(NativeDatabase.memory(), workspaceId: 'p_u1');
    addTearDown(base.close);
    shared = AppDatabase.view(base, 'w1');
    removed = [];
    await _note(shared, 's1', {'a1': '/t/chi-cua-nhom.pdf', 'a2': '/t/dung-chung.pdf', 'a3': ''});
    await _note(base, 'p1', {'b1': '/t/dung-chung.pdf', 'b2': '/t/ca-nhan.pdf'});
  });

  test('dọn không gian: xóa tệp chỉ không gian đó dùng, sau khi giao dịch đã xong', () async {
    var rowsAtRemoval = -1;
    await base.purgeWorkspace('w1', removeFiles: (paths) async {
      rowsAtRemoval = (await shared.attachments.forNote('s1')).length;
      removed.addAll(paths);
    });
    expect(removed, ['/t/chi-cua-nhom.pdf']);
    expect(rowsAtRemoval, 0);
    expect(await base.attachments.forNote('p1'), hasLength(2));
  });

  test('lỗi xóa tệp không làm hỏng việc dọn', () async {
    await base.purgeWorkspace('w1', removeFiles: (_) async => throw StateError('tệp đang khóa'));
    expect(await shared.notes.byId('s1'), isNull);
    expect(await shared.attachments.forNote('s1'), isEmpty);
  });

  test('không truyền hàm xóa: chỉ dọn DB; không gian không có tệp thì không gọi', () async {
    await base.purgeWorkspace('w1');
    expect(await shared.notes.byId('s1'), isNull);
    await base.purgeWorkspace('w9', removeFiles: (p) async => removed.addAll(p));
    expect(removed, isEmpty);
  });
}
