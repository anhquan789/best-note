import 'dart:convert';
import 'dart:typed_data';

import 'package:best_note/data/db/note_record.dart';
import 'package:best_note/data/export/json_export.dart';
import 'package:best_note/data/import/note_import.dart';
import 'package:best_note/data/models/folder.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/notes_providers.dart';
import 'package:best_note/data/providers/import_providers.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Q290: nhập từ gói xuất giữ thư mục.
NoteRecord rec(String id, String title, String folderId) => NoteRecord(
      doc: NoteDocument(id: id, title: title, folderId: folderId, blocks: const [DocBlock(id: 'b', kind: DocBlockKind.paragraph, text: 'chữ')]),
      updatedAt: DateTime.utc(2026, 12, 26),
    );

Uint8List export(List<Folder> folders, List<NoteRecord> notes) =>
    Uint8List.fromList(utf8.encode(exportJson(WorkspaceExport(workspaceName: 'Cũ', exportedAt: DateTime.utc(2026, 12, 26), folders: folders, notes: notes))));

Folder folder(String id, String name, [int color = 0]) => Folder(id: id, name: name, count: 0, colorIndex: color);

final sample = export(
  [folder('a', 'Khách hàng', 4), folder('b', '  HỌP ', 2), folder('c', 'Rỗng', 1)],
  [rec('1', 'Một', 'a'), rec('2', 'Hai', 'b'), rec('3', 'Ba', 'a'), rec('4', 'Lẻ', ''), rec('5', 'Mất', 'khong-co')],
);

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('tên thư mục đi theo ghi chú, được làm sạch: cắt khoảng trắng, tối đa 40 ký tự, màu lạ về 0, tên rỗng bỏ', () {
    final p = parseNoteImport('du-lieu.json', export(
      [folder('a', '  ${'x' * 60}  ', 99), folder('b', '   ')],
      [rec('1', 'Một', 'a'), rec('2', 'Hai', 'b'), rec('3', 'Ba', 'khong-co')],
    ));
    expect((p.notes[0].folder!.name, p.notes[0].folder!.colorIndex), ('x' * 40, 0));
    expect(p.notes[1].folder, isNull);
    expect(p.notes[2].folder, isNull);
  });

  Future<ProviderContainer> boot() async {
    final c = ProviderContainer(overrides: [useLocalDataProvider.overrideWithValue(true)]);
    addTearDown(c.dispose);
    return c;
  }

  Future<Map<String, String>> where(ProviderContainer c) async {
    final db = c.read(appDatabaseProvider);
    final names = {for (final f in await db.folders.all()) f.id: f.name};
    return {for (final n in await db.notes.listActive()) n.doc.title: names[n.doc.folderId] ?? ''};
  }

  test('nhập: trùng tên (không phân biệt hoa thường) dùng thư mục đang có, chưa có thì tạo cùng màu; thư mục rỗng trong bản sao lưu cũng được tạo (Q353)', () async {
    final c = await boot();
    final db = c.read(appDatabaseProvider);
    await db.folders.insert(folder('san-co', 'Họp', 0));
    final importer = c.read(noteImporterProvider);
    final preview = parseNoteImport('du-lieu.json', sample);
    expect(await importer.newFolderCount(preview), 2);
    final result = await importer.run(preview);
    expect(await where(c), {'Một': 'Khách hàng', 'Hai': 'Họp', 'Ba': 'Khách hàng', 'Lẻ': '', 'Mất': ''});
    final all = await db.folders.all();
    expect([for (final f in all) f.name]..sort(), ['Họp', 'Khách hàng', 'Rỗng']);
    expect(all.firstWhere((f) => f.name == 'Khách hàng').colorIndex, 4);
    expect(result.createdFolderIds, hasLength(2));
  });

  test('Hoàn tác gỡ thư mục do lượt đó tạo, giữ thư mục có sẵn', () async {
    final c = await boot();
    final db = c.read(appDatabaseProvider);
    await db.folders.insert(folder('san-co', 'Họp', 0));
    final importer = c.read(noteImporterProvider);
    await importer.undo(await importer.run(parseNoteImport('du-lieu.json', sample)));
    expect([for (final f in await db.folders.all()) f.name], ['Họp']);
  });

  test('Hoàn tác không gỡ thư mục mới đã có ghi chú khác (kể cả ghi chú đó đang ở thùng rác)', () async {
    for (final trashed in [false, true]) {
      final c = await boot();
      final db = c.read(appDatabaseProvider);
      final importer = c.read(noteImporterProvider);
      final result = await importer.run(parseNoteImport('du-lieu.json', sample));
      final made = (await db.folders.all()).firstWhere((f) => f.name == 'Khách hàng');
      await db.notes.insert(rec('khac-$trashed', 'Của tôi', made.id));
      if (trashed) await c.read(noteActionsRepositoryProvider).trash('khac-$trashed');
      await importer.undo(result);
      expect([for (final f in await db.folders.all()) f.name], ['Khách hàng'], reason: 'trashed=$trashed');
    }
  });
}
