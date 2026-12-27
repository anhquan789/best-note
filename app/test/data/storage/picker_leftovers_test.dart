import 'dart:async';
import 'dart:io';

import 'package:best_note/core/router/guards.dart';
import 'package:best_note/data/export/export_leftovers.dart';
import 'package:best_note/data/import/note_import.dart';
import 'package:best_note/data/providers/attachments_providers.dart';
import 'package:best_note/data/providers/export_providers.dart';
import 'package:best_note/data/providers/import_providers.dart';
import 'package:best_note/data/providers/reminder_providers.dart' show releaseModeProvider;
import 'package:best_note/data/repositories/file_picker_service.dart';
import 'package:best_note/data/storage/file_picker_plugin.dart';
import 'package:best_note/data/storage/local_file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Q334: bản chép của tệp người dùng chọn (thường là toàn bộ ghi chú) không được nằm lại; tệp gốc không bao giờ bị đụng.
late Directory _root, _cache, _tmp, _store, _mine;

File _put(Directory d, String path, [String body = '# Ghi chú']) => File('${d.path}/$path')
  ..createSync(recursive: true)
  ..writeAsStringSync(body);

Set<String> _files(Directory d) => d.existsSync() ? {for (final f in d.listSync(recursive: true).whereType<File>()) f.path.substring(d.path.length + 1)} : {};

/// Bộ chọn như của Android / iOS: trả đường dẫn của bản chép nó vừa tạo, hoặc chỉ luồng byte.
FilePickerPlugin _plugin(List<NativePick> Function() picks) => FilePickerPlugin(native: ({required images, required multiple}) async => picks(), cacheDir: () async => _cache, spoolDir: () async => _tmp);

NativePick _copy(Directory d, String path) => (name: path.split('/').last, path: _put(d, path).path, bytes: () => const Stream<List<int>>.empty());

LocalFilePickerService _service(FilePickerPlugin raw) => LocalFilePickerService(raw: raw, storeDir: () async => _store, newId: () => 'id');

ProviderContainer _app(FilePickerService picker) {
  final c = ProviderContainer(overrides: [filePickerProvider.overrideWithValue(picker), releaseModeProvider.overrideWithValue(true), exportTempDirProvider.overrideWithValue(() async => _cache), pickerSpoolDirProvider.overrideWithValue(() async => _tmp)]);
  addTearDown(c.dispose);
  return c;
}

Future<void> _settle() => Future<void>.delayed(const Duration(milliseconds: 100));

/// Việc xóa chạy nền; máy đang tải nặng (CI) có thể quá 100 ms. Đợi tới khi [done] đúng, tối đa 10 giây; phép kiểm vẫn ở `expect` phía sau.
Future<void> _until(bool Function() done) async {
  for (var i = 0; i < 100 && !done(); i++) {
    await _settle();
  }
}

void main() {
  setUp(() {
    pickerCopiesInUse.clear();
    _root = Directory.systemTemp.createTempSync('q334');
    _cache = Directory('${_root.path}/cache')..createSync();
    _tmp = Directory('${_root.path}/tmp')..createSync();
    _store = Directory('${_root.path}/attachments')..createSync();
    _mine = Directory('${_root.path}/cua-nguoi-dung')..createSync();
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
  });
  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
    _root.deleteSync(recursive: true);
  });

  for (final (dir, path) in [(() => _cache, 'file_picker/u1/sao-luu.md'), (() => _tmp, 'flutter_file_picker/u1/sao-luu.md')]) {
    test('nhập xong không còn bản chép nào ($path)', () async {
      final c = _app(_service(_plugin(() => [_copy(dir(), path)])));
      final picked = await c.read(importPickerProvider)();
      expect(String.fromCharCodes(picked!.bytes), isNotEmpty);
      expect(_files(_cache), isEmpty);
      expect(_files(_tmp), isEmpty);
      expect(_files(_store), isEmpty, reason: 'tệp nhập không chép vào kho đính kèm');
    });
  }

  test('tệp chỉ có luồng byte: ghi ra pick_ rồi cũng xóa sau khi đọc', () async {
    final c = _app(_service(_plugin(() => [(name: 'a.md', path: null, bytes: () => Stream.value('# A'.codeUnits))])));
    expect(await c.read(importPickerProvider)(), isNotNull);
    expect(_tmp.listSync(), isEmpty);
    expect(_files(_store), isEmpty);
  });

  test('nhập lỗi (tệp quá lớn) cũng không để lại bản chép', () async {
    final c = _app(_service(_plugin(() {
      final pick = _copy(_cache, 'file_picker/u1/to.md');
      File(pick.path!).openSync(mode: FileMode.write)
        ..truncateSync(maxImportBytes + 1)
        ..closeSync();
      return [pick];
    })));
    await expectLater(c.read(importPickerProvider)(), throwsA(isA<ImportException>()));
    expect(_files(_cache), isEmpty);
  });

  test('bấm Hủy ở cửa sổ chọn: không tạo gì', () async {
    final c = _app(_service(_plugin(() => [])));
    expect(await c.read(importPickerProvider)(), isNull);
    expect(_files(_root), isEmpty);
  });

  test('tệp gốc của người dùng (máy trả thẳng đường dẫn thật) không bị đụng tới', () async {
    final original = _put(_mine, 'goc.md');
    final c = _app(_service(_plugin(() => [(name: 'goc.md', path: original.path, bytes: () => const Stream<List<int>>.empty())])));
    expect(await c.read(importPickerProvider)(), isNotNull);
    expect(original.existsSync(), isTrue);
  });

  test('chọn tệp đính kèm: bản trong kho còn, bản chép của bộ chọn mất', () async {
    final picker = _service(_plugin(() => [_copy(_cache, 'file_picker/u1/anh.png')]));
    final picked = await picker.pickFile();
    expect(File(picked!.path).existsSync(), isTrue);
    expect(_files(_cache), isEmpty);
  });

  test('chọn nhiều tệp, tệp đầu chép hỏng: không bản chép nào nằm lại hay kẹt trong danh sách đang dùng', () async {
    final picker = LocalFilePickerService(
      raw: _plugin(() => [for (final n in ['a', 'b', 'c']) _copy(_cache, 'file_picker/$n/$n.png')]),
      storeDir: () async => throw const FileSystemException('hết chỗ'),
      newId: () => 'id',
    );
    await expectLater(picker.pickImages(), throwsA(anything));
    expect(_files(_cache), isEmpty);
    expect(pickerCopiesInUse, isEmpty);
  });

  test('tệp thứ hai ghi luồng hỏng: tệp đầu cũng được bỏ', () async {
    final raw = _plugin(() => [_copy(_cache, 'file_picker/u1/a.png'), (name: 'b.png', path: null, bytes: () => Stream<List<int>>.error(const FileSystemException('hết chỗ')))]);
    await expectLater(raw.pick(images: true, multiple: true), throwsA(anything));
    expect(_files(_cache), isEmpty);
    expect(_files(_tmp), isEmpty);
    expect(pickerCopiesInUse, isEmpty);
  });

  test('bản chép biến mất trước khi đọc: không kẹt trong danh sách đang dùng', () async {
    final picker = _service(_plugin(() => [(name: 'a.md', path: '${_cache.path}/file_picker/u1/a.md', bytes: () => const Stream<List<int>>.empty())]));
    expect(await picker.pickTransient(), isNull);
    expect(pickerCopiesInUse, isEmpty);
  });

  test('mở app sau khi bị tắt giữa chừng thì dọn; tệp đang được đọc và tệp khác không bị xóa', () async {
    _put(_cache, 'file_picker/cu/a.json');
    _put(_tmp, 'flutter_file_picker/cu/b.json');
    _put(_tmp, 'pick_abc/c.json');
    _put(_cache, 'khac/d.txt');
    _put(_tmp, 'e.txt');
    final picker = _service(_plugin(() => [_copy(_cache, 'file_picker/dang/doc.json')]));
    final reading = await picker.pickTransient();
    await cleanPickerLeftovers(() async => _cache, () async => _tmp);
    expect(_files(_cache), {'khac/d.txt', 'file_picker/dang/doc.json'});
    expect(_files(_tmp), {'e.txt'});
    await picker.release(reading!);
    expect(_files(_cache), {'khac/d.txt'});
  });

  test('app phát hành: mở app và đăng xuất thì dọn', () async {
    _put(_cache, 'file_picker/cu/a.json');
    final c = _app(_service(_plugin(() => [])));
    c.read(sessionProvider.notifier).signIn(uid: 'u');
    c.listen(exportCleanupProvider, (_, _) {});
    await _until(() => _files(_cache).isEmpty);
    expect(_files(_cache), isEmpty);
    _put(_tmp, 'pick_x/a.json');
    c.read(sessionProvider.notifier).signOut();
    await _until(() => _files(_tmp).isEmpty);
    expect(_files(_tmp), isEmpty);
  });
}
