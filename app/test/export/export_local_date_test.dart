import 'dart:io';

import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/export/workspace_archive.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/export_providers.dart';
import 'package:best_note/data/providers/rescue_providers.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

import '../data/db/db_helper.dart';

/// Q369: ngày trong tên tệp xuất là ngày trên máy người dùng, không phải ngày UTC.
void main() {
  // 6:30 sáng 28/12 ở Việt Nam, vẫn là 27/12 theo UTC.
  final morning = DateTime.utc(2026, 12, 27, 23, 30);

  Future<ProviderContainer> container(AppDatabase db, Directory temp) async {
    SharedPreferences.setMockInitialValues({});
    final c = ProviderContainer(overrides: [
      appDatabaseProvider.overrideWithValue(db),
      clockProvider.overrideWithValue(() => morning),
      viewerTzProvider.overrideWithValue('Asia/Ho_Chi_Minh'),
      exportTempDirProvider.overrideWithValue(() async => temp),
      sharedPreferencesProvider.overrideWithValue(await SharedPreferences.getInstance()),
    ]);
    addTearDown(c.dispose);
    return c;
  }

  test('xuất không gian và cứu dữ liệu buổi sáng sớm: tên tệp mang ngày hôm nay của người dùng', () async {
    final dir = Directory.systemTemp.createTempSync('q369');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File(p.join(dir.path, 'a.sqlite'));
    final db = AppDatabase(NativeDatabase(file));
    await db.notes.insert(note('n1'));
    final c = await container(db, dir);
    expect((await c.read(workspaceArchiveRunnerProvider)(const ExportInclude(), ExportFormat.both)).fileName, endsWith('-2026-12-28.zip'));
    await db.close();
    expect((await c.read(rescueFileProvider)(file)).file!.fileName, 'best-note-data-2026-12-28.zip');
  });
}
