import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/state/app_state.dart';
import '../../core/utils/ids.dart';
import '../../core/utils/zoned_time.dart';
import '../fake/fake_tasks_repository.dart';
import '../models/day_task.dart';
import '../repositories/tasks_repository.dart';

/// Bản release phải nối repository thật (M4); chỉ debug/test dùng bản giả.
final tasksRepositoryProvider = Provider<TasksRepository>((ref) {
  if (kReleaseMode) throw UnimplementedError('TasksRepository thật chưa được nối (M4). Ghi đè tasksRepositoryProvider.');
  return FakeTasksRepository();
});

/// Sinh mã việc mới (UUID máy khách); thay được trong test.
final taskIdProvider = Provider<String Function()>((ref) => newUuid);

const maxTaskTitle = 200;

/// Kiểm tên việc đã cắt khoảng trắng: không rỗng, tối đa [maxTaskTitle] ký tự (đếm theo ký tự). null = hợp lệ.
String? validateTaskTitle(String raw) {
  final t = raw.trim();
  if (t.isEmpty) return 'Nhập tên việc trước khi thêm.';
  if (t.runes.length > maxTaskTitle) return 'Tên tối đa $maxTaskTitle ký tự, đang dư ${t.runes.length - maxTaskTitle}';
  return null;
}

/// Việc có hạn, NGUỒN DUY NHẤT cho lịch ngày. Cùng quy ước CalendarNotifier: cập nhật lạc quan, hoàn lại khi lỗi nhưng CHỈ khi bản hiện tại
/// vẫn là bản lạc quan mình đặt, kiểm quyền (editor+) và tên trong notifier, id UUID máy khách, revision để phát hiện xung đột.
class TasksNotifier extends AsyncNotifier<List<DayTask>> {
  @override
  Future<List<DayTask>> build() => ref.watch(tasksRepositoryProvider).load(ref.watch(clockProvider)());

  List<DayTask> get _items => state.asData?.value ?? const [];
  TasksRepository get _repo => ref.read(tasksRepositoryProvider);

  void _requireEdit() {
    if (!ref.read(currentRoleProvider).canEdit) throw const TaskException('Bạn không có quyền sửa việc');
  }

  /// Thêm việc hạn vào ngày [due] (có thể kèm giờ). [id] giữ nguyên khi thử lại để việc tạo lặp lại không bị trùng.
  Future<DayTask> create(String title, DateTime due, {String? id, int? timeMinutes}) async {
    _requireEdit();
    final err = validateTaskTitle(title);
    if (err != null) throw TaskException(err);
    if (state.asData == null) throw const TaskException('Danh sách việc chưa tải xong, thử lại sau giây lát.');
    final tz = ref.read(viewerTzProvider);
    final taskId = id ?? newUuid();
    final day = DateTime(due.year, due.month, due.day);
    // Chỉ có ngày: ngày thuần UTC (mọi người thấy cùng ngày). Có giờ: UTC + múi giờ người đặt (hiển thị theo múi giờ người xem).
    final draft = timeMinutes == null
        ? DayTask.dated(id: taskId, title: title.trim(), dueDate: day)
        : DayTask.timed(id: taskId, title: title.trim(), dueUtc: utcFromWall(DateTime(day.year, day.month, day.day, timeMinutes ~/ 60, timeMinutes % 60), tz), tz: tz);
    state = AsyncData([for (final t in _items) if (t.id != draft.id) t, draft]);
    try {
      final saved = await _repo.create(draft);
      _swap(draft, saved);
      return saved;
    } on TaskException {
      _swap(draft, null);
      rethrow;
    } catch (_) {
      _swap(draft, null);
      throw const TaskException('Không lưu được việc. Kiểm tra mạng rồi thử lại.');
    }
  }

  Future<DayTask> toggleDone(String id) => _edit(id, (t) => t.copyWith(done: !t.done));

  /// Đặt giờ cho việc ([minutes] null = bỏ giờ, chỉ giữ ngày hạn).
  Future<DayTask> setTime(String id, int? minutes) {
    final tz = ref.read(viewerTzProvider);
    return _edit(id, (t) => minutes == null ? t.withoutTime(tz) : t.withTime(minutes, tz));
  }

  Future<DayTask> _edit(String id, DayTask Function(DayTask) change) async {
    _requireEdit();
    final before = _items.where((t) => t.id == id).firstOrNull;
    if (before == null) throw const TaskException('Không tìm thấy việc (có thể đã bị xóa).');
    final next = change(before);
    state = AsyncData([for (final t in _items) t.id == id ? next : t]);
    try {
      final saved = await _repo.update(next);
      _swap(next, saved);
      return saved;
    } on TaskException catch (e) {
      // Xung đột: danh sách quay về bản mới; lỗi thường: về bản cũ. Chỉ khi chưa có thay đổi nào khác lên việc này.
      _swap(next, e.remote ?? before);
      rethrow;
    } catch (_) {
      _swap(next, before);
      throw const TaskException('Không lưu được việc. Kiểm tra mạng rồi thử lại.');
    }
  }

  /// Thay [expected] bằng [replacement] (null = bỏ) CHỈ khi danh sách vẫn giữ đúng bản lạc quan đó (cùng đối tượng).
  void _swap(DayTask expected, DayTask? replacement) {
    final now = _items.where((t) => t.id == expected.id).firstOrNull;
    if (!identical(now, expected)) return;
    state = AsyncData([for (final t in _items) if (t.id != expected.id) t else ?replacement]);
  }
}

final tasksProvider = AsyncNotifierProvider.autoDispose<TasksNotifier, List<DayTask>>(
  TasksNotifier.new,
  retry: (_, _) => null,
  dependencies: [tasksRepositoryProvider],
);
