import 'dart:async';

import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/note_record.dart';
import 'package:best_note/data/export/json_export.dart';
import 'package:best_note/data/export/workspace_archive.dart';
import 'package:best_note/data/export/zip_store.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/export_providers.dart';
import 'package:best_note/data/providers/workspace_admin_providers.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/perf_stats.dart';
import '../support/wait_until.dart';

/// Q352: màn Xuất dữ liệu với 10.000 ghi chú không đọc DB hai lần và không dựng gói trên luồng giao diện.
final _now = DateTime.utc(2026, 12, 1);

/// Đếm số câu đọc bảng ghi chú.
class _Reads extends QueryInterceptor {
  var notes = 0;
  @override
  Future<List<Map<String, Object?>>> runSelect(QueryExecutor executor, String statement, List<Object?> args) {
    if (RegExp(r'FROM "?notes"?\b').hasMatch(statement)) notes++;
    return super.runSelect(executor, statement, args);
  }
}

/// Đoạn dài nhất (ms) luồng chính không chạy được việc nào khác trong lúc [work] chạy: thước đo "khựng".
Future<({Duration total, Duration stall})> _measure(Future<void> Function() work) async {
  var last = Stopwatch()..start();
  var stall = Duration.zero;
  final total = Stopwatch()..start();
  void tick() {
    if (last.elapsed > stall) stall = last.elapsed;
    last = Stopwatch()..start();
  }

  final timer = Timer.periodic(const Duration(milliseconds: 1), (_) => tick());
  await work();
  tick();
  timer.cancel();
  return (total: total.elapsed, stall: stall);
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  TestWidgetsFlutterBinding.ensureInitialized();

  test('10.000 ghi chú: ước tính và kiểm giới hạn đọc DB một lần; tệp xuất giống từng byte', () async {
    SharedPreferences.setMockInitialValues({});
    final reads = _Reads();
    final db = AppDatabase(NativeDatabase.memory().interceptWith(reads));
    addTearDown(db.close);
    await db.transaction(() async {
      for (var i = 0; i < 10000; i++) {
        await db.notes.insert(NoteRecord(doc: NoteDocument(id: 'n$i', title: 'Ghi chú $i', blocks: [DocBlock(id: 'b$i', kind: DocBlockKind.paragraph, text: 'Nội dung $i 会議の議事録 ' * 8)]), updatedAt: _now));
      }
    });
    final c = ProviderContainer(overrides: [
      appDatabaseProvider.overrideWithValue(db),
      clockProvider.overrideWithValue(() => _now),
      sharedPreferencesProvider.overrideWithValue(await SharedPreferences.getInstance()),
    ]);
    addTearDown(c.dispose);
    const include = ExportInclude();

    // Tên không gian nạp bất đồng bộ: đợi có tên rồi mới dựng tệp đối chiếu.
    c.listen(currentWorkspaceProvider, (_, _) {});
    await waitUntil(() => c.read(currentWorkspaceProvider) != null);
    reads.notes = 0;
    final data = await exportWorkspace(db, workspaceName: c.read(currentWorkspaceProvider)!.name, now: _now);
    final oneRead = reads.notes;
    final files = buildArchive(data, include: include, format: ExportFormat.both);

    final expected = zipCompressed(files).length; // tính sẵn để không lẫn vào phép đo
    Future<void> analyze() async {
      final (bytes, issues) = await (c.read(workspaceExportSizeProvider)(include, ExportFormat.both), c.read(workspaceImportLimitsProvider)(include, ExportFormat.both)).wait;
      expect(bytes, expected);
      expect(issues, isEmpty);
    }

    reads.notes = 0;
    await analyze();
    expect(reads.notes, oneRead, reason: 'hai phép tính chung một lượt đọc');
    // Lượt sau đọc lại (dữ liệu có thể đã đổi), không dùng kết quả cũ.
    reads.notes = 0;
    await analyze();
    expect(reads.notes, oneRead);

    final file = await c.read(workspaceArchiveRunnerProvider)(include, ExportFormat.both);
    expect(file.bytes, zipCompressed(files), reason: 'giống hệt từng byte'); // nén từ Q359

    final a = [for (var i = 0; i < 3; i++) await _measure(analyze)];
    final x = [for (var i = 0; i < 3; i++) await _measure(() async => c.read(workspaceArchiveRunnerProvider)(include, ExportFormat.both))];
    int best(Iterable<Duration> v) => fastest([for (final d in v) d.inMilliseconds]);
    // ignore: avoid_print
    print('PERF export-10000 (nhanh nhất trong 3): ước tính + kiểm giới hạn ${best(a.map((m) => m.total))} ms, khựng ${best(a.map((m) => m.stall))} ms | tạo tệp ${best(x.map((m) => m.total))} ms, khựng ${best(x.map((m) => m.stall))} ms');
  }, timeout: const Timeout(Duration(minutes: 5)));
}
