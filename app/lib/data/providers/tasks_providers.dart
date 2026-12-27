import '../../core/state/prefs.dart';
import '../../core/state/now.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'dart:ui' show Locale;

import '../../l10n/app_localizations.dart';
import '../errors/err_code.dart';
import 'silent_reload.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/state/app_state.dart';
import '../../core/utils/ids.dart';
import '../../core/utils/zoned_time.dart';
import '../drift/drift_tasks_repository.dart';
import 'calendar_range_providers.dart';
import 'database_providers.dart';
import 'editor_providers.dart';
import '../repositories/note_documents_repository.dart';
import '../fake/fake_tasks_repository.dart';
import '../models/day_task.dart';
import '../models/note_document.dart';
import '../tasks/note_tasks.dart';
import '../repositories/tasks_repository.dart';

/// Bản release phải nối repository thật (M4); chỉ debug/test dùng bản giả.
final tasksRepositoryProvider = Provider<TasksRepository>((ref) {
  if (ref.watch(useLocalDataProvider)) return DriftTasksRepository(ref.watch(appDatabaseProvider), timeZone: () => ref.read(viewerTzProvider), outbox: ref.watch(outboxRecorderProvider));
  return FakeTasksRepository();
});

/// Sinh mã việc mới (UUID máy khách); thay được trong test.
final taskIdProvider = Provider<String Function()>((ref) => newUuid);

const maxTaskTitle = 200;

/// Nguồn của việc sinh từ khối: còn khối, mất khối, hay không còn ghi chú trên máy này.
enum TaskSource { block, blockGone, noteGone }

final taskSourceProvider = FutureProvider.autoDispose.family<TaskSource, ({String noteId, String blockId})>((ref, key) async {
  ref.listen(localWriteTickProvider, (_, _) => ref.invalidateSelf());
  try {
    final doc = await ref.watch(noteDocumentsRepositoryProvider).load(key.noteId);
    return doc.blocks.any((b) => b.id == key.blockId) ? TaskSource.block : TaskSource.blockGone;
  } on DocumentException {
    return TaskSource.noteGone;
  }
});

/// Các việc đang được lưu (để giao diện hiện trạng thái đang lưu và bỏ qua chạm lặp). Hết khi lưu xong, kể cả khi lỗi và đã hoàn tác.
class TaskSavingNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => const {};
  void begin(String id) => state = {...state, id};
  void end(String id) => state = {...state}..remove(id);
}

final taskSavingProvider = NotifierProvider<TaskSavingNotifier, Set<String>>(TaskSavingNotifier.new);

/// Kiểm tên việc đã cắt khoảng trắng: không rỗng, tối đa [maxTaskTitle] ký tự (đếm theo ký tự). null = hợp lệ.
String? validateTaskTitle(String raw) {
  final t = raw.trim();
  if (t.isEmpty) return ErrCode.taskTitleEmpty.msg;
  if (t.runes.length > maxTaskTitle) return lookupAppLocalizations(const Locale('vi')).wsfNameTooLong(maxTaskTitle, t.runes.length - maxTaskTitle);
  return null;
}

/// Việc có hạn, NGUỒN DUY NHẤT cho lịch ngày. Cùng quy ước CalendarNotifier: cập nhật lạc quan, hoàn lại khi lỗi nhưng CHỈ khi bản hiện tại
/// vẫn là bản lạc quan mình đặt, kiểm quyền (editor+) và tên trong notifier, id UUID máy khách, revision để phát hiện xung đột.
class TasksNotifier extends AsyncNotifier<TasksData> {
  late SilentReload<TasksData> _reload;

  Future<TasksData> _load({required bool watch}) {
    final n = viewerWall((watch ? ref.watch(clockProvider) : ref.read(clockProvider))(), watch ? ref.watch(profileTzProvider) : ref.read(profileTzProvider));
    final today = DateTime(n.year, n.month, n.day);
    // Cùng khoảng với lịch: 2 tháng trước tới hết tháng thứ 2 sau.
    final repo = watch ? ref.watch(tasksRepositoryProvider) : ref.read(tasksRepositoryProvider);
    return _withViewed(repo, today, DateTime(today.year, today.month - 2, 1), DateTime(today.year, today.month + 3, 0));
  }

  /// Khoảng nền, cộng việc ở khoảng đang xem và việc chưa xong đã quá hạn từ trước (Q299).
  Future<TasksData> _withViewed(TasksRepository repo, DateTime today, DateTime from, DateTime to) async {
    final base = await repo.load(today: today, from: from, to: to);
    if (repo is! TaskRangeSource) return base;
    final source = repo as TaskRangeSource;
    final tasks = {for (final t in base.tasks) t.id: t};
    final want = ref.read(calendarRangeProvider);
    for (final t in [...await source.openBefore(from), if (want != null) ...await source.range(want.$1, want.$2)]) {
      tasks[t.id] = t;
    }
    return base.copyWith(tasks: tasks.values.toList());
  }

  @override
  Future<TasksData> build() {
    // Việc kéo về từ máy khác (hoặc ghi từ màn khác) tự hiện: đọc lại lặng lẽ khi DB cục bộ có ghi mới (Q244).
    _reload = SilentReload(
      hold: () => ref.keepAlive().close,
      load: () async {
        await future; // lần tải đầu còn dở thì chờ xong, tránh bị kết quả cũ đè
        return _load(watch: false);
      },
      apply: (d) {
        if (state.hasValue) state = AsyncData(d);
      },
    );
    ref.onDispose(_reload.dispose);
    ref.listen(localWriteTickProvider, (_, _) => _reload.request());
    ref.listen(calendarRangeProvider, (_, _) {
      if (ref.read(tasksRepositoryProvider) is TaskRangeSource) _reload.request();
    });
    return _load(watch: true);
  }

  TasksData? get _data => state.asData?.value;
  List<DayTask> get _items => _data?.tasks ?? const [];
  void _set(List<DayTask> list) => state = AsyncData(_data!.copyWith(tasks: list));
  TasksRepository get _repo => ref.read(tasksRepositoryProvider);

  void _requireEdit() {
    if (!ref.read(currentRoleProvider).canEdit) throw TaskException(ErrCode.noPermEditTask.msg);
  }

  /// Thêm việc hạn vào ngày [due] (có thể kèm giờ). [id] giữ nguyên khi thử lại để việc tạo lặp lại không bị trùng.
  Future<DayTask> create(String title, DateTime due, {String? id, int? timeMinutes}) async {
    _requireEdit();
    final err = validateTaskTitle(title);
    if (err != null) throw TaskException(err);
    if (_data == null) throw TaskException(ErrCode.tasksNotLoaded.msg);
    final tz = ref.read(viewerTzProvider);
    final taskId = id ?? newUuid();
    final day = DateTime(due.year, due.month, due.day);
    // Chỉ có ngày: ngày thuần UTC (mọi người thấy cùng ngày). Có giờ: UTC + múi giờ người đặt (hiển thị theo múi giờ người xem).
    final draft = timeMinutes == null
        ? DayTask.dated(id: taskId, title: title.trim(), dueDate: day)
        : DayTask.timed(id: taskId, title: title.trim(), dueUtc: utcFromWall(DateTime(day.year, day.month, day.day, timeMinutes ~/ 60, timeMinutes % 60), tz), tz: tz);
    _set([for (final t in _items) if (t.id != draft.id) t, draft]);
    _reload.begin();
    try {
      final saved = await _repo.create(draft);
      _swap(draft, saved);
      return saved;
    } on TaskException {
      _swap(draft, null);
      rethrow;
    } catch (e) {
      _swap(draft, null);
      throw TaskException(failCode(e, ErrCode.taskSaveFailed).msg);
    } finally {
      _reload.end();
    }
  }

  /// Giao việc từ khối [blockId] của ghi chú [doc]: tạo việc mới hoặc cập nhật việc đã gắn với khối đó (giữ id, revision và trạng thái xong). Trả về bản đã lưu.
  /// Chỉ chủ sở hữu, quản trị viên, người chỉnh sửa; người nhận phải thuộc [members]. Cùng quy ước lạc quan/hoàn lại như [create].
  Future<DayTask> assignFromBlock(NoteDocument doc, String blockId, {String assigneeId = '', required DateTime due, int? timeMinutes, required Set<String> members, int? remindMinutes, bool setRemind = false}) async {
    _requireAssign();
    if (_data == null) throw TaskException(ErrCode.tasksNotLoaded.msg);
    final tz = ref.read(viewerTzProvider);
    final day = DateTime(due.year, due.month, due.day);
    final DayTask built;
    try {
      built = taskFromBlock(doc, blockId,
          id: ref.read(taskIdProvider)(),
          assigneeId: assigneeId,
          members: members,
          dueDate: timeMinutes == null ? day : null,
          dueUtc: timeMinutes == null ? null : utcFromWall(DateTime(day.year, day.month, day.day, timeMinutes ~/ 60, timeMinutes % 60), tz),
          tz: timeMinutes == null ? null : tz,
          remindMinutes: remindMinutes);
    } on NoteTaskException catch (e) {
      throw TaskException(e.message);
    }
    final existing = _items.where((t) => t.noteId == doc.id && t.blockId == blockId).firstOrNull;
    if (existing == null) return _createDraft(built);
    final remind = setRemind ? built.remindMinutes : existing.remindMinutes;
    final next = built.hasTime
        ? DayTask.timed(id: existing.id, title: built.title, dueUtc: built.dueUtc!, tz: built.tz!, done: existing.done, revision: existing.revision, assigneeId: built.assigneeId, noteId: built.noteId, blockId: built.blockId, remindMinutes: remind)
        : DayTask.dated(id: existing.id, title: built.title, dueDate: built.dueDate!, done: existing.done, revision: existing.revision, assigneeId: built.assigneeId, noteId: built.noteId, blockId: built.blockId, remindMinutes: remind);
    return _edit(existing.id, (_) => next);
  }

  /// Đổi người được giao của việc [id] ('' = bỏ giao); người nhận phải thuộc [members].
  Future<DayTask> setAssignee(String id, String assigneeId, {required Set<String> members}) async {
    _requireAssign();
    if (assigneeId.isNotEmpty && !members.contains(assigneeId)) throw TaskException(ErrCode.assigneeGone.msg);
    return await _edit(id, (t) => t.copyWith(assigneeId: assigneeId));
  }

  /// Kéo trạng thái xong và tiêu đề từ ghi chú [doc] về các việc gắn với nó (không ghi nếu không có gì đổi; việc mồ côi giữ nguyên); trả số việc đã cập nhật.
  /// Người không sửa được thì không làm gì (0). Lỗi lưu một việc không chặn các việc khác; xong hết mới ném lỗi đầu tiên để nơi gọi báo người dùng (Q312).
  Future<int> syncFromNote(NoteDocument doc) async {
    if (!ref.read(currentRoleProvider).canEdit || _data == null) return 0;
    var changed = 0;
    TaskException? failed;
    for (final t in tasksOfNote(_items, doc.id)) {
      final s = syncTaskFromDocument(t, doc);
      if (s.orphaned || identical(s.task, t)) continue;
      try {
        await _edit(t.id, (_) => s.task);
        changed++;
      } on TaskException catch (e) {
        failed ??= e;
      }
    }
    if (failed != null) throw failed;
    return changed;
  }

  void _requireAssign() {
    if (!canAssignTasks(ref.read(currentRoleProvider))) throw TaskException(ErrCode.noPermAssignTask.msg);
  }

  Future<DayTask> _createDraft(DayTask draft) async {
    _set([for (final t in _items) if (t.id != draft.id) t, draft]);
    _reload.begin();
    try {
      final saved = await _repo.create(draft);
      _swap(draft, saved);
      return saved;
    } on TaskException {
      _swap(draft, null);
      rethrow;
    } catch (e) {
      _swap(draft, null);
      throw TaskException(failCode(e, ErrCode.taskSaveFailed).msg);
    } finally {
      _reload.end();
    }
  }

  Future<DayTask> toggleDone(String id) => _edit(id, (t) => t.copyWith(done: !t.done));

  /// Đặt giờ cho việc ([minutes] null = bỏ giờ, chỉ giữ ngày hạn).
  Future<DayTask> setTime(String id, int? minutes) {
    final tz = ref.read(viewerTzProvider);
    return _edit(id, (t) => minutes == null ? t.withoutTime(tz) : t.withTime(minutes, tz));
  }

  /// Sửa việc [id]; chỉ tham số khác null được đổi. Tên của việc sinh từ khối ghi chú lấy từ khối nên không đổi ở đây,
  /// trừ khi [detached] (khối hay ghi chú không còn).
  Future<DayTask> edit(String id, {String? title, DateTime? day, ({int? minutes})? time, ({int? minutes})? remind, bool detached = false}) async {
    _checkTitle(title);
    return _edit(id, (t) => _changed(t, title: title, day: day, time: time, remind: remind, detached: detached));
  }

  void _checkTitle(String? title) {
    final err = title == null ? null : validateTaskTitle(title);
    if (err != null) throw TaskException(err);
  }

  DayTask _changed(DayTask t, {String? title, DateTime? day, ({int? minutes})? time, ({int? minutes})? remind, bool detached = false}) {
    final tz = ref.read(viewerTzProvider);
    final name = title == null || (t.blockId.isNotEmpty && !detached) ? t.title : title.trim();
    final alarm = remind == null ? t.remindMinutes : remind.minutes;
    // Không đổi ngày giờ thì giữ nguyên thời điểm và múi giờ gốc.
    if (day == null && time == null) return t.copyWith(title: name, remindMinutes: alarm, clearRemind: alarm == null);
    final d = day ?? t.dayIn(tz);
    final m = time == null ? t.minutesIn(tz) : time.minutes;
    return m == null
        ? DayTask.dated(id: t.id, title: name, dueDate: d, done: t.done, revision: t.revision, assigneeId: t.assigneeId, noteId: t.noteId, blockId: t.blockId, remindMinutes: alarm)
        : DayTask.timed(id: t.id, title: name, dueUtc: utcFromWall(DateTime(d.year, d.month, d.day, m ~/ 60, m % 60), tz), tz: tz, done: t.done, revision: t.revision, assigneeId: t.assigneeId, noteId: t.noteId, blockId: t.blockId, remindMinutes: alarm);
  }

  /// Xóa việc [id], trả về việc đã xóa để hoàn tác. Khối trong ghi chú (nếu có) giữ nguyên.
  Future<DayTask> remove(String id) async {
    _requireEdit();
    final before = _items.where((t) => t.id == id).firstOrNull;
    final repo = _repo;
    if (before == null) throw TaskException(ErrCode.taskNotFoundDeleted.msg);
    if (repo is! TaskRemover) throw TaskException(ErrCode.taskSaveFailed.msg);
    _set([for (final t in _items) if (t.id != id) t]);
    _reload.begin();
    try {
      await (repo as TaskRemover).remove(id);
      return before;
    } catch (e) {
      if (_items.every((t) => t.id != id)) _set([..._items, before]);
      throw TaskException(failCode(e, ErrCode.taskSaveFailed).msg);
    } finally {
      _reload.end();
    }
  }

  /// Tạo lại việc đã xóa (Hoàn tác, hoặc bị xóa ở nơi khác khi đang sửa), kèm các thay đổi nếu có, bằng MỘT lần ghi.
  /// Mã MỚI: máy chủ không cho ghi đè bản ghi đã xóa.
  Future<DayTask> recreate(DayTask original, {String? title, DateTime? day, ({int? minutes})? time, ({int? minutes})? remind, bool detached = false}) async {
    _requireEdit();
    _checkTitle(title);
    final removed = _changed(original, title: title, day: day, time: time, remind: remind, detached: detached);
    final id = ref.read(taskIdProvider)();
    return _createDraft(removed.hasTime
        ? DayTask.timed(id: id, title: removed.title, dueUtc: removed.dueUtc!, tz: removed.tz!, done: removed.done, assigneeId: removed.assigneeId, noteId: removed.noteId, blockId: removed.blockId, remindMinutes: removed.remindMinutes)
        : DayTask.dated(id: id, title: removed.title, dueDate: removed.dueDate!, done: removed.done, assigneeId: removed.assigneeId, noteId: removed.noteId, blockId: removed.blockId, remindMinutes: removed.remindMinutes));
  }

  Future<DayTask> _edit(String id, DayTask Function(DayTask) change) async {
    _requireEdit();
    final before = _items.where((t) => t.id == id).firstOrNull;
    if (before == null) throw TaskException(ErrCode.taskNotFoundDeleted.msg);
    final next = change(before);
    _set([for (final t in _items) t.id == id ? next : t]);
    final saving = ref.read(taskSavingProvider.notifier)..begin(id);
    _reload.begin();
    try {
      final saved = await _repo.update(next);
      _swap(next, saved);
      return saved;
    } on TaskException catch (e) {
      // Xung đột: danh sách quay về bản mới; lỗi thường: về bản cũ. Chỉ khi chưa có thay đổi nào khác lên việc này.
      _swap(next, e.remote ?? before);
      rethrow;
    } catch (e) {
      _swap(next, before);
      throw TaskException(failCode(e, ErrCode.taskSaveFailed).msg);
    } finally {
      saving.end(id);
      _reload.end();
    }
  }

  /// Thay [expected] bằng [replacement] (null = bỏ) CHỈ khi danh sách vẫn giữ đúng bản lạc quan đó (cùng đối tượng).
  void _swap(DayTask expected, DayTask? replacement) {
    final now = _items.where((t) => t.id == expected.id).firstOrNull;
    if (!identical(now, expected)) return;
    _set([for (final t in _items) if (t.id != expected.id) t else ?replacement]);
  }
}

final tasksProvider = AsyncNotifierProvider.autoDispose<TasksNotifier, TasksData>(
  TasksNotifier.new,
  retry: (_, _) => null,
  dependencies: [tasksRepositoryProvider],
);

/// Số lần dựng chỉ mục (để test khẳng định tick phút không dựng lại).
@visibleForTesting
int taskIndexBuildCount = 0;

/// Chỉ mục việc theo ngày của người xem; tính lại chỉ khi dữ liệu việc hoặc múi giờ đổi (không phụ thuộc đồng hồ).
final taskIndexProvider = Provider.autoDispose<TaskIndex?>(
  (ref) {
    final data = ref.watch(tasksProvider).asData?.value;
    if (data == null) return null;
    taskIndexBuildCount++;
    return TaskIndex.build(data, ref.watch(viewerTzProvider));
  },
  dependencies: [tasksProvider, viewerTzProvider],
);
