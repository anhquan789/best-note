import 'dart:io';

import 'package:best_note/core/router/guards.dart';
import 'package:best_note/data/export/export_leftovers.dart';
import 'package:best_note/data/export/local_note_file_sink.dart';
import 'package:best_note/data/export/note_export.dart';
import 'package:best_note/data/fake/fake_file_share_gateway.dart';
import 'package:best_note/data/providers/export_providers.dart';
import 'package:best_note/data/providers/reminder_providers.dart' show releaseModeProvider;
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Q331: nội dung ghi chú không được nằm lại trong thư mục tạm sau khi xuất.
late Directory _tmp;

File _put(String path) => File('${_tmp.path}/$path')
  ..createSync(recursive: true)
  ..writeAsStringSync('nội dung ghi chú');

Set<String> _left() => {for (final f in _tmp.listSync(recursive: true).whereType<File>()) f.path.substring(_tmp.path.length + 1)};

const _others = {'khac.txt', 'thu-muc-khac/a.zip', 'export_la_tep.txt'};

void _seed() {
  _put('export_abc/khong-gian.zip');
  _put('export_def/ghi-chu.md.part');
  _put('share_plus/khong-gian.zip');
  for (final o in _others) {
    _put(o);
  }
}

Future<void> _settle() => Future<void>.delayed(const Duration(milliseconds: 100));

/// Việc xóa chạy nền; máy đang tải nặng (CI) có thể quá 100 ms. Đợi tới khi [done] đúng, tối đa 10 giây; phép kiểm vẫn ở `expect` phía sau.
Future<void> _until(bool Function() done) async {
  for (var i = 0; i < 100 && !done(); i++) {
    await _settle();
  }
}

void main() {
  setUp(() => _tmp = Directory.systemTemp.createTempSync('q331'));
  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
    _tmp.deleteSync(recursive: true);
  });

  test('dọn mọi export_ cũ và bản chép của share_plus, không đụng tệp khác', () async {
    _seed();
    await cleanExportLeftovers(() async => _tmp);
    expect(_left(), _others);
  });

  test('đang chia sẻ thì giữ tệp đang chia sẻ và bản chép của share_plus', () async {
    final gateway = FakeFileShareGateway()..hold = true;
    final sink = LocalNoteFileSink(gateway, tempDir: () async => _tmp);
    final sharing = sink.share(ExportedNote(fileName: 'a.zip', bytes: Uint8List(3), mimeType: 'application/zip'));
    while (gateway.shares.isEmpty) {
      await _settle();
    }
    _put('share_plus/a.zip');
    _put('export_cu/b.zip');
    await cleanExportLeftovers(() async => _tmp);
    expect(File(gateway.shares.single.path).existsSync(), isTrue);
    expect(_left(), contains('share_plus/a.zip'));
    expect(_left(), isNot(contains('export_cu/b.zip')));
    gateway.release();
    await sharing;
    await cleanExportLeftovers(() async => _tmp);
    expect(_left(), isEmpty);
  });

  test('dọn hỏng thì không ném', () async {
    await cleanExportLeftovers(() async => throw const FileSystemException('không có thư mục tạm'));
    await cleanExportLeftovers(() async => Directory('${_tmp.path}/khong-co'));
  });

  group('trong app', () {
    ProviderContainer boot({bool release = true, TargetPlatform platform = TargetPlatform.android}) {
      debugDefaultTargetPlatformOverride = platform;
      final c = ProviderContainer(overrides: [releaseModeProvider.overrideWithValue(release), exportTempDirProvider.overrideWithValue(() async => _tmp)]);
      addTearDown(c.dispose);
      return c;
    }

    test('mở lại app ngay sau khi chia sẻ thì chừa bản chép mà app nhận có thể còn đang đọc; đăng xuất thì xóa hết', () async {
      _put('share_plus/vua-gui.zip');
      _put('export_cu/b.zip');
      final c = boot();
      c.read(sessionProvider.notifier).signIn(uid: 'u');
      c.listen(exportCleanupProvider, (_, _) {});
      await _until(() => setEquals(_left(), {'share_plus/vua-gui.zip'}));
      expect(_left(), {'share_plus/vua-gui.zip'});
      c.read(sessionProvider.notifier).signOut();
      await _until(() => _left().isEmpty);
      expect(_left(), isEmpty);
    });

    test('mở app thì dọn', () async {
      _seed();
      File('${_tmp.path}/share_plus/khong-gian.zip').setLastModifiedSync(DateTime.now().subtract(const Duration(hours: 2)));
      boot().read(exportCleanupProvider);
      await _until(() => setEquals(_left(), _others));
      expect(_left(), _others);
    });

    test('đăng xuất và xóa tài khoản (phiên chuyển sang đã thoát) thì dọn', () async {
      for (final keepPending in [false, true]) {
        final c = boot();
        c.read(sessionProvider.notifier).signIn(uid: 'u');
        c.listen(exportCleanupProvider, (_, _) {});
        await _settle();
        _seed();
        c.read(sessionProvider.notifier).signOut(keepPending: keepPending);
        await _until(() => setEquals(_left(), _others));
        expect(_left(), _others);
      }
    });

    test('hết phiên cũng dọn', () async {
      final c = boot();
      c.read(sessionProvider.notifier).signIn(uid: 'u');
      c.listen(exportCleanupProvider, (_, _) {});
      await _settle();
      _seed();
      c.read(sessionProvider.notifier).loseSession(uid: 'u');
      await _until(() => setEquals(_left(), _others));
      expect(_left(), _others);
    });

    test('máy để bàn (thư mục tạm chung của cả hệ thống) và bản không phát hành thì không đụng vào', () async {
      _seed();
      final before = _left();
      boot(platform: TargetPlatform.linux).read(exportCleanupProvider);
      boot(release: false).read(exportCleanupProvider);
      await _settle();
      expect(_left(), before);
    });
  });
}
