import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/models/folder.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/models/tag.dart';
import 'package:best_note/data/db/note_record.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// DB trong bộ nhớ, đóng khi test xong.
AppDatabase memoryDb() {
  final db = AppDatabase(NativeDatabase.memory());
  addTearDown(db.close);
  return db;
}

final t0 = DateTime.utc(2026, 10, 21, 7, 30);

NoteRecord note(String id, {String title = 'Họp kế hoạch', String folderId = '', List<DocBlock>? blocks, bool pinned = false, DateTime? updatedAt, List<String> tagIds = const [], int revision = 1, int colorIndex = 0}) => NoteRecord(
      doc: NoteDocument(id: id, title: title, folderId: folderId, revision: revision, blocks: blocks ?? [DocBlock(id: '$id-b1', kind: DocBlockKind.paragraph, text: 'Nội dung $id')]),
      updatedAt: updatedAt ?? t0,
      pinned: pinned,
      colorIndex: colorIndex,
      authorId: 'u1',
      tagIds: tagIds,
    );

Folder folder(String id, {String name = 'Họp hằng tuần', int colorIndex = 0}) => Folder(id: id, name: name, count: 0, colorIndex: colorIndex);
Tag tag(String id, String name, {int colorIndex = 0}) => Tag(id: id, name: name, colorIndex: colorIndex, count: 0);
