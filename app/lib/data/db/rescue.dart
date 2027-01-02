import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';

import '../export/json_export.dart';
import '../export/note_export.dart';
import '../export/workspace_archive.dart';
import '../export/zip_store.dart';
import '../firebase/firestore_remote_gateway.dart' show isPersonalWorkspaceId;
import '../models/calendar_event.dart';
import '../models/day_task.dart';
import '../models/folder.dart';
import '../models/note_template.dart';
import '../models/tag.dart';
import '../meeting/meeting_notes.dart';
import 'app_database.dart';
import 'note_record.dart';

/// Kết quả cứu dữ liệu từ tệp hỏng (Q329). [file] null = không đọc được mục nào.
class Rescue {
  const Rescue({this.file, this.notes = 0, this.events = 0, this.tasks = 0, this.unreadable = 0, this.unknownLost = false, this.partial = 0, this.locked = 0, this.unsent});
  final ExportedNote? file;
  final int notes, events, tasks;

  /// Ghi chú, sự kiện, việc biết là có trong tệp nhưng không đọc được.
  final int unreadable;

  /// Có phần không đọc được mà không đếm nổi bao nhiêu (cả chỉ mục cũng hỏng, hay danh sách thư mục/thẻ/mẫu/liên kết).
  final bool unknownLost;

  /// Ghi chú chỉ lấy được một phần (mất khối hoặc thẻ).
  final int partial;

  /// Ghi chú đang khóa và việc sinh từ chúng: không đưa vào tệp.
  final int locked;

  /// Số thay đổi còn trong hàng đợi gửi (mọi không gian, mọi trạng thái); null = không đọc được.
  final int? unsent;
}

/// Đọc từng mục còn đọc được của MỌI không gian trong [source] và đóng gói zip. Chỉ làm việc trên bản chép trong [tempDir]
/// (xóa khi xong) nên [source] không bao giờ bị mở để ghi: còn y nguyên từng byte.
Future<Rescue> rescueDatabase(File source, {required Directory tempDir, required Set<String> lockedNoteIds, required DateTime now, String zone = 'UTC'}) async {
  // Tiền tố `export_`: cùng chỗ với tệp xuất, nên được dọn chung nếu app bị tắt giữa chừng.
  final work = await tempDir.createTemp('export_rescue_');
  try {
    final copy = File('${work.path}${Platform.pathSeparator}copy.sqlite');
    await source.copy(copy.path);
    for (final suffix in const ['-wal', '-journal']) {
      final side = File('${source.path}$suffix');
      if (await side.exists()) await side.copy('${copy.path}$suffix');
    }
    final db = AppDatabase(NativeDatabase.createInBackground(copy));
    try {
      return await _Reader(db, lockedNoteIds, now, zone).run();
    } finally {
      await db.close().catchError((Object _) {});
    }
  } finally {
    await work.delete(recursive: true);
  }
}

class _Reader {
  _Reader(this.db, this.lockedIds, this.now, this.zone);
  final AppDatabase db;
  final Set<String> lockedIds;
  final DateTime now;
  final String zone;

  int notes = 0, events = 0, tasks = 0, unreadable = 0, partial = 0, locked = 0;
  bool unknown = false;

  Future<Rescue> run() async {
    final noteIds = await _ids('notes');
    final eventIds = await _ids('events');
    final taskIds = await _ids('tasks');
    final workspaces = <String>{...noteIds.keys, ...eventIds.keys, ...taskIds.keys}.toList()..sort();
    final files = <ArchiveFile>[];
    var shared = 0;
    for (final wid in workspaces) {
      final view = AppDatabase.view(db, wid);
      final lost = <String>{};
      final myNotes = <NoteRecord>[];
      for (final id in noteIds[wid] ?? const <String>[]) {
        if (lockedIds.contains(id)) {
          locked++;
          continue;
        }
        final n = await _note(view, id);
        if (n == null) {
          lost.add('note:$id');
        } else {
          myNotes.add(n);
        }
      }
      final myEvents = <CalendarEvent>[];
      for (final id in eventIds[wid] ?? const <String>[]) {
        final e = await _try(() => view.events.byId(id));
        if (e == null) {
          lost.add('event:$id');
        } else {
          myEvents.add(e);
        }
      }
      final myTasks = <DayTask>[];
      for (final id in taskIds[wid] ?? const <String>[]) {
        final t = await _try(() => view.tasks.byId(id));
        if (t == null) {
          lost.add('task:$id');
        } else if (lockedIds.contains(t.noteId)) {
          locked++;
        } else {
          myTasks.add(t);
        }
      }
      unreadable += lost.length;
      final data = WorkspaceExport(
        // Không đưa mã không gian vào đường dẫn: mã không gian cá nhân chứa mã tài khoản.
        workspaceName: isPersonalWorkspaceId(wid) ? 'ca-nhan' : 'khong-gian-chung-${++shared}',
        exportedAt: now,
        folders: await _list<Folder>(view.folders.all),
        tags: await _list<Tag>(view.tags.all),
        notes: myNotes,
        events: myEvents,
        tasks: myTasks,
        templates: await _list<NoteTemplate>(view.templates.all),
        eventNotes: await _list<EventNoteLink>(view.eventNotes.all),
      );
      if (myNotes.isEmpty && myEvents.isEmpty && myTasks.isEmpty && data.templates.isEmpty) continue;
      notes += myNotes.length;
      events += myEvents.length;
      tasks += myTasks.length;
      for (final f in buildArchive(data, include: const ExportInclude(), format: ExportFormat.both)) {
        files.add(ArchiveFile('${data.workspaceName}/${f.path}', f.bytes));
      }
    }
    final unsent = await _try(() async => (await db.customSelect('SELECT COUNT(*) AS n FROM outbox').getSingle()).read<int>('n'));
    return Rescue(
      unsent: unsent,
      file: files.isEmpty ? null : ExportedNote(fileName: archiveName('best-note-data', now, zone: zone), bytes: zipStore(files), mimeType: 'application/zip'),
      notes: notes,
      events: events,
      tasks: tasks,
      unreadable: unreadable,
      unknownLost: unknown,
      partial: partial,
      locked: locked,
    );
  }

  Future<NoteRecord?> _note(AppDatabase view, String id) async {
    final whole = await _try(() => view.notes.byId(id));
    if (whole != null) return whole;
    final part = await _try(() => view.notes.salvage(id));
    if (part != null) partial++;
    return part;
  }

  Future<T?> _try<T>(Future<T?> Function() read) async {
    try {
      return await read();
    } catch (_) {
      return null;
    }
  }

  Future<List<T>> _list<T>(Future<List<T>> Function() read) async {
    try {
      return await read();
    } catch (_) {
      unknown = true;
      return <T>[];
    }
  }

  /// Mã các hàng đọc được của [table], theo không gian. Gặp trang hỏng thì tìm chỗ đọc tiếp được ở phía sau (nhảy gấp đôi rồi chia đôi),
  /// và cộng số hàng biết là có (đếm qua chỉ mục) mà không lấy được vào [unreadable].
  Future<Map<String, List<String>>> _ids(String table) async {
    final out = <String, List<String>>{};
    var found = 0;
    Future<List<QueryRow>?> page(int from, int limit) async {
      try {
        return await db.customSelect('SELECT rowid AS r, id, workspace_id AS w FROM $table WHERE rowid >= ? ORDER BY rowid LIMIT $limit', variables: [Variable<int>(from)]).get();
      } catch (_) {
        return null;
      }
    }

    void take(QueryRow row) {
      try {
        (out[row.read<String>('w')] ??= []).add(row.read<String>('id'));
        found++;
      } catch (_) {}
    }

    final top = await _try(() async => (await db.customSelect('SELECT rowid AS r FROM $table ORDER BY rowid DESC LIMIT 1').getSingleOrNull())?.read<int>('r'));
    var from = 0, broke = false;
    while (true) {
      var rows = await page(from, 100);
      rows ??= await page(from, 1);
      if (rows != null) {
        if (rows.isEmpty) break;
        rows.forEach(take);
        from = rows.last.read<int>('r') + 1;
        continue;
      }
      broke = true;
      final end = top ?? from + (1 << 20);
      var bad = from, step = 1, good = -1;
      while (good < 0 && bad < end) {
        final probe = min(from + step, end);
        if (await page(probe, 1) != null) {
          good = probe;
        } else {
          bad = probe;
          step *= 2;
        }
      }
      if (good < 0) break;
      while (good - bad > 1) {
        final mid = bad + (good - bad) ~/ 2;
        if (await page(mid, 1) != null) {
          good = mid;
        } else {
          bad = mid;
        }
      }
      from = good;
    }
    final total = await _try(() async => (await db.customSelect('SELECT COUNT(*) AS n FROM $table').getSingle()).read<int>('n'));
    if (total != null) {
      unreadable += max(0, total - found);
    } else if (broke || top == null) {
      unknown = true;
    }
    return out;
  }
}
