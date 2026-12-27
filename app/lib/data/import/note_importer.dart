import '../../core/utils/note_style.dart';
import '../db/app_database.dart';
import '../db/note_record.dart';
import '../meeting/meeting_notes.dart';
import '../models/day_task.dart';
import '../models/calendar_event.dart';
import '../models/note_document.dart';
import '../providers/templates_providers.dart' show maxTemplateName;
import '../repositories/calendar_repository.dart';
import '../repositories/event_notes_repository.dart';
import '../repositories/folders_repository.dart';
import '../repositories/note_actions_repository.dart';
import '../repositories/note_documents_repository.dart';
import '../repositories/tags_repository.dart';
import '../repositories/tasks_repository.dart';
import '../repositories/templates_repository.dart';
import '../sync/payloads.dart' show eventNoteKey;
import 'note_import.dart';

/// Số mục mỗi lượt ghi khi kho ghi được cả lô: đủ lớn để nhanh, đủ nhỏ để thanh tiến độ còn chạy và nút Dừng còn ăn.
const importBatch = 200;

typedef _Draft = ({ImportNote source, String folderId, List<String> tagIds});

/// Người dùng dừng lượt nhập: giao dịch được hoàn lại, không còn gì dở dang.
class ImportCancelled implements Exception {
  const ImportCancelled();
}

/// Kết quả một lượt nhập, đủ để hoàn tác.
class ImportResult {
  const ImportResult({required this.noteIds, required this.createdTagIds, this.createdFolderIds = const [], this.eventIds = const [], this.taskIds = const [], this.templateIds = const [], this.noteRevisions = const {}});

  /// Số sửa đổi của từng ghi chú lúc nhập xong: khác đi nghĩa là người dùng đã sửa.
  final Map<String, int> noteRevisions;
  final List<String> noteIds, createdTagIds, createdFolderIds, eventIds, taskIds, templateIds;
}

/// Tạo ghi chú MỚI từ bản xem trước (không bao giờ ghi đè), qua repository của app nên được xếp hàng đồng bộ như thường.
class NoteImporter {
  NoteImporter({required this.db, required this.documents, required this.actions, required this.tags, required this.folders, required this.calendar, required this.tasks, required this.templates, required this.eventNotes, required this.newId, this.now = DateTime.now});
  final AppDatabase db;
  final NoteDocumentsRepository documents;
  final NoteActionsRepository actions;
  final TagsRepository tags;
  final FoldersRepository folders;
  final CalendarRepository calendar;
  final TasksRepository tasks;
  final TemplatesRepository templates;
  final EventNotesRepository eventNotes;
  final String Function() newId;

  /// Giờ lúc nhập: ngày sửa trong tệp không được muộn hơn.
  final DateTime Function() now;

  /// Số thư mục sẽ được tạo mới nếu nhập [preview] (hiện ở màn xem trước).
  Future<int> newFolderCount(ImportPreview preview) async {
    final have = {for (final f in await folders.load()) f.name.trim().toLowerCase()};
    return {
      for (final f in preview.folders) f.name.toLowerCase(),
      for (final n in preview.notes) if (n.folder != null) n.folder!.name.toLowerCase(),
    }.difference(have).length;
  }

  /// Một giao dịch: lỗi giữa chừng thì không tạo gì. Thẻ trùng tên (không phân biệt hoa thường) thì dùng thẻ đang có.
  /// [onProgress] báo (số mục đã xong, tổng số) sau mỗi mục; [isCancelled] trả true thì ném [ImportCancelled] và hoàn lại cả lượt.
  Future<ImportResult> run(ImportPreview preview, {Set<String> members = const {}, void Function(int done, int total)? onProgress, bool Function()? isCancelled}) => db.transaction(() async {
        final total = preview.notes.length + preview.events.length + preview.tasks.length + preview.templates.length;
        var done = 0;
        void step() {
          onProgress?.call(++done, total);
          if (done < total && (isCancelled?.call() ?? false)) throw const ImportCancelled();
        }

        /// Ghi [items] theo đợt rồi báo từng mục; kho không ghi theo lô được thì ghi từng mục.
        Future<void> write<T>(List<T> items, Future<void> Function(List<T>)? all, Future<void> Function(T) one) async {
          if (all == null) {
            for (final x in items) {
              await one(x);
              step();
            }
            return;
          }
          for (var from = 0; from < items.length; from += importBatch) {
            final chunk = items.sublist(from, from + importBatch < items.length ? from + importBatch : items.length);
            await all(chunk);
            for (var i = 0; i < chunk.length; i++) {
              step();
            }
          }
        }

        // Mã trong tệp → mã mới của ghi chú và khối, để nối lại liên kết.
        final noteMap = <String, String>{};
        final blockMap = <String, Map<String, String>>{};
        final byName = {for (final t in await tags.load()) t.name.toLowerCase(): t.id};
        final folderByName = {for (final f in await folders.load()) f.name.trim().toLowerCase(): f.id};
        final noteIds = <String>[], createdTags = <String>[], createdFolders = <String>[];
        // Ghim tính cả ghi chú đang ghim sẵn. Ghim và ngày sửa chỉ ở máy này nên không vào thao tác đồng bộ.
        var pinned = (await db.notes.listActive()).where((n) => n.pinned).length;
        final latest = now().toUtc();
        bool takePin(bool want) {
          if (!want || pinned >= NoteActionsRepository.maxPinned) return false;
          pinned++;
          return true;
        }

        // Tệp là dữ liệu không tin cậy: ngày ở tương lai hoặc trước 1970 thì lấy giờ lúc nhập.
        DateTime? clamp(DateTime? at) => at == null ? null : (at.isAfter(latest) || at.toUtc().year < 1970 ? latest : at);
        final drafts = <_Draft>[];
        // Thư mục và thẻ có trong bản sao lưu, kể cả cái không ghi chú nào dùng. Trùng tên thì dùng cái đang có.
        for (final tag in preview.tags) {
          if (byName.containsKey(tag.name.toLowerCase())) continue;
          final id = (await tags.create(tag.name, tag.colorIndex)).id;
          byName[tag.name.toLowerCase()] = id;
          createdTags.add(id);
        }
        for (final folder in preview.folders) {
          if (folderByName.containsKey(folder.name.toLowerCase())) continue;
          final id = (await folders.create(folder.name, folder.colorIndex)).id;
          folderByName[folder.name.toLowerCase()] = id;
          createdFolders.add(id);
        }
        for (final n in preview.notes) {
          final tagIds = <String>[];
          for (final tag in n.tags) {
            var id = byName[tag.name.toLowerCase()];
            if (id == null) {
              id = (await tags.create(tag.name, tag.colorIndex)).id;
              byName[tag.name.toLowerCase()] = id;
              createdTags.add(id);
            }
            tagIds.add(id);
          }
          var folderId = '';
          if (n.folder case final folder?) {
            var id = folderByName[folder.name.toLowerCase()];
            if (id == null) {
              id = (await folders.create(folder.name, folder.colorIndex)).id;
              folderByName[folder.name.toLowerCase()] = id;
              createdFolders.add(id);
            }
            folderId = id;
          }
          drafts.add((source: n, folderId: folderId, tagIds: tagIds));
        }
        // Mã mới của ghi chú: tự sinh khi ghi theo lô, do kho cấp khi ghi từng ghi chú.
        void remember(ImportNote n, String id, List<DocBlock> blocks) {
          noteIds.add(id);
          if (n.sourceId.isEmpty) return;
          noteMap[n.sourceId] = id;
          blockMap[n.sourceId] = {for (var i = 0; i < blocks.length; i++) n.blocks[i].id: blocks[i].id};
        }

        final bulkNotes = documents is BulkNoteImport ? documents as BulkNoteImport : null;
        await write<_Draft>(
          drafts,
          bulkNotes == null
              ? null
              : (chunk) async {
                  final records = <NoteRecord>[];
                  for (final d in chunk) {
                    final n = d.source;
                    final styled = n.colorIndex != 0 || n.icon.isNotEmpty;
                    final style = styled ? normalizeNoteStyle(n.colorIndex, n.icon) : null;
                    final record = NoteRecord(
                      doc: NoteDocument(id: newId(), title: n.title, folderId: d.folderId, blocks: [for (final b in n.blocks) b.withId(newId())]),
                      updatedAt: clamp(n.updatedAt) ?? latest,
                      pinned: takePin(n.pinned),
                      colorIndex: style?.colorIndex ?? 0,
                      icon: style?.icon ?? '',
                      tagIds: d.tagIds.toSet().toList(),
                    );
                    records.add(record);
                    remember(n, record.id, record.doc.blocks);
                  }
                  await bulkNotes.createImported(records);
                },
          (d) async {
            final n = d.source;
            final blocks = [for (final b in n.blocks) b.withId(newId())];
            final doc = await documents.create(NoteDocument(id: '', title: n.title, folderId: d.folderId, blocks: blocks));
            if (n.colorIndex != 0 || n.icon.isNotEmpty) await actions.setStyle(doc.id, colorIndex: n.colorIndex, icon: n.icon);
            if (d.tagIds.isNotEmpty) await actions.setTags(doc.id, d.tagIds);
            // Đặt sau cùng: các bước trên ghi ngày "bây giờ".
            final at = clamp(n.updatedAt);
            if (at != null) await db.notes.setUpdatedAt(doc.id, at);
            if (takePin(n.pinned)) await db.notes.setPinned(doc.id, true);
            remember(n, doc.id, blocks);
          },
        );
        final eventMap = <String, String>{};
        final eventIds = <String>[], taskIds = <String>[], templateIds = <String>[];
        final events = <CalendarEvent>[];
        for (final e in preview.events) {
          final id = newId();
          final attendees = [for (final a in e.attendees) if (members.contains(a)) a];
          final noteId = noteMap[e.noteId] ?? '';
          events.add(e.allDay
              ? CalendarEvent.allDay(id: id, title: e.title, startDate: e.startDate!, endDate: e.endDate, colorIndex: e.colorIndex, noteId: noteId, rrule: e.rrule, exdates: e.exdates, location: e.location, attendees: attendees, reminders: e.reminders)
              : CalendarEvent.timed(id: id, title: e.title, startUtc: e.startUtc!, endUtc: e.endUtc!, tz: e.tz!, colorIndex: e.colorIndex, noteId: noteId, rrule: e.rrule, exdates: e.exdates, location: e.location, attendees: attendees, reminders: e.reminders));
          eventMap[e.id] = id;
          eventIds.add(id);
        }
        final bulkEvents = calendar is BulkEventImport ? calendar as BulkEventImport : null;
        await write(events, bulkEvents?.createImportedEvents, (e) async => calendar.createEvent(e));
        final newTasks = <DayTask>[];
        for (final t in preview.tasks) {
          final id = newId();
          final noteId = noteMap[t.noteId] ?? '';
          final blockId = blockMap[t.noteId]?[t.blockId] ?? '';
          final assignee = members.contains(t.assigneeId) ? t.assigneeId : '';
          newTasks.add(t.hasTime
              ? DayTask.timed(id: id, title: t.title, dueUtc: t.dueUtc!, tz: t.tz!, done: t.done, assigneeId: assignee, noteId: noteId, blockId: blockId, remindMinutes: t.remindMinutes)
              : DayTask.dated(id: id, title: t.title, dueDate: t.dueDate!, done: t.done, assigneeId: assignee, noteId: noteId, blockId: blockId, remindMinutes: t.remindMinutes));
          taskIds.add(id);
        }
        final bulkTasks = tasks is BulkTaskImport ? tasks as BulkTaskImport : null;
        await write(newTasks, bulkTasks?.createImportedTasks, (t) async => tasks.create(t));
        final names = {for (final t in await templates.load()) t.name.toLowerCase()};
        for (final t in preview.templates) {
          var name = t.name;
          for (var i = 2; names.contains(name.toLowerCase()); i++) {
            name = '${String.fromCharCodes(t.name.runes.take(maxTemplateName - 5))} ($i)';
          }
          names.add(name.toLowerCase());
          final made = await templates.create(name, t.blocks);
          if (templates case final TemplateStyler styler) await styler.restyle(made.id, description: t.description, icon: t.icon, colorIndex: t.colorIndex);
          templateIds.add(made.id);
          step();
        }
        final links = [
          for (final l in preview.links)
            if (eventMap[l.eventId] != null && noteMap[l.noteId] != null) EventNoteLink(eventId: eventMap[l.eventId]!, occurrenceStartUtc: l.occurrenceStartUtc, noteId: noteMap[l.noteId]!),
        ];
        if (eventNotes case final BulkEventNoteImport bulk) {
          for (var from = 0; from < links.length; from += importBatch) {
            await bulk.linkImported(links.sublist(from, from + importBatch < links.length ? from + importBatch : links.length));
          }
        } else {
          for (final l in links) {
            await eventNotes.link(l);
          }
        }
        final made = noteIds.toSet();
        final revisions = {
          for (final r in await db.raw('SELECT id, revision FROM notes WHERE workspace_id = ?', [db.workspaceId]))
            if (made.contains(r['id'])) r['id']! as String: r['revision']! as int,
        };
        return ImportResult(noteRevisions: revisions, noteIds: noteIds, createdTagIds: createdTags, createdFolderIds: createdFolders, eventIds: eventIds, taskIds: taskIds, templateIds: templateIds);
      });

  /// Đưa đúng những ghi chú vừa nhập vào thùng rác (khôi phục được nếu bấm nhầm); gỡ thẻ và thư mục do lượt nhập tạo mà không ghi chú nào khác dùng.
  /// Thứ nào máy chủ chắc chắn chưa nhận thì bỏ hẳn khỏi máy cùng thao tác đang chờ: hoàn tác trước khi gửi thì không gửi gì lên (Q332).
  /// Ghi chú người dùng đã sửa sau khi nhập thì luôn vào thùng rác (tệp nhập không có phần sửa đó). Trả số ghi chú vào thùng rác.
  Future<int> undo(ImportResult result) => db.transaction(() async {
        var trashed = 0;
        Future<void> drop(String entity, String id, Future<void> Function() remove) async {
          final unsent = await db.outbox.neverSent(entity, id);
          await remove();
          if (unsent) await db.outbox.removeForEntity(entity, id);
        }

        final linkKeys = <String, List<String>>{};
        if (result.eventIds.isNotEmpty) {
          for (final l in await db.eventNotes.all()) {
            (linkKeys[l.eventId] ??= []).add(eventNoteKey(l));
          }
        }
        for (final id in result.eventIds) {
          final cur = await db.events.byId(id);
          if (cur == null) continue;
          final unsentLinks = [for (final key in linkKeys[id] ?? const <String>[]) if (await db.outbox.neverSent('event_note', key)) key];
          await drop('event', id, () async => calendar.deleteEvent(id, revision: cur.revision)); // gỡ luôn liên kết tờ họp
          for (final key in unsentLinks) {
            await db.outbox.removeForEntity('event_note', key);
          }
        }
        if (tasks case final TaskRemover remover) {
          for (final id in result.taskIds) {
            await drop('task', id, () => remover.remove(id));
          }
        }
        for (final id in result.templateIds) {
          await drop('template', id, () => templates.delete(id));
        }
        for (final id in result.noteIds) {
          // `discard` tự hủy thao tác chờ của ghi chú chưa từng gửi.
          final cur = await db.notes.byId(id);
          if (cur == null) continue; // người dùng đã xóa hẳn
          if (cur.doc.revision == result.noteRevisions[id] && await db.outbox.neverSent('note', id)) {
            await documents.discard(id);
          } else {
            await actions.trash(id);
            trashed++;
          }
        }
        final used = {for (final n in await db.notes.listActive()) ...n.tagIds};
        for (final id in result.createdTagIds) {
          if (!used.contains(id)) await drop('tag', id, () => tags.delete(id));
        }
        // Ghi chú khác đã vào thư mục mới (kể cả đang ở thùng rác) thì giữ thư mục để khôi phục không mất chỗ.
        final imported = result.noteIds.toSet();
        final occupied = {for (final n in [...await db.notes.listActive(), ...await db.notes.listTrashed()]) if (!imported.contains(n.id)) n.doc.folderId};
        for (final id in result.createdFolderIds) {
          if (!occupied.contains(id)) await drop('folder', id, () => folders.delete(id, notesToTrash: false));
        }
        return trashed;
      });
}
