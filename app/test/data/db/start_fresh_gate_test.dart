import 'dart:io';

import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/widgets/database_gate.dart';
import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/database_file_name.dart';
import 'package:best_note/data/db/db_health.dart';
import 'package:best_note/data/db/rescue.dart';
import 'package:best_note/data/export/note_export.dart';
import 'package:best_note/data/export/note_file_sink.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/export_providers.dart';
import 'package:best_note/data/providers/rescue_providers.dart';
import 'package:best_note/data/providers/sync_providers.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _Failed extends DatabaseStateNotifier {
  @override
  DatabaseState build() => (checking: false, failure: DbFailure.corrupt);
}

class _Sink implements NoteFileSink {
  _Sink(this.result);
  bool result;
  @override
  Future<bool> share(ExportedNote file, {Rect? origin}) async => result;
}

/// Q336: chỉ sau khi đã lưu phần còn đọc (hoặc không có gì để lưu) mới được bắt đầu với dữ liệu trống, và phải xác nhận.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final file = ExportedNote(fileName: 'a.zip', bytes: File('pubspec.yaml').readAsBytesSync(), mimeType: 'application/zip');
  var started = 0, imports = 0;
  setUp(() => started = imports = 0);

  Future<void> pump(WidgetTester tester, {required Rescue result, _Sink? sink, String uid = 'u1', SyncBlock sync = SyncBlock.disabled, bool fail = false}) async {
    await tester.pumpWidget(ProviderScope(
      overrides: [
        databaseStateProvider.overrideWith(_Failed.new),
        currentUserIdProvider.overrideWithValue(uid),
        syncBlockProvider.overrideWithValue(sync),
        rescueRunnerProvider.overrideWithValue(() async => result),
        noteFileSinkProvider.overrideWithValue(sink ?? _Sink(true)),
        startFreshProvider.overrideWithValue(() async {
          if (fail) throw const FileSystemException('full');
          started++;
        }),
      ],
      child: MaterialApp(theme: buildTheme(Brightness.light), locale: const Locale('vi'), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales, home: DatabaseGate(onImport: () => imports++, child: const Text('app'))),
    ));
  }

  Future<void> tap(WidgetTester tester, String key) async {
    await tester.ensureVisible(find.byKey(Key(key)));
    await tester.tap(find.byKey(Key(key)));
    await tester.pumpAndSettle();
  }

  testWidgets('chưa lưu (kể cả đóng bảng chia sẻ) thì không có nút bắt đầu lại', (tester) async {
    final sink = _Sink(false);
    await pump(tester, result: Rescue(file: file, notes: 1), sink: sink);
    expect(find.byKey(const Key('db-fresh')), findsNothing);
    await tap(tester, 'db-rescue');
    expect(find.byKey(const Key('db-fresh')), findsNothing);
    sink.result = true;
    await tap(tester, 'db-rescue');
    expect(find.byKey(const Key('db-fresh')), findsOneWidget);
  });

  testWidgets('phải xác nhận; nói rõ thay đổi chưa gửi và ghi chú khóa; hủy thì không làm gì; chưa đồng bộ thì dẫn tới màn nhập', (tester) async {
    await pump(tester, result: Rescue(file: file, notes: 1, unsent: 7, locked: 2));
    await tap(tester, 'db-rescue');
    await tap(tester, 'db-fresh');
    expect(started, 0);
    for (final part in ['giữ lại trên máy', '7 thay đổi chưa gửi', '2 mục của ghi chú đang khóa không có trong tệp đã lưu', 'màn Nhập']) {
      expect(find.textContaining(part), findsOneWidget, reason: part);
    }
    await tap(tester, 'db-fresh-no');
    expect(started, 0);
    await tap(tester, 'db-fresh');
    await tap(tester, 'db-fresh-yes');
    expect((started, imports), (1, 1));
  });

  testWidgets('đang bật đồng bộ: tải lại từ máy chủ, không sang màn nhập; không đếm được thì nói không rõ', (tester) async {
    await pump(tester, result: const Rescue(), sync: SyncBlock.none);
    await tap(tester, 'db-rescue');
    await tap(tester, 'db-fresh');
    expect(find.textContaining('tải lại từ máy chủ'), findsOneWidget);
    expect(find.textContaining('Không rõ còn bao nhiêu thay đổi'), findsOneWidget);
    await tap(tester, 'db-fresh-yes');
    expect((started, imports), (1, 0));
  });

  testWidgets('chưa đăng nhập: không nói chuyện máy chủ', (tester) async {
    await pump(tester, result: Rescue(file: file, unsent: 40), uid: 'local', sync: SyncBlock.notRealAccount);
    await tap(tester, 'db-rescue');
    await tap(tester, 'db-fresh');
    expect(find.textContaining('máy chủ'), findsNothing);
  });

  testWidgets('đổi tên lỗi: nói chưa làm được, còn bấm lại được', (tester) async {
    await pump(tester, result: Rescue(file: file), fail: true);
    await tap(tester, 'db-rescue');
    await tap(tester, 'db-fresh');
    await tap(tester, 'db-fresh-yes');
    expect(find.textContaining('Tệp cũ còn nguyên'), findsOneWidget);
    expect(find.byKey(const Key('db-fresh')), findsOneWidget);
    expect(imports, 0);
  });

  test('bấm thật: tệp hỏng được giữ, app mở tệp mới trống', () async {
    final dir = Directory.systemTemp.createTempSync('fresh_p');
    addTearDown(() => dir.deleteSync(recursive: true));
    final path = '${dir.path}/${databaseFileNameFor('u1')}';
    File(path).writeAsBytesSync(List.filled(8192, 0xAB));
    final c = ProviderContainer(overrides: [
      currentUserIdProvider.overrideWithValue('u1'),
      clockProvider.overrideWithValue(() => DateTime.utc(2026, 12, 27, 3)),
      databaseDirProvider.overrideWithValue(() async => dir),
      appDatabaseOpenerProvider.overrideWithValue((_) => NativeDatabase(File(path))),
    ]);
    addTearDown(c.dispose);
    final old = c.read(baseDatabaseProvider);
    expect(await checkDatabase(old), DbFailure.corrupt);
    await c.read(startFreshProvider)();
    final fresh = c.read(baseDatabaseProvider);
    expect(identical(old, fresh), isFalse);
    expect(await checkDatabase(fresh), isNull);
    expect(await AppDatabase.view(fresh, 'p_u1').knownWorkspaceIds(), isEmpty);
    final kept = dir.listSync().whereType<Directory>().single;
    expect(File('${kept.path}/${databaseFileNameFor('u1')}').readAsBytesSync(), List.filled(8192, 0xAB));
  });
}
