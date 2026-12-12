import 'dart:convert';
import 'dart:typed_data';

import 'package:best_note/data/db/note_record.dart';
import 'package:best_note/data/export/json_export.dart';
import 'package:best_note/data/export/workspace_archive.dart';
import 'package:best_note/data/export/zip_store.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/models/tag.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/zip_reader.dart';

NoteRecord note(String id, String title, String body, {List<String> tags = const [], DateTime? trashed}) => NoteRecord(
      doc: NoteDocument(id: id, title: title, blocks: [DocBlock(id: '$id-b', kind: DocBlockKind.paragraph, text: body)]),
      updatedAt: DateTime.utc(2026, 12, 1),
      tagIds: tags,
      deletedAt: trashed,
    );

final export = WorkspaceExport(
  workspaceName: 'Studio Hoa Mai',
  exportedAt: DateTime.utc(2026, 12, 7, 3),
  tags: [Tag(id: 't1', name: 'khách', colorIndex: 0, count: 0)],
  notes: [note('n1', 'Họp quý 4', 'Mục tiêu beta', tags: ['t1']), note('n2', 'Mật khẩu wifi', 'BÍ-MẬT-12345'), note('n3', 'Đã xóa', 'cũ', trashed: DateTime.utc(2026, 11, 30))],
  events: [CalendarEvent.timed(id: 'e1', title: 'Phỏng vấn', startUtc: DateTime.utc(2026, 11, 3, 3), endUtc: DateTime.utc(2026, 11, 3, 4), tz: 'Asia/Ho_Chi_Minh')],
);

String text(ArchiveFile f) => utf8.decode(f.bytes);

/// SCR-SET-EXPORT: gói xuất không gian (chỉ Chủ sở hữu, chạy trên máy).
void main() {
  group('buildArchive', () {
    test('dễ đọc: mỗi ghi chú một tệp .md, lịch một tệp .ics, có README', () {
      final f = buildArchive(export, include: const ExportInclude(), format: ExportFormat.readable);
      final names = f.map((x) => x.path).toList();
      expect(names, containsAll(['doc-ghi-chu/hop-quy-4.md', 'lich/su-kien.ics', 'DOC-TOI-DAY.txt']));
      expect(names.any((n) => n.endsWith('.json')), isFalse);
      expect(text(f.firstWhere((x) => x.path == 'doc-ghi-chu/hop-quy-4.md')), contains('Mục tiêu beta'));
      expect(text(f.firstWhere((x) => x.path == 'doc-ghi-chu/hop-quy-4.md')), contains('khách'));
      expect(text(f.firstWhere((x) => x.path == 'lich/su-kien.ics')), contains('Phỏng vấn'));
    });

    test('JSON: một tệp du-lieu.json đọc lại được bằng importJson', () {
      final f = buildArchive(export, include: const ExportInclude(), format: ExportFormat.json);
      expect(f.map((x) => x.path), contains('du-lieu.json'));
      expect(f.any((x) => x.path.endsWith('.md')), isFalse);
      final back = importJson(text(f.firstWhere((x) => x.path == 'du-lieu.json')));
      expect(back.notes.length, 3);
    });

    test('cả hai: có cả .md, .ics và .json', () {
      final names = buildArchive(export, include: const ExportInclude(), format: ExportFormat.both).map((x) => x.path);
      expect(names, containsAll(['doc-ghi-chu/hop-quy-4.md', 'lich/su-kien.ics', 'du-lieu.json']));
    });

    test('ghi chú trong thùng rác nằm riêng thư mục thung-rac', () {
      final names = buildArchive(export, include: const ExportInclude(), format: ExportFormat.readable).map((x) => x.path);
      expect(names, contains('thung-rac/da-xoa.md'));
    });

    test('bỏ "Ghi chú" thì không có ghi chú; bỏ "Sự kiện" thì không có lịch', () {
      final a = buildArchive(export, include: const ExportInclude(notes: false), format: ExportFormat.both).map((x) => x.path);
      expect(a.any((n) => n.endsWith('.md')), isFalse);
      expect(a, contains('lich/su-kien.ics'));
      final b = buildArchive(export, include: const ExportInclude(events: false), format: ExportFormat.both).map((x) => x.path);
      expect(b.any((n) => n.endsWith('.ics')), isFalse);
    });

    test('tên tệp trùng tiêu đề thì thêm số, không ghi đè', () {
      final e = WorkspaceExport(workspaceName: 'A', exportedAt: DateTime.utc(2026), notes: [note('a', 'Họp', '1'), note('b', 'Họp', '2'), note('c', 'Họp', '3')]);
      final names = buildArchive(e, include: const ExportInclude(), format: ExportFormat.readable).map((x) => x.path).where((n) => n.startsWith('doc-ghi-chu/')).toList();
      expect(names, ['doc-ghi-chu/hop.md', 'doc-ghi-chu/hop-2.md', 'doc-ghi-chu/hop-3.md']);
    });

    test('ghi chú khóa ẩn xem trước: KHÔNG lộ nội dung ở bất kỳ tệp nào, kể cả JSON và tên tệp', () {
      final f = buildArchive(export, include: const ExportInclude(), format: ExportFormat.both, hiddenNoteIds: {'n2'});
      for (final x in f) {
        expect(x.path.contains('mat-khau'), isFalse, reason: x.path);
        expect(text(x).contains('BÍ-MẬT-12345'), isFalse, reason: x.path);
        expect(text(x).contains('Mật khẩu wifi'), isFalse, reason: x.path);
      }
      expect(f.map((x) => x.path), contains('doc-ghi-chu/ghi-chu-da-khoa.md'));
      expect(text(f.firstWhere((x) => x.path == 'doc-ghi-chu/hop-quy-4.md')), contains('Mục tiêu beta'));
    });

    test('README nói rõ số ghi chú bị che và không gồm thông tin thành viên', () {
      final f = buildArchive(export, include: const ExportInclude(), format: ExportFormat.readable, hiddenNoteIds: {'n2'});
      final readme = text(f.firstWhere((x) => x.path == 'DOC-TOI-DAY.txt'));
      expect(readme, contains('Studio Hoa Mai'));
      expect(readme, contains('1 ghi chú'));
      expect(readme, contains('khóa'));
    });
  });

  group('tên tệp và kích thước', () {
    test('archiveName: tên không gian bỏ dấu + ngày', () {
      expect(archiveName('Studio Hoa Mai', DateTime.utc(2026, 12, 7)), 'studio-hoa-mai-2026-12-07.zip');
      expect(archiveName('???', DateTime.utc(2026, 1, 2)), 'khong-gian-2026-01-02.zip');
    });
    test('ước lượng = tổng byte các tệp', () {
      final f = buildArchive(export, include: const ExportInclude(), format: ExportFormat.both);
      expect(estimateArchiveBytes(f), f.fold<int>(0, (s, x) => s + x.bytes.length));
    });
    test('formatSize', () {
      expect(formatSize(500), '500 B');
      expect(formatSize(2048), '2,0 KB');
      expect(formatSize(5 * 1024 * 1024), '5,0 MB');
    });
  });

  group('zipStore', () {
    test('tệp zip hợp lệ: chữ ký, số mục, CRC và nội dung đọc lại đúng', () {
      final files = [ArchiveFile('a.txt', Uint8List.fromList(utf8.encode('xin chào'))), ArchiveFile('thu-muc/b.md', Uint8List.fromList(utf8.encode('# B')))];
      final zip = zipStore(files);
      final bd = ByteData.sublistView(zip);
      expect(bd.getUint32(0, Endian.little), 0x04034b50);
      expect(bd.getUint32(zip.length - 22, Endian.little), 0x06054b50);
      expect(bd.getUint16(zip.length - 22 + 10, Endian.little), 2);
      final back = unzipStore(zip);
      expect(back.map((e) => e.path).toList(), ['a.txt', 'thu-muc/b.md']);
      expect(utf8.decode(back.first.bytes), 'xin chào');
    });
    test('crc32 chuẩn ("123456789" → cbf43926)', () => expect(crc32(Uint8List.fromList(utf8.encode('123456789'))), 0xcbf43926));
    test('zip rỗng vẫn hợp lệ', () => expect(unzipStore(zipStore(const [])), isEmpty));
    test('tệp hỏng bị từ chối', () => expect(() => unzipStore(Uint8List.fromList([1, 2, 3])), throwsFormatException));
  });
}
