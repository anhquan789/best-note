import 'dart:async';

import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/note_record.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/models/day_task.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/models/note_template.dart';
import 'package:best_note/data/meeting/meeting_notes.dart';
import 'package:best_note/data/providers/calendar_providers.dart';
import 'package:best_note/data/providers/event_notes_providers.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/tasks_providers.dart';
import 'package:best_note/data/providers/templates_providers.dart';
import 'package:best_note/data/providers/trash_providers.dart';
import 'package:best_note/data/drift/drift_tasks_repository.dart';
import 'package:best_note/data/repositories/tasks_repository.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override, ProviderListenable;
import 'package:flutter_test/flutter_test.dart';

class _Owner extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

/// Q244 (issue #635): lịch, việc, mẫu ghi chú, thùng rác đọc DB cục bộ nhưng không theo dõi `localWriteTickProvider`, nên dữ liệu kéo về từ máy khác
/// (hoặc ghi từ màn khác) chỉ hiện sau khi provider dựng lại. Test với DB thật (Drift): tự hiện, không nháy khung xương, không ghép trùng, lỗi vẫn hoàn lại.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final now = DateTime(2026, 12, 20, 9);
  late AppDatabase db;
  late ProviderContainer c;

  ProviderContainer make({List<Override> Function(AppDatabase db)? extra}) {
    db = AppDatabase(NativeDatabase.memory(), workspaceId: 'p_u1');
    addTearDown(db.close);
    final c = ProviderContainer(overrides: [
      useLocalDataProvider.overrideWithValue(true),
      currentRoleProvider.overrideWith(_Owner.new),
      currentUserIdProvider.overrideWithValue('u1'),
      clockProvider.overrideWithValue(() => now),
      appDatabaseProvider.overrideWithValue(db),
      ...?extra?.call(db),
    ]);
    addTearDown(c.dispose);
    return c;
  }

  /// Giống lượt kéo về xong: dữ liệu vào DB rồi bộ điều phối báo "đã ghi".
  void pulled() => c.read(localWriteTickProvider.notifier).bump();
  Future<void> settle() => Future<void>.delayed(const Duration(milliseconds: 30));

  /// Ghi lại mọi trạng thái của provider để khẳng định không có lúc nào quay về "đang tải" (nháy khung xương, mất vị trí cuộn).
  List<AsyncValue<T>> track<T>(ProviderListenable<AsyncValue<T>> p) {
    final seen = <AsyncValue<T>>[];
    c.listen(p, (_, n) => seen.add(n), fireImmediately: true);
    return seen;
  }

  void noSkeleton(List<AsyncValue<Object?>> seen) {
    expect(seen.first.hasValue, isTrue, reason: 'đã có dữ liệu ngay từ đầu (đã đợi future)');
    expect(seen.skip(1).where((s) => s.isLoading || s.isRefreshing || s.hasError), isEmpty, reason: 'không quay về trạng thái đang tải');
  }

  CalendarEvent event(String id, String title) => CalendarEvent.timed(id: id, title: title, startUtc: DateTime.utc(2026, 12, 21, 3), endUtc: DateTime.utc(2026, 12, 21, 4), tz: 'UTC');

  test('lịch: sự kiện kéo về tự hiện, không nháy khung xương', () async {
    c = make();
    await c.read(calendarProvider.future);
    final seen = track(calendarProvider);
    await db.events.upsert(event('e1', 'Họp từ máy khác'));
    pulled();
    await settle();
    expect(c.read(calendarProvider).value!.events.map((e) => e.id), ['e1']);
    noSkeleton(seen);
  });

  test('việc: việc kéo về tự hiện, không nháy khung xương', () async {
    c = make();
    await c.read(tasksProvider.future);
    final seen = track(tasksProvider);
    await db.tasks.upsert(DayTask.dated(id: 'k1', title: 'Việc từ máy khác', dueDate: DateTime.utc(2026, 12, 22)));
    pulled();
    await settle();
    expect(c.read(tasksProvider).value!.tasks.map((t) => t.id), ['k1']);
    noSkeleton(seen);
  });

  test('mẫu ghi chú: mẫu của nhóm kéo về tự hiện, mẫu có sẵn vẫn ở đầu, không nháy khung xương', () async {
    c = make();
    final before = await c.read(templatesProvider.future);
    final seen = track(templatesProvider);
    await db.templates.insert(NoteTemplate(id: 'tp9', name: 'Mẫu từ máy khác', description: '', icon: '', colorIndex: 1, createdBy: 'u2', custom: true, blocks: const [TemplateBlock(TemplateBlockKind.paragraph, 'x')]));
    pulled();
    await settle();
    final after = c.read(templatesProvider).value!;
    expect(after.length, before.length + 1);
    expect(after.last.id, 'tp9');
    expect(after.take(before.length).map((t) => t.id), before.map((t) => t.id), reason: 'mẫu có sẵn nguyên ở đầu');
    noSkeleton(seen);
  });

  test('thùng rác: ghi chú bị xóa ở máy khác tự hiện, không nháy khung xương', () async {
    c = make();
    await c.read(trashProvider.future);
    final seen = track(trashProvider);
    await db.notes.insert(NoteRecord(doc: NoteDocument(id: 'n1', title: 'Đã xóa', folderId: '', revision: 2, blocks: const []), updatedAt: now, pinned: false, colorIndex: 0, icon: '', authorId: 'u2', tagIds: const [], deletedAt: now, deletedBy: 'u2'));
    pulled();
    await settle();
    expect(c.read(trashProvider).value!.map((n) => n.id), ['n1']);
    noSkeleton(seen);
  });

  test('dữ liệu kéo về đúng lúc lần tải đầu còn dở: không bị bỏ sót', () async {
    final gate = Completer<void>();
    c = make(extra: (db) => [tasksRepositoryProvider.overrideWithValue(_SlowFirstLoad(db, gate.future))]);
    track(tasksProvider);
    await settle(); // lần đầu đã đọc xong DB (rỗng) nhưng chưa trả về
    await db.tasks.upsert(DayTask.dated(id: 'k1', title: 'Việc từ máy khác', dueDate: DateTime.utc(2026, 12, 22)));
    pulled();
    await settle();
    gate.complete();
    await settle();
    expect(c.read(tasksProvider).value!.tasks.map((t) => t.id), ['k1']);
  });

  test('liên kết sự kiện ⇄ ghi chú kéo về tự hiện, không nháy khung xương (Q245)', () async {
    c = make();
    final seen = track(eventNotesProvider);
    await c.read(eventNotesProvider.future);
    seen.clear();
    await db.eventNotes.upsert(const EventNoteLink(eventId: 'e1', occurrenceStartUtc: null, noteId: 'n1'));
    pulled();
    await settle();
    expect(c.read(eventNotesProvider).value!.map((k) => k.noteId), ['n1']);
    expect(seen.where((x) => x.isLoading), isEmpty);
  });

  test('việc: tạo mới trong lúc danh sách tải lại không hiện hai bản', () async {
    c = make();
    track(tasksProvider); // giữ provider sống (autoDispose)
    await c.read(tasksProvider.future);
    final n = c.read(tasksProvider.notifier);
    final f = n.create('Việc mới', DateTime(2026, 12, 22), id: 'k-new');
    pulled(); // lượt kéo về xong đúng lúc đang lưu
    await f;
    pulled();
    await settle();
    expect(c.read(tasksProvider).value!.tasks.where((t) => t.id == 'k-new'), hasLength(1));
  });

  test('lịch: tạo mới trong lúc danh sách tải lại không hiện hai bản', () async {
    c = make();
    track(calendarProvider);
    await c.read(calendarProvider.future);
    final n = c.read(calendarProvider.notifier);
    final f = n.createTimed(id: 'e-new', title: 'Họp mới', startUtc: DateTime.utc(2026, 12, 21, 3), endUtc: DateTime.utc(2026, 12, 21, 4), tz: 'UTC');
    pulled();
    await f;
    pulled();
    await settle();
    expect(c.read(calendarProvider).value!.events.where((e) => e.id == 'e-new'), hasLength(1));
  });

  test('việc: lỗi ghi vẫn hoàn lại đúng dù danh sách tải lại giữa chừng', () async {
    c = make(extra: (db) => [tasksRepositoryProvider.overrideWithValue(_FailingTasks(db))]);
    track(tasksProvider);
    await c.read(tasksProvider.future);
    final f = c.read(tasksProvider.notifier).create('Sẽ lỗi', DateTime(2026, 12, 22), id: 'k-bad');
    pulled();
    await expectLater(f, throwsA(isA<TaskException>()));
    pulled();
    await settle();
    expect(c.read(tasksProvider).value!.tasks.where((t) => t.id == 'k-bad'), isEmpty);
  });
  test('lịch: sửa rồi xóa rồi hoàn tác khi danh sách tải lại giữa chừng vẫn đúng một bản', () async {
    c = make();
    track(calendarProvider);
    await c.read(calendarProvider.future);
    final n = c.read(calendarProvider.notifier);
    final e = await n.createTimed(id: 'e2', title: 'Họp', startUtc: DateTime.utc(2026, 12, 21, 3), endUtc: DateTime.utc(2026, 12, 21, 4), tz: 'UTC');
    final f = n.edit(e.copyWith(title: 'Họp đổi'));
    pulled();
    final saved = await f;
    final d = n.delete('e2', revision: saved.revision);
    pulled();
    final removed = await d;
    await settle();
    expect(c.read(calendarProvider).value!.events, isEmpty);
    final r = n.restore(removed);
    pulled();
    await r;
    await settle();
    final list = c.read(calendarProvider).value!.events.where((x) => x.id == 'e2').toList();
    expect(list, hasLength(1));
    expect(list.single.title, 'Họp đổi');
  });

  test('việc: đánh dấu xong khi tải lại giữa chừng; thùng rác: khôi phục/xóa hẳn; mẫu: tạo/đổi tên/xóa/hoàn tác', () async {
    c = make();
    track(tasksProvider);
    await c.read(tasksProvider.future);
    final tn = c.read(tasksProvider.notifier);
    await tn.create('A', DateTime(2026, 12, 22), id: 'k2');
    final t = tn.toggleDone('k2');
    pulled();
    expect((await t).done, isTrue);
    await settle();
    expect(c.read(tasksProvider).value!.byId('k2')!.done, isTrue);

    track(trashProvider);
    for (final id in ['t1', 't2']) {
      await db.notes.insert(NoteRecord(doc: NoteDocument(id: id, title: id, folderId: '', revision: 2, blocks: const []), updatedAt: now, pinned: false, colorIndex: 0, icon: '', authorId: 'u1', tagIds: const [], deletedAt: now, deletedBy: 'u1'));
    }
    pulled();
    await settle();
    final trn = c.read(trashProvider.notifier);
    final one = c.read(trashProvider).value!.firstWhere((x) => x.id == 't1');
    final rs = trn.restore(one);
    pulled();
    await rs;
    await settle();
    expect(c.read(trashProvider).value!.map((x) => x.id), ['t2']);
    final ps = trn.purge(c.read(trashProvider).value!.single);
    pulled();
    await ps;
    await settle();
    expect(c.read(trashProvider).value, isEmpty);

    track(templatesProvider);
    await c.read(templatesProvider.future);
    final mn = c.read(templatesProvider.notifier);
    final created = await mn.create('Mẫu mới', const [TemplateBlock(TemplateBlockKind.paragraph, 'x')]);
    final rn = mn.rename(created.id, 'Mẫu đổi tên');
    pulled();
    await rn;
    final del = mn.delete(created.id);
    pulled();
    final gone = await del;
    final undo = mn.undoDelete(gone.template, gone.index);
    pulled();
    await undo;
    await settle();
    final names = c.read(templatesProvider).value!.where((x) => x.custom).map((x) => x.name);
    expect(names, ['Mẫu đổi tên']);
  });
}

class _FailingTasks extends DriftTasksRepository {
  _FailingTasks(super.db) : super(timeZone: () => 'UTC');
  @override
  Future<DayTask> create(DayTask t) async => throw StateError('hỏng');
}

/// Lần tải đầu đọc xong DB nhưng trả về muộn.
class _SlowFirstLoad extends DriftTasksRepository {
  _SlowFirstLoad(super.db, this.gate) : super(timeZone: () => 'UTC');
  final Future<void> gate;
  var _first = true;
  @override
  Future<TasksData> load({required DateTime today, required DateTime from, required DateTime to}) async {
    final first = _first;
    _first = false;
    final r = await super.load(today: today, from: from, to: to);
    if (first) await gate;
    return r;
  }
}
