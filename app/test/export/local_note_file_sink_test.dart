import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:best_note/data/errors/err_code.dart';
import 'package:best_note/data/export/local_note_file_sink.dart';
import 'package:best_note/data/export/note_export.dart';
import 'package:best_note/data/export/note_file_sink.dart';
import 'package:best_note/data/export/safe_file_name.dart';
import 'package:best_note/data/fake/fake_file_share_gateway.dart';
import 'package:best_note/data/fake/fake_note_file_sink.dart';
import 'package:best_note/data/providers/export_providers.dart';
import 'package:best_note/data/providers/reminder_providers.dart' show releaseModeProvider;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

ExportedNote note(String name, {String body = 'xin chào'}) => ExportedNote(fileName: name, bytes: Uint8List.fromList(utf8.encode(body)), mimeType: 'text/markdown');

void main() {
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('sink_test'));
  tearDown(() => dir.deleteSync(recursive: true));

  group('safeExportFileName', () {
    test('giữ tên bình thường và đuôi', () => expect(safeExportFileName('ghi-chu.md'), 'ghi-chu.md'));
    test('bỏ phần đường dẫn / và \\', () {
      expect(safeExportFileName('a/b/c.md'), 'c.md');
      expect(safeExportFileName(r'..\..\evil.md'), 'evil.md');
      expect(safeExportFileName('/etc/passwd'), 'passwd');
    });
    test('.. và tên chỉ có dấu chấm → tên mặc định', () {
      expect(safeExportFileName('..'), 'export');
      expect(safeExportFileName('...'), 'export');
      expect(safeExportFileName(''), 'export');
      expect(safeExportFileName('a/'), 'export');
    });
    test('ký tự cấm và điều khiển thành "-"', () {
      expect(safeExportFileName('a<b>:c"d|e?f*g\u0000h.json'), 'a-b--c-d-e-f-g-h.json');
    });
    test('không bắt đầu bằng dấu chấm (tệp ẩn) và không kết thúc bằng dấu cách/chấm', () {
      expect(safeExportFileName('.hidden.md'), 'hidden.md');
      expect(safeExportFileName('x.md. '), 'x.md');
    });
    test('quá dài thì cắt phần tên, giữ đuôi', () {
      final n = safeExportFileName('${'a' * 300}.md');
      expect(n.length, lessThanOrEqualTo(100));
      expect(n.endsWith('.md'), isTrue);
    });
  });

  group('LocalNoteFileSink', () {
    test('ghi đúng tệp rồi chia sẻ một lần, nội dung đã có lúc chia sẻ', () async {
      final gw = FakeFileShareGateway();
      final sink = LocalNoteFileSink(gw, tempDir: () async => dir);
      expect(await sink.share(note('Ghi chú.md', body: 'nội dung')), isTrue);
      expect(gw.shares, hasLength(1));
      final s = gw.shares.single;
      expect(s.name, 'Ghi chú.md');
      expect(s.mimeType, 'text/markdown');
      expect(utf8.decode(s.bytesAtShare), 'nội dung');
      expect(File(s.path).parent.parent.path, dir.path); // thư mục con riêng của lần chia sẻ
    });
    test('tên nguy hiểm thành tên an toàn, tệp nằm trong thư mục tạm', () async {
      final gw = FakeFileShareGateway();
      final sink = LocalNoteFileSink(gw, tempDir: () async => dir);
      await sink.share(note('../../evil.md'));
      expect(gw.shares.single.name, 'evil.md');
      expect(File(gw.shares.single.path).parent.parent.path, dir.path);
    });
    test('xong thì xóa tệp tạm (không để nội dung ghi chú nằm lại)', () async {
      final gw = FakeFileShareGateway();
      await LocalNoteFileSink(gw, tempDir: () async => dir).share(note('a.md'));
      expect(dir.listSync(), isEmpty);
    });
    test('người dùng hủy chia sẻ → false, vẫn dọn tệp tạm', () async {
      final gw = FakeFileShareGateway()..succeed = false;
      expect(await LocalNoteFileSink(gw, tempDir: () async => dir).share(note('a.md')), isFalse);
      expect(dir.listSync(), isEmpty);
    });
    test('hai lần xuất cùng tên không đè nhau khi đang chia sẻ', () async {
      final gw = FakeFileShareGateway()..hold = true;
      final sink = LocalNoteFileSink(gw, tempDir: () async => dir);
      final a = sink.share(note('a.md', body: '1'));
      final b = sink.share(note('a.md', body: '2'));
      // Chờ theo điều kiện (không đoán thời gian): cả hai lần chia sẻ đã bắt đầu và đang bị giữ; quá 5 s thì để expect bên dưới báo lỗi.
      final waited = Stopwatch()..start();
      while (gw.shares.length < 2 && waited.elapsed < const Duration(seconds: 5)) {
        await Future<void>.delayed(const Duration(milliseconds: 5));
      }
      expect(gw.shares.map((s) => s.path).toSet(), hasLength(2));
      gw.release();
      await Future.wait([a, b]);
      expect(dir.listSync(), isEmpty);
    });
    test('lỗi ghi: báo ErrCode, không để lại tệp dở, không gọi chia sẻ', () async {
      final gw = FakeFileShareGateway();
      final sink = LocalNoteFileSink(gw, tempDir: () async => dir, writer: (f, bytes) async {
        await f.writeAsBytes(bytes.sublist(0, 2));
        throw const FileSystemException('disk full');
      });
      await expectLater(sink.share(note('a.md')), throwsA(isA<ExportFileException>().having((e) => e.message, 'message', ErrCode.exportWriteFailed.msg)));
      expect(dir.listSync(), isEmpty);
      expect(gw.shares, isEmpty);
    });
    test('không lấy được thư mục tạm cũng là lỗi ghi đã dịch', () async {
      final sink = LocalNoteFileSink(FakeFileShareGateway(), tempDir: () async => throw const FileSystemException('no dir'));
      await expectLater(sink.share(note('a.md')), throwsA(isA<ExportFileException>()));
    });
    test('ExportFileException.toString là thông báo', () => expect(ExportFileException('x').toString(), 'x'));
    test('plugin chia sẻ lỗi: dọn tệp tạm rồi báo lỗi', () async {
      final gw = FakeFileShareGateway()..throwOnShare = true;
      await expectLater(LocalNoteFileSink(gw, tempDir: () async => dir).share(note('a.md')), throwsA(isA<ExportFileException>()));
      expect(dir.listSync(), isEmpty);
    });
  });

  group('provider', () {
    test('release: dịch vụ thật, không null và không phải bản giả', () {
      final c = ProviderContainer(overrides: [releaseModeProvider.overrideWithValue(true), fileShareGatewayProvider.overrideWithValue(FakeFileShareGateway())]);
      addTearDown(c.dispose);
      expect(c.read(noteFileSinkProvider), isA<LocalNoteFileSink>());
    });
    test('debug/test: vẫn là bản giả', () {
      final c = ProviderContainer(overrides: [releaseModeProvider.overrideWithValue(false)]);
      addTearDown(c.dispose);
      expect(c.read(noteFileSinkProvider), isA<FakeNoteFileSink>());
    });
  });
}
