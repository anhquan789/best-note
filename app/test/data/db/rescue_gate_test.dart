import 'dart:io';

import 'package:best_note/core/state/prefs.dart';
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
import 'package:best_note/data/security/note_lock.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Failed extends DatabaseStateNotifier {
  _Failed(this.failure);
  final DbFailure failure;
  @override
  DatabaseState build() => (checking: false, failure: failure);
}

class _Sink implements NoteFileSink {
  _Sink(this.results);
  final List<Object> results; // true/false, hoặc lỗi để ném
  int calls = 0;
  @override
  Future<bool> share(ExportedNote file, {Rect? origin}) async {
    final r = results[calls++];
    if (r is bool) return r;
    throw r;
  }
}

/// Q329: màn báo tệp hỏng có nút lưu phần còn đọc được và nói rõ lưu được gì.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final file = ExportedNote(fileName: 'a.zip', bytes: File('pubspec.yaml').readAsBytesSync(), mimeType: 'application/zip');

  Future<void> pump(WidgetTester tester, {DbFailure failure = DbFailure.corrupt, required Future<Rescue> Function() runner, NoteFileSink? sink}) async {
    await tester.pumpWidget(ProviderScope(
      overrides: [
        databaseStateProvider.overrideWith(() => _Failed(failure)),
        rescueRunnerProvider.overrideWithValue(runner),
        noteFileSinkProvider.overrideWithValue(sink),
      ],
      child: MaterialApp(
        theme: buildTheme(Brightness.light),
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const DatabaseGate(child: Text('app')),
      ),
    ));
  }

  Future<void> save(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('db-rescue')));
    await tester.pumpAndSettle();
  }

  testWidgets('lưu được: nói số mục đã gói, mất và đang khóa', (tester) async {
    final sink = _Sink([true]);
    await pump(tester, sink: sink, runner: () async => Rescue(file: file, notes: 12, events: 3, tasks: 2, unreadable: 4, partial: 1, locked: 5));
    await save(tester);
    expect(sink.calls, 1);
    for (final part in ['12 ghi chú', '3 sự kiện', '2 việc', '4 mục không đọc được', '1 ghi chú chỉ lấy được một phần', '5 mục của ghi chú đang khóa']) {
      expect(find.textContaining(part), findsOneWidget, reason: part);
    }
  });

  testWidgets('đóng bảng chia sẻ hay ghi tệp lỗi: nói chưa lưu, bấm lại được', (tester) async {
    final sink = _Sink([false, ExportFileException('x'), true]);
    await pump(tester, sink: sink, runner: () async => Rescue(file: file, notes: 1, unknownLost: true));
    await save(tester);
    expect(find.textContaining('Chưa lưu'), findsOneWidget);
    await save(tester);
    expect(find.textContaining('Không tạo được tệp'), findsOneWidget);
    await save(tester);
    expect(find.textContaining('không rõ bao nhiêu'), findsOneWidget);
  });

  testWidgets('không đọc được gì, hoặc đọc ném lỗi: nói rõ, không mở bảng chia sẻ', (tester) async {
    var fail = false;
    final sink = _Sink([]);
    await pump(tester, sink: sink, runner: () async => fail ? throw const FileSystemException('full') : const Rescue());
    await save(tester);
    expect(find.textContaining('Không đọc được mục nào'), findsOneWidget);
    fail = true;
    await save(tester);
    expect(find.textContaining('Không tạo được tệp'), findsOneWidget);
    expect(sink.calls, 0);
  });

  test('đọc đúng tệp của tài khoản đang đăng nhập và bỏ ghi chú đang đặt khóa', () async {
    final dir = Directory.systemTemp.createTempSync('rescue_p');
    addTearDown(() => dir.deleteSync(recursive: true));
    final temp = Directory('${dir.path}/tmp')..createSync();
    final db = AppDatabase(NativeDatabase(File('${dir.path}/${databaseFileNameFor('u1')}')), workspaceId: 'p_u1');
    await db.customStatement("INSERT INTO notes (id, title, updated_at, workspace_id) VALUES ('a', 'a', 1700000000, 'p_u1'), ('b', 'b', 1700000000, 'p_u1')");
    await db.close();
    SharedPreferences.setMockInitialValues({'pref.noteLocks': encodeNoteLocks({'b': const NoteLockSettings(enabled: true, hidePreview: false)})});
    final prefs = await SharedPreferences.getInstance();
    final c = ProviderContainer(overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      currentUserIdProvider.overrideWithValue('u1'),
      databaseDirProvider.overrideWithValue(() async => dir),
      exportTempDirProvider.overrideWithValue(() async => temp),
    ]);
    addTearDown(c.dispose);
    final r = await c.read(rescueRunnerProvider)();
    expect((r.notes, r.locked), (1, 1), reason: 'khóa không ẩn xem trước cũng không xuất khi chưa mở khóa');
  });

  testWidgets('lỗi khác (bản mới hơn, hết chỗ): không có nút này', (tester) async {
    for (final f in [DbFailure.newer, DbFailure.full, DbFailure.other]) {
      await pump(tester, failure: f, runner: () async => const Rescue(), sink: _Sink([]));
      expect(find.byKey(const Key('db-rescue')), findsNothing);
      await tester.pumpWidget(const SizedBox());
    }
  });
}
