import 'dart:convert';
import 'dart:typed_data';

import 'package:best_note/data/db/note_record.dart';
import 'package:best_note/data/export/json_export.dart';
import 'package:best_note/data/export/workspace_archive.dart' show lockedNoteTitle;
import 'package:best_note/data/import/note_import.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/models/tag.dart';
import 'package:flutter_test/flutter_test.dart';

/// Q283: đọc tệp nhập (Markdown hoặc JSON do app xuất).
Uint8List bytes(String s) => Uint8List.fromList(utf8.encode(s));

NoteRecord rec(String id, String title, {List<DocBlock>? blocks, int color = 0, String icon = '', List<String> tags = const [], DateTime? deleted}) => NoteRecord(
      doc: NoteDocument(id: id, title: title, blocks: blocks ?? const [DocBlock(id: 'b', kind: DocBlockKind.paragraph, text: 'chữ')]),
      updatedAt: DateTime.utc(2026, 12, 26),
      colorIndex: color,
      icon: icon,
      tagIds: tags,
      deletedAt: deleted,
    );

String export(List<NoteRecord> notes, {List<Tag> tags = const []}) => exportJson(WorkspaceExport(workspaceName: 'Nhà', exportedAt: DateTime.utc(2026, 12, 26), notes: notes, tags: tags));

Matcher fails(ImportError e) => throwsA(isA<ImportException>().having((x) => x.error, 'error', e));

void main() {
  test('Markdown: một ghi chú; tiêu đề, khối, thẻ; thiếu tiêu đề thì lấy tên tệp; ảnh được báo là không nhập', () {
    final p = parseNoteImport('Họp.md', bytes('\uFEFF# Kế hoạch\n\n> thẻ: gấp, 日本\n\nĐoạn\n\n- [x] Xong\n\n![sơ đồ](a.png)\n'));
    final n = p.notes.single;
    expect((n.title, [for (final t in n.tags) t.name].join(',')), ('Kế hoạch', 'gấp,日本'));
    expect(n.blocks.map((b) => b.kind), containsAll([DocBlockKind.paragraph, DocBlockKind.task]));
    expect(p.images, 1);
    expect(parseNoteImport('Đi chợ.markdown', bytes('rau\n')).notes.single.title, 'Đi chợ');
  });

  test('JSON do app xuất: giữ màu, biểu tượng, thẻ (tên và màu); bỏ thùng rác và ghi chú đã khóa; đếm phần không nhập', () {
    final json = export([
      rec('a', 'Một', color: 3, icon: 'star', tags: ['g']),
      rec('b', 'Đã xóa', deleted: DateTime.utc(2026, 12, 1)),
      rec('c', lockedNoteTitle, blocks: const []),
    ], tags: const [Tag(id: 'g', name: 'gấp', colorIndex: 4, count: 0)]);
    final p = parseNoteImport('du-lieu.json', bytes(json));
    final n = p.notes.single;
    expect((n.title, n.colorIndex, n.icon), ('Một', 3, 'star'));
    expect([for (final t in n.tags) (t.name, t.colorIndex)], [('gấp', 4)]);
    expect((p.trashed, p.locked, p.events.length, p.tasks.length, p.templates.length), (1, 1, 0, 0, 0));
  });

  test('khối không đọc được và ghi chú quá lớn được báo, không nhập', () {
    final root = jsonDecode(export([rec('a', 'Một'), rec('b', 'To', blocks: [DocBlock(id: 'b', kind: DocBlockKind.paragraph, text: 'x' * (900 * 1024))])])) as Map<String, Object?>;
    ((root['notes']! as List).first['blocks'] as List).add({'kind': 'paragraph', 'text': 'khối hỏng: thiếu mã'});
    final p = parseNoteImport('x.json', bytes(jsonEncode(root)));
    expect((p.notes.length, p.badBlocks, p.tooLarge), (1, 1, 1));
  });

  test('tệp quá lớn, sai loại, hỏng, không có gì để nhập: lỗi rõ', () {
    expect(() => parseNoteImport('a.md', Uint8List(maxImportBytes + 1)), fails(ImportError.tooLarge));
    expect(() => parseNoteImport('a.pdf', bytes('x')), fails(ImportError.wrongType));
    expect(() => parseNoteImport('a.json', bytes('{')), fails(ImportError.broken));
    expect(() => parseNoteImport('a.json', bytes('{"format":"khac"}')), fails(ImportError.broken));
    expect(() => parseNoteImport('a.md', Uint8List.fromList([0xC3, 0x28])), fails(ImportError.broken));
    expect(() => parseNoteImport('a.md', bytes('  \n')), fails(ImportError.empty));
    expect(() => parseNoteImport('a.json', bytes(export([]))), fails(ImportError.empty));
  });

  test('tệp không tin cậy: biểu tượng lạ, màu ngoài dải, tên thẻ rỗng hoặc quá dài được làm sạch', () {
    final json = export([
      rec('a', 'Một', color: 99, icon: '../lạ', tags: ['g', 'r']),
      rec('b', 'Hai', color: -3, icon: 'star'),
    ], tags: [Tag(id: 'g', name: '  ${'dài' * 20}  ', colorIndex: 42, count: 0), const Tag(id: 'r', name: '   ', colorIndex: 1, count: 0)]);
    final p = parseNoteImport('du-lieu.json', bytes(json));
    expect([for (final n in p.notes) (n.colorIndex, n.icon)].toString(), '[(0, ), (0, star)]');
    final tag = p.notes.first.tags.single;
    expect((tag.name.length, tag.colorIndex), (24, 0));
  });

  test('quá số ghi chú mỗi lần: báo rõ, không nhập một phần', () {
    List<NoteRecord> many(int n) => [for (var i = 0; i < n; i++) rec('n$i', 'G $i')];
    expect(parseNoteImport('a.json', bytes(export(many(maxImportNotes)))).notes, hasLength(maxImportNotes));
    expect(() => parseNoteImport('a.json', bytes(export(many(maxImportNotes + 1)))), fails(ImportError.tooMany));
  });

  test('tệp lớn đọc ở luồng khác: cùng kết quả, lỗi vẫn là ImportException', () async {
    final big = '# To\n\n${'${'dòng chữ dài ' * 12}\n\n' * 1500}';
    expect(bytes(big).length, greaterThan(importIsolateThreshold));
    expect((await readNoteImport('a.md', bytes(big))).notes.single.title, 'To');
    await expectLater(readNoteImport('a.json', bytes('{${' ' * importIsolateThreshold}')), fails(ImportError.broken));
  });
}
