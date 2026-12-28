// Q369: các luồng đụng tệp trên máy ảo, mỗi lần mở app chạy MỘT bước, chọn bằng tệp `qa_phase.txt` trong thư mục tài liệu của app.
// Không nối Firebase, không đăng nhập; dữ liệu giả. Cách chạy: docs/qa/DEVICE-FILE-FLOWS.md.
import 'dart:convert';
import 'dart:io';

import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/widgets/database_gate.dart';
import 'package:best_note/data/db/database_file_name.dart';
import 'package:best_note/data/db/note_record.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/providers/attachments_providers.dart';
import 'package:best_note/data/providers/calendar_providers.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/editor_providers.dart';
import 'package:best_note/data/providers/export_providers.dart';
import 'package:best_note/data/providers/folders_providers.dart';
import 'package:best_note/data/providers/import_providers.dart';
import 'package:best_note/data/providers/reminder_providers.dart';
import 'package:best_note/data/providers/rescue_providers.dart';
import 'package:best_note/data/providers/tags_providers.dart';
import 'package:best_note/data/providers/tasks_providers.dart';
import 'package:best_note/data/export/local_note_file_sink.dart';
import 'package:best_note/data/export/workspace_archive.dart';
import 'package:best_note/data/import/note_import.dart';
import 'package:best_note/data/storage/local_file_picker.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Thay bảng chia sẻ của hệ điều hành (không bấm được bằng máy): giữ lại bản sao như app nhận tệp.
class _Receiver implements FileShareGateway {
  _Receiver(this.to);
  final Directory to;
  final received = <String>[];
  @override
  Future<bool> shareFile({required String path, required String name, required String mimeType, Rect? origin}) async {
    final dest = p.join(to.path, 'qa_received_${p.basename(name)}');
    await File(path).copy(dest);
    received.add(dest);
    return true;
  }
}

/// Thay cửa sổ chọn tệp của hệ điều hành: trả một tệp thật trong thư mục tạm.
class _Picked implements RawFilePicker {
  _Picked(this.pathOf);
  final String pathOf;
  @override
  Future<List<RawPick>> pick({required bool images, required bool multiple}) async => [RawPick(name: 'bien-ban.txt', path: pathOf)];
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Q369 luồng tệp', (tester) async {
    final docs = await getApplicationDocumentsDirectory();
    final phaseFile = File(p.join(docs.path, 'qa_phase.txt'));
    final phase = phaseFile.existsSync() ? phaseFile.readAsStringSync().trim() : '';
    final report = File(p.join(docs.path, 'qa_report_$phase.txt'));
    final lines = <String>[];
    void say(String s) {
      lines.add(s);
      debugPrint('QA| $s');
      report.writeAsStringSync('${lines.join('\n')}\n');
    }

    final receiver = _Receiver(docs);
    ProviderContainer boot(SharedPreferences prefs) => ProviderContainer(overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          useLocalDataProvider.overrideWithValue(true),
          dbOnDiskProvider.overrideWithValue(true),
          releaseModeProvider.overrideWithValue(true),
          currentRoleProvider.overrideWith(_Owner.new),
          fileShareGatewayProvider.overrideWithValue(receiver),
        ]);

    Future<void> waitFor(bool Function() ok, String what) async {
      for (var i = 0; i < 150 && !ok(); i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(ok(), isTrue, reason: what);
    }

    Future<Map<String, Object>> snapshot(ProviderContainer c) async {
      final db = c.read(appDatabaseProvider);
      Future<int> count(String t) async => (await db.customSelect('SELECT COUNT(*) AS n FROM $t').get()).single.read<int>('n');
      final folders = {for (final f in await db.folders.all()) f.id: f.name};
      final tags = {for (final t in await db.tags.all()) t.id: t.name};
      final notes = [
        for (final n in await db.notes.listActive())
          '${n.doc.title}|${folders[n.doc.folderId] ?? ''}|${(n.tagIds.map((t) => tags[t]).toList()..sort()).join(',')}|${n.doc.blocks.map((b) => b.text).join('/')}'
      ]..sort();
      return {'notes': notes, 'folders': folders.values.toList()..sort(), 'tags': tags.values.toList()..sort(), 'events': await count('events'), 'tasks': await count('tasks')};
    }

    final snapshotFile = File(p.join(docs.path, 'qa_snapshot.json'));
    final exportCopy = File(p.join(docs.path, 'qa_export.zip'));
    final dbName = databaseFileNameFor('local');
    final prefs = await SharedPreferences.getInstance();
    say('nền tảng ${Platform.operatingSystem} ${Platform.operatingSystemVersion}; bước $phase');

    if (phase == 'seed') {
      final c = boot(prefs);
      for (final pr in [foldersProvider, tagsProvider, tasksProvider, calendarProvider]) {
        c.listen(pr, (_, _) {});
      }
      await c.read(foldersProvider.future);
      await c.read(tagsProvider.future);
      await c.read(tasksProvider.future);
      await c.read(calendarProvider.future);
      await c.read(foldersProvider.notifier).create('Công việc 仕事', 1);
      final tag = await c.read(tagsProvider.notifier).create('gấp');
      final folder = (await c.read(appDatabaseProvider).folders.all()).single;
      final note = await c.read(noteDocumentsRepositoryProvider).create(NoteDocument(id: '', title: 'Biên bản họp', folderId: folder.id, blocks: const [DocBlock(id: 'b1', kind: DocBlockKind.paragraph, text: 'Chốt ngân sách quý 2 — 予算を確定')]));
      await c.read(noteDocumentsRepositoryProvider).create(const NoteDocument(id: '', title: 'Danh sách mua', folderId: '', blocks: [DocBlock(id: 'b2', kind: DocBlockKind.paragraph, text: 'sữa, trứng')]));
      await c.read(appDatabaseProvider).customStatement('SELECT 1');
      final tagged = (await c.read(appDatabaseProvider).notes.byId(note.id))!;
      await c.read(appDatabaseProvider).notes.upsert(tagged.copyWith(tagIds: [tag.id]));
      await c.read(tasksProvider.notifier).create('Gửi biên bản', DateTime.utc(2026, 12, 30));
      await c.read(calendarProvider.notifier).create(CalendarEvent.allDay(id: 'ev1', title: 'Họp quý', startDate: DateTime.utc(2026, 12, 29)));

      final src = File(p.join((await getTemporaryDirectory()).path, 'nguon.txt'))..writeAsStringSync('nội dung đính kèm 添付');
      final picker = LocalFilePickerService(raw: _Picked(src.path), storeDir: attachmentsStoreDir, newId: () => 'qa1');
      final file = (await picker.pickFile())!;
      c.listen(attachmentsProvider(note.id), (_, _) {});
      await c.read(attachmentsProvider(note.id).future);
      await c.read(attachmentsProvider(note.id).notifier).add(name: file.name, sizeBytes: file.sizeBytes, localPath: file.path);
      say('đính kèm: chép vào kho của app, ${file.sizeBytes} byte');

      final exported = await c.read(workspaceArchiveRunnerProvider)(const ExportInclude(), ExportFormat.both);
      final sent = await c.read(noteFileSinkProvider)!.share(exported);
      expect(sent, isTrue);
      await File(receiver.received.single).copy(exportCopy.path);
      say('xuất + chia sẻ: ${exported.fileName}, ${exported.bytes.length} byte, app nhận đọc được ${await exportCopy.length()} byte');

      snapshotFile.writeAsStringSync(jsonEncode({...await snapshot(c), 'docs': docs.path}));
      say('đã ghi: ${(await snapshot(c))['notes']}');
      c.dispose();
    } else if (phase == 'upgrade') {
      final before = jsonDecode(snapshotFile.readAsStringSync()) as Map<String, Object?>;
      say('thư mục tài liệu ${before['docs'] == docs.path ? 'KHÔNG đổi' : 'ĐÃ đổi'} sau khi cài đè');
      final c = boot(prefs);
      final now = await snapshot(c);
      for (final k in now.keys) {
        expect(now[k], before[k], reason: k);
      }
      say('ghi chú, thư mục, thẻ, sự kiện, việc còn đủ');
      final noteId = (await c.read(appDatabaseProvider).notes.listActive()).firstWhere((n) => n.doc.title == 'Biên bản họp').doc.id;
      final list = attachmentsProvider(noteId);
      c.listen(list, (_, _) {});
      final a = (await c.read(list.future)).single;
      final path = await c.read(attachmentFilePathProvider(a.localPath).future);
      expect(File(path).readAsStringSync(), 'nội dung đính kèm 添付');
      say('tệp đính kèm mở được (đường dẫn đã lưu ${File(a.localPath).existsSync() ? 'còn đúng' : 'đã cũ, tìm lại theo tên tệp'})');
      // Tệp xuất còn sót (app bị tắt lúc đang chia sẻ) phải được dọn lúc mở app; bản chép mới của bảng chia sẻ thì giữ lại.
      final temp = await getTemporaryDirectory();
      final leftover = Directory(p.join(temp.path, '${exportDirPrefix}qa'))..createSync(recursive: true);
      File(p.join(leftover.path, 'sot.zip')).writeAsStringSync('x');
      final shared = Directory(p.join(temp.path, 'share_plus'))..createSync(recursive: true);
      File(p.join(shared.path, 'moi.zip')).writeAsStringSync('x');
      c.read(exportCleanupProvider);
      await waitFor(() => !leftover.existsSync(), 'dọn thư mục xuất còn sót');
      expect(File(p.join(shared.path, 'moi.zip')).existsSync(), isTrue);
      say('dọn tệp tạm: thư mục xuất còn sót đã xóa, bản chép chia sẻ mới (dưới 1 giờ) được giữ');
      shared.deleteSync(recursive: true);
      c.dispose();
    } else if (phase == 'import') {
      final before = jsonDecode(snapshotFile.readAsStringSync()) as Map<String, Object?>;
      final c = boot(prefs);
      expect((await c.read(appDatabaseProvider).notes.listActive()), isEmpty, reason: 'phải là bản cài sạch');
      final preview = await readNoteImport('qa_export.zip', await exportCopy.readAsBytes());
      final result = await c.read(noteImporterProvider).run(preview);
      say('nhập: ${result.noteIds.length} ghi chú, ${result.eventIds.length} sự kiện, ${result.taskIds.length} việc');
      final now = await snapshot(c);
      for (final k in now.keys) {
        say('$k ${jsonEncode(now[k]) == jsonEncode(before[k]) ? 'khớp' : 'LỆCH: trước ${before[k]} / sau ${now[k]}'}');
      }
      expect(jsonEncode(now), jsonEncode({for (final k in now.keys) k: before[k]}));
      say('tệp đính kèm: tệp xuất không chứa nội dung tệp đính kèm (xem tài liệu)');
      c.dispose();
    } else if (phase == 'corrupt') {
      // Thêm 300 ghi chú rồi làm hỏng vài trang giữa tệp, TRƯỚC khi app mở lại nó.
      final setup = boot(prefs);
      final db = setup.read(baseDatabaseProvider);
      await db.transaction(() async {
        for (var i = 0; i < 300; i++) {
          await db.notes.insert(NoteRecord(doc: NoteDocument(id: 'qa$i', title: 'Ghi chú $i', folderId: '', revision: 1, blocks: [DocBlock(id: 'b', kind: DocBlockKind.paragraph, text: 'nội dung $i ' * 30)]), updatedAt: DateTime.utc(2026, 12, 1), pinned: false, colorIndex: 0, icon: '', authorId: 'local', tagIds: const []));
        }
      });
      final total = (await db.notes.listActive()).length;
      await db.customSelect('PRAGMA wal_checkpoint(TRUNCATE)').get();
      await db.close();
      setup.dispose();
      final file = File(p.join(docs.path, dbName));
      final bytes = file.readAsBytesSync();
      final from = bytes.length ~/ 2 ~/ 4096 * 4096;
      for (var i = from; i < from + 3 * 4096; i++) {
        bytes[i] = (i * 31 + 7) % 256;
      }
      file.writeAsBytesSync(bytes, flush: true);
      for (final suffix in ['-wal', '-shm']) {
        final f = File(p.join(docs.path, '$dbName$suffix'));
        if (f.existsSync()) f.deleteSync();
      }
      say('đã làm hỏng 3 trang giữa tệp ${bytes.length} byte có $total ghi chú');
      final c = boot(prefs);
      await tester.pumpWidget(UncontrolledProviderScope(
        container: c,
        child: MaterialApp(theme: buildTheme(Brightness.light), locale: const Locale('vi'), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales, home: const DatabaseGate(child: Text('APP'))),
      ));
      bool shows(String key) => find.byKey(Key(key)).evaluate().isNotEmpty;
      await waitFor(() => shows('db-rescue'), 'màn cứu dữ liệu');
      say('tệp hỏng: hiện màn cứu dữ liệu, app không mở màn trống');
      await tester.tap(find.byKey(const Key('db-rescue')));
      await waitFor(() => shows('db-fresh'), 'cứu xong thì mới được làm lại');
      expect(receiver.received, hasLength(1));
      final saved = await readNoteImport('rescue.zip', await File(receiver.received.single).readAsBytes());
      say('lưu phần còn đọc được: ${saved.notes.length}/$total ghi chú, tệp ${await File(receiver.received.single).length()} byte, đọc lại được bằng bộ nhập');
      expect(saved.notes, isNotEmpty);
      await tester.ensureVisible(find.byKey(const Key('db-fresh')));
      await tester.tap(find.byKey(const Key('db-fresh')));
      await waitFor(() => shows('db-fresh-yes'), 'hỏi lại trước khi làm lại');
      await tester.ensureVisible(find.byKey(const Key('db-fresh-yes')));
      await tester.tap(find.byKey(const Key('db-fresh-yes')));
      await waitFor(() => find.text('APP').evaluate().isNotEmpty && !shows('db-rescue'), 'vào lại app');
      final kept = await c.read(keptCopiesProvider.future);
      expect(kept, isNotEmpty);
      say('làm lại từ đầu: giữ ${kept.length} bản sao trong thư mục app');
      await c.read(noteDocumentsRepositoryProvider).create(const NoteDocument(id: '', title: 'Sau khi làm lại', folderId: '', blocks: []));
      expect((await c.read(appDatabaseProvider).notes.listActive()).single.doc.title, 'Sau khi làm lại');
      say('DB mới ghi và đọc được');
      c.dispose();
    } else {
      fail('qa_phase.txt phải ghi seed, upgrade, import hoặc corrupt');
    }
    say('XONG');
  });
}

class _Owner extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}
