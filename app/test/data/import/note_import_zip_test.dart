import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:best_note/data/db/note_record.dart';
import 'package:best_note/data/export/json_export.dart';
import 'package:best_note/data/export/workspace_archive.dart';
import 'package:best_note/data/export/zip_store.dart';
import 'package:best_note/data/import/note_import.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/models/tag.dart';
import 'package:flutter_test/flutter_test.dart';

/// Q286: nhập thẳng gói zip do app xuất.
Uint8List bytes(String s) => Uint8List.fromList(utf8.encode(s));

ArchiveFile file(String path, String text) => ArchiveFile(path, bytes(text));

/// Zip tự dựng (nén deflate, cờ tùy ý, kích thước khai tùy ý) để thử tệp mà `zipStore` không tạo ra được.
Uint8List zip(List<(String, Uint8List)> files, {int flags = 0x0800, int method = 8, int? declaredSize}) {
  final out = BytesBuilder(), central = BytesBuilder();
  Uint8List u16(int v) => Uint8List.fromList([v & 0xff, (v >> 8) & 0xff]);
  Uint8List u32(int v) => Uint8List.fromList([v & 0xff, (v >> 8) & 0xff, (v >> 16) & 0xff, (v >> 24) & 0xff]);
  for (final (name, data) in files) {
    final body = method == 8 ? Uint8List.fromList(ZLibCodec(raw: true).encode(data)) : data;
    final n = utf8.encode(name), offset = out.length, size = declaredSize ?? data.length;
    for (final part in [u32(0x04034b50), u16(20), u16(flags), u16(method), u32(0), u32(crc32(data)), u32(body.length), u32(size), u16(n.length), u16(0)]) {
      out.add(part);
    }
    out.add(n);
    out.add(body);
    for (final part in [u32(0x02014b50), u16(20), u16(20), u16(flags), u16(method), u32(0), u32(crc32(data)), u32(body.length), u32(size), u16(n.length), u16(0), u16(0), u16(0), u16(0), u32(0), u32(offset)]) {
      central.add(part);
    }
    central.add(n);
  }
  final at = out.length, cd = central.toBytes();
  out.add(cd);
  for (final part in [u32(0x06054b50), u16(0), u16(0), u16(files.length), u16(files.length), u32(cd.length), u32(at), u16(0)]) {
    out.add(part);
  }
  return out.toBytes();
}

Matcher fails(ImportError e) => throwsA(isA<ImportException>().having((x) => x.error, 'error', e));

WorkspaceExport workspace() => WorkspaceExport(workspaceName: 'Nhà', exportedAt: DateTime.utc(2026, 12, 26), tags: const [
      Tag(id: 'g', name: 'gấp', colorIndex: 4, count: 0),
    ], notes: [
      NoteRecord(doc: const NoteDocument(id: 'a', title: 'Một', blocks: [DocBlock(id: 'b', kind: DocBlockKind.paragraph, text: 'chữ 日本')]), updatedAt: DateTime.utc(2026, 12, 26), colorIndex: 3, icon: 'star', tagIds: const ['g']),
      NoteRecord(doc: const NoteDocument(id: 'x', title: 'Đã xóa', blocks: []), updatedAt: DateTime.utc(2026, 12, 26), deletedAt: DateTime.utc(2026, 12, 1)),
    ]);

void main() {
  test('gói app xuất có JSON: đọc du-lieu.json (giữ màu, biểu tượng, thẻ)', () {
    final z = zipStore(buildArchive(workspace(), include: const ExportInclude(), format: ExportFormat.both));
    final p = parseNoteImport('nha.zip', z);
    final n = p.notes.single;
    expect((n.title, n.colorIndex, n.icon, n.tags.single.name, p.trashed), ('Một', 3, 'star', 'gấp', 1));
  });

  test('gói chỉ có Markdown: mỗi tệp một ghi chú; thư mục thung-rac không nhập', () {
    final z = zipStore(buildArchive(workspace(), include: const ExportInclude(), format: ExportFormat.readable));
    final p = parseNoteImport('nha.zip', z);
    expect([for (final n in p.notes) n.title], ['Một']);
    expect(p.notes.single.tags.single.name, 'gấp');
    expect(p.trashed, 1);
  });

  test('gói người dùng nén lại (deflate) vẫn đọc được', () {
    final p = parseNoteImport('a.zip', zip([('doc-ghi-chu/a.md', bytes('# A\n\nx\n')), ('thu-muc/b.markdown', bytes('# B\n'))]));
    expect([for (final n in p.notes) n.title], ['A', 'B']);
  });

  test('đường dẫn có ".." hoặc tuyệt đối bị bỏ qua', () {
    final p = parseNoteImport('a.zip', zipStore([file('../x.md', '# Ra ngoài'), file('/etc/y.md', '# Tuyệt đối'), file('a\\..\\b.md', '# Win'), file('ok.md', '# Được')]));
    expect([for (final n in p.notes) n.title], ['Được']);
  });

  test('zip bom: dung lượng sau giải nén bị chặn dù tệp khai nhỏ; quá nhiều tệp bị chặn', () {
    final bomb = Uint8List(maxImportUnzippedBytes + 1);
    final z = zip([('a.md', bomb)], declaredSize: 10);
    expect(z.length, lessThan(maxImportBytes), reason: 'gói nhỏ nhưng nở lớn');
    expect(() => parseNoteImport('a.zip', z), fails(ImportError.tooLarge));
    expect(() => parseNoteImport('a.zip', zipStore([for (var i = 0; i <= maxImportZipEntries; i++) file('n$i.txt', '')])), fails(ImportError.tooMany));
    expect(() => parseNoteImport('a.zip', zipStore([for (var i = 0; i <= maxImportNotes; i++) file('n$i.md', '# $i')])), fails(ImportError.tooMany));
  });

  test('zip có mật khẩu, hỏng hoặc không có gì đọc được: báo rõ', () {
    expect(() => parseNoteImport('a.zip', zip([('a.md', bytes('# A'))], flags: 0x0801)), fails(ImportError.encrypted));
    expect(() => parseNoteImport('a.zip', bytes('khong phai zip')), fails(ImportError.broken));
    final ok = zipStore([file('a.md', '# A')]);
    expect(() => parseNoteImport('a.zip', Uint8List.sublistView(ok, 0, ok.length - 5)), fails(ImportError.broken));
    expect(() => parseNoteImport('a.zip', zip([('a.md', bytes('# A'))], method: 12)), fails(ImportError.broken));
    expect(() => parseNoteImport('a.zip', zipStore([file('anh.png', 'x')])), fails(ImportError.empty));
    expect(() => parseNoteImport('a.zip', zipStore([file('du-lieu.json', '{'), file('a.md', '# A')])), fails(ImportError.broken));
  });

  test('thư mục nén lại trên máy Mac: bỏ thư mục bọc ngoài và tệp phụ của hệ điều hành', () {
    final appleDouble = Uint8List.fromList([0, 5, 0x16, 7, 0xff, 0xfe]);
    final readable = [for (final f in buildArchive(workspace(), include: const ExportInclude(), format: ExportFormat.readable)) ('nha/${f.path}', f.bytes)];
    final p = parseNoteImport('nha.zip', zip([('nha/', Uint8List(0)), ...readable, ('__MACOSX/nha/doc-ghi-chu/._mot.md', appleDouble), ('nha/._x.md', appleDouble)]));
    expect(([for (final n in p.notes) n.title].join(), p.trashed), ('Một', 1));
    final both = [for (final f in buildArchive(workspace(), include: const ExportInclude(), format: ExportFormat.both)) ('nha/${f.path}', f.bytes)];
    expect(parseNoteImport('nha.zip', zip(both)).notes.single.icon, 'star', reason: 'vẫn tìm thấy du-lieu.json');
  });
}
