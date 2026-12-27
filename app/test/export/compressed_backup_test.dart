import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:best_note/data/db/note_record.dart';
import 'package:best_note/data/export/import_limits.dart';
import 'package:best_note/data/export/export_job.dart';
import 'package:best_note/data/export/json_export.dart';
import 'package:best_note/data/export/workspace_archive.dart';
import 'package:best_note/data/export/zip_store.dart';
import 'package:best_note/data/firebase/firestore_remote_gateway.dart' show FirestoreRemoteGateway;
import 'package:best_note/data/import/note_import.dart';
import 'package:best_note/data/import/zip_entries.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:flutter_test/flutter_test.dart';

/// Q359: gói xuất được nén; gói cũ không nén vẫn đọc được; hai trần của bộ nhập giữ nguyên.
final _now = DateTime.utc(2026, 12, 20);

ArchiveFile _file(String name, List<int> bytes) => ArchiveFile(name, Uint8List.fromList(bytes));

List<ZipEntry> _read(Uint8List zip) => readZipEntries(zip, maxEntries: 100000, onTooMany: () => fail('quá nhiều mục'));

WorkspaceExport _data(int notes, int chars) => WorkspaceExport(
      workspaceName: 'W',
      exportedAt: _now,
      notes: [for (var i = 0; i < notes; i++) NoteRecord(doc: NoteDocument(id: 'n$i', title: 'Ghi chú $i', blocks: [DocBlock(id: 'b$i', kind: DocBlockKind.paragraph, text: 'họp ' * (chars ~/ 4))]), updatedAt: _now)],
    );

ExportJob _job(WorkspaceExport data, {ExportFormat format = ExportFormat.both}) => (data: data, include: const ExportInclude(), format: format, hidden: const <String>{});

void main() {
  test('nén: đọc lại đúng từng byte, tên UTF-8, mục không nén được thì lưu nguyên', () {
    final random = Random(1);
    final noise = [for (var i = 0; i < 5000; i++) random.nextInt(256)];
    final files = [_file('ghi-chu/họp.md', utf8.encode('xin chào ' * 1000)), _file('nhieu.bin', noise), _file('rong.txt', const [])];
    final zip = zipCompressed(files);
    final entries = _read(zip);
    expect([for (final e in entries) e.name], [for (final f in files) f.path]);
    for (var i = 0; i < files.length; i++) {
      expect(entries[i].read(1 << 30), files[i].bytes, reason: files[i].path);
    }
    expect([for (final e in entries) e.method], [8, 0, 0]);
    expect(zip.length, lessThan(zipStore(files).length));
  });

  test('tệp xuất được nén và nhập lại đủ; gói cũ không nén vẫn nhập được', () {
    final data = _data(50, 2000);
    final files = buildArchive(data, include: const ExportInclude(), format: ExportFormat.both);
    final packed = zipExport(_job(data)), old = zipStore(files);
    expect(packed.length, lessThan(old.length ~/ 3));
    for (final zip in [packed, old]) {
      expect(parseNoteImport('x.zip', zip).notes, hasLength(50));
    }
  });

  test('số ước tính là cỡ tệp thật sẽ tạo', () {
    final data = _data(20, 4000);
    expect(analyzeExport(_job(data)).bytes, zipExport(_job(data)).length);
  });

  test('phần giải nén vượt 100 MB thì báo trước, đúng như bộ nhập sẽ từ chối', () {
    const perNote = FirestoreRemoteGateway.noteMaxBytes - 4096;
    for (final (notes, over) in [(maxImportUnzippedBytes ~/ perNote - 1, false), (maxImportUnzippedBytes ~/ perNote + 2, true)]) {
      for (final format in over ? ExportFormat.values : [ExportFormat.both]) { // dưới trần: một định dạng là đủ, mỗi lượt giải 100 MB mất nhiều giây
        final data = _data(notes, perNote * 4 ~/ 6); // "họp " là 6 byte cho 4 ký tự
        final job = _job(data, format: format);
        final issues = analyzeExport(job).issues;
        final zip = zipExport(job);
        expect(zip.length, lessThan(maxImportBytes), reason: 'trần 50 MB không chặn trước');
        expect([for (final i in issues) i.limit], over ? [ImportLimit.unzipped] : isEmpty, reason: '$notes ghi chú, ${format.name}');
        if (over) {
          expect(issues.single.max, maxImportUnzippedBytes ~/ (1024 * 1024));
          expect(() => parseNoteImport('x.zip', zip), throwsA(isA<ImportException>().having((e) => e.error, 'error', ImportError.tooLarge)));
        } else {
          expect(parseNoteImport('x.zip', zip).notes, hasLength(notes));
        }
      }
    }
  });

  test('vượt trần chỉ một chút thì số báo vẫn lớn hơn mức', () {
    const perNote = FirestoreRemoteGateway.noteMaxBytes - 4096;
    final count = maxImportUnzippedBytes ~/ perNote;
    int size(int chars) => buildArchive(_data(count, chars), include: const ExportInclude(), format: ExportFormat.json).firstWhere((f) => f.path == 'du-lieu.json').bytes.length;
    // Chỉnh độ dài để vượt trần chưa tới 1 MB.
    final chars = (perNote * 4 ~/ 6) + (maxImportUnzippedBytes + 300 * 1024 - size(perNote * 4 ~/ 6)) * 4 ~/ (6 * count);
    final over = size(chars) - maxImportUnzippedBytes;
    expect(over, inInclusiveRange(1, 1024 * 1024 - 1));
    final issue = analyzeExport(_job(_data(count, chars), format: ExportFormat.json)).issues.singleWhere((i) => i.limit == ImportLimit.unzipped);
    expect(issue.count, greaterThan(issue.max));
  });
}
