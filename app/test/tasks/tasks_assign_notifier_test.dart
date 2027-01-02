import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/data/fake/fake_tasks_repository.dart';
import 'package:best_note/data/models/day_task.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/providers/tasks_providers.dart';
import 'package:best_note/data/repositories/tasks_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _Role extends CurrentRoleNotifier {
  _Role(this.r);
  final WorkspaceRole r;
  @override
  WorkspaceRole build() => r;
}

/// Kho lưu hỏng đúng một việc.
class _FailOne extends FakeTasksRepository {
  _FailOne() : super(empty: true);
  String? badId;
  @override
  Future<DayTask> update(DayTask task) async => task.id == badId ? throw const TaskException('hỏng') : super.update(task);
}

const vn = 'Asia/Ho_Chi_Minh';
const members = {'u1', 'u2', 'u3'};
final due = DateTime(2026, 10, 28);

NoteDocument doc({List<DocBlock>? blocks}) => NoteDocument(id: 'n1', title: 'Họp', blocks: blocks ?? const [
      DocBlock(id: 't1', kind: DocBlockKind.task, text: 'Gửi báo giá'),
      DocBlock(id: 't2', kind: DocBlockKind.task, text: 'Chốt lịch'),
      DocBlock(id: 'p', kind: DocBlockKind.paragraph, text: 'Ghi chú'),
    ]);

ProviderContainer make(FakeTasksRepository repo, {WorkspaceRole role = WorkspaceRole.owner}) {
  var n = 0;
  final c = ProviderContainer(overrides: [
    tasksRepositoryProvider.overrideWithValue(repo),
    clockProvider.overrideWithValue(() => DateTime(2026, 10, 26, 10)),
    currentRoleProvider.overrideWith(() => _Role(role)),
    taskIdProvider.overrideWithValue(() => 'k${n++}'),
  ]);
  addTearDown(c.dispose);
  c.listen(tasksProvider, (_, _) {});
  return c;
}

void main() {
  group('assignFromBlock', () {
    test('tạo việc mới có liên kết ghi chú, người nhận và hạn chỉ-có-ngày; hiện ngay (lạc quan) rồi thay bằng bản đã lưu', () async {
      final c = make(FakeTasksRepository(empty: true));
      await c.read(tasksProvider.future);
      final f = c.read(tasksProvider.notifier).assignFromBlock(doc(), 't1', assigneeId: 'u2', due: due, members: members);
      expect(c.read(tasksProvider).value!.tasks.where((t) => t.blockId == 't1'), hasLength(1), reason: 'lạc quan');
      final t = await f;
      expect((t.id, t.title, t.assigneeId, t.noteId, t.blockId), ('k0', 'Gửi báo giá', 'u2', 'n1', 't1'));
      expect(t.hasTime, isFalse);
      expect(t.dueDate, DateTime.utc(2026, 10, 28));
      expect(t.revision, greaterThan(0));
      expect(c.read(tasksProvider).value!.byId('k0')!.revision, t.revision);
    });

    test('có giờ: lưu UTC theo múi giờ người xem', () async {
      final c = make(FakeTasksRepository(empty: true));
      await c.read(tasksProvider.future);
      final t = await c.read(tasksProvider.notifier).assignFromBlock(doc(), 't1', due: due, timeMinutes: 15 * 60, members: members);
      expect((t.hasTime, t.tz, t.dueUtc), (true, vn, DateTime.utc(2026, 10, 28, 8)));
      expect(t.assigneeId, '');
    });

    test('giao lại cùng khối: cập nhật việc đang có (cùng id, revision tăng), không tạo việc thứ hai', () async {
      final c = make(FakeTasksRepository(empty: true));
      await c.read(tasksProvider.future);
      final n = c.read(tasksProvider.notifier);
      final a = await n.assignFromBlock(doc(), 't1', assigneeId: 'u2', due: due, members: members);
      final b = await n.assignFromBlock(doc(), 't1', assigneeId: 'u3', due: DateTime(2026, 10, 30), members: members);
      expect(b.id, a.id);
      expect(b.revision, greaterThan(a.revision));
      expect((b.assigneeId, b.dueDate), ('u3', DateTime.utc(2026, 10, 30)));
      expect(c.read(tasksProvider).value!.tasks.where((t) => t.blockId == 't1'), hasLength(1));
    });

    test('giao lại giữ trạng thái xong hiện có của việc nhưng lấy tên mới từ khối', () async {
      final c = make(FakeTasksRepository(empty: true));
      await c.read(tasksProvider.future);
      final n = c.read(tasksProvider.notifier);
      final a = await n.assignFromBlock(doc(), 't1', due: due, members: members);
      await n.toggleDone(a.id);
      final renamed = doc(blocks: const [DocBlock(id: 't1', kind: DocBlockKind.task, text: 'Gửi báo giá v2')]);
      final b = await n.assignFromBlock(renamed, 't1', assigneeId: 'u2', due: due, members: members);
      expect((b.done, b.title), (true, 'Gửi báo giá v2'));
    });

    test('giao lại việc CÓ GIỜ cũng giữ trạng thái xong hiện có', () async {
      final c = make(FakeTasksRepository(empty: true));
      await c.read(tasksProvider.future);
      final n = c.read(tasksProvider.notifier);
      final a = await n.assignFromBlock(doc(), 't1', due: due, timeMinutes: 9 * 60, members: members);
      await n.toggleDone(a.id);
      final b = await n.assignFromBlock(doc(), 't1', assigneeId: 'u2', due: due, timeMinutes: 10 * 60, members: members);
      expect((b.done, b.hasTime, b.assigneeId), (true, true, 'u2'));
    });

    test('người bình luận và người xem không giao được (kiểm quyền trong notifier)', () async {
      for (final role in [WorkspaceRole.commenter, WorkspaceRole.viewer]) {
        final c = make(FakeTasksRepository(empty: true), role: role);
        await c.read(tasksProvider.future);
        await expectLater(c.read(tasksProvider.notifier).assignFromBlock(doc(), 't1', due: due, members: members), throwsA(isA<TaskException>()), reason: '$role');
        expect(c.read(tasksProvider).value!.tasks, isEmpty);
      }
    });

    test('dữ liệu sai (người nhận lạ, khối không phải việc, thiếu ngày) → TaskException, không tạo gì', () async {
      final c = make(FakeTasksRepository(empty: true));
      await c.read(tasksProvider.future);
      final n = c.read(tasksProvider.notifier);
      await expectLater(n.assignFromBlock(doc(), 't1', assigneeId: 'ghost', due: due, members: members), throwsA(isA<TaskException>()));
      await expectLater(n.assignFromBlock(doc(), 'p', due: due, members: members), throwsA(isA<TaskException>()));
      await expectLater(n.assignFromBlock(doc(), 'zzz', due: due, members: members), throwsA(isA<TaskException>()));
      expect(c.read(tasksProvider).value!.tasks, isEmpty);
    });

    test('repository lỗi khi tạo: hoàn lại danh sách', () async {
      final c = make(FakeTasksRepository(empty: true, failSave: true));
      await c.read(tasksProvider.future);
      await expectLater(c.read(tasksProvider.notifier).assignFromBlock(doc(), 't1', due: due, members: members), throwsA(isA<TaskException>()));
      expect(c.read(tasksProvider).value!.tasks, isEmpty);
    });

    test('repository lỗi khi giao lại: việc về bản cũ', () async {
      final repo = FakeTasksRepository(empty: true);
      final c = make(repo);
      await c.read(tasksProvider.future);
      final n = c.read(tasksProvider.notifier);
      final a = await n.assignFromBlock(doc(), 't1', assigneeId: 'u2', due: due, members: members);
      repo.failSave = true;
      await expectLater(n.assignFromBlock(doc(), 't1', assigneeId: 'u3', due: due, members: members), throwsA(isA<TaskException>()));
      expect(c.read(tasksProvider).value!.byId(a.id)!.assigneeId, 'u2');
    });
  });

  group('setAssignee', () {
    test('đổi và bỏ người nhận; người xem không đổi được; việc không tồn tại là lỗi', () async {
      final c = make(FakeTasksRepository());
      await c.read(tasksProvider.future);
      final n = c.read(tasksProvider.notifier);
      expect((await n.setAssignee('t2', 'u3', members: members)).assigneeId, 'u3');
      expect((await n.setAssignee('t2', '', members: members)).assigneeId, '');
      await expectLater(n.setAssignee('t2', 'ghost', members: members), throwsA(isA<TaskException>()));
      await expectLater(n.setAssignee('nope', 'u2', members: members), throwsA(isA<TaskException>()));
      final v = make(FakeTasksRepository(), role: WorkspaceRole.viewer);
      await v.read(tasksProvider.future);
      await expectLater(v.read(tasksProvider.notifier).setAssignee('t2', 'u2', members: members), throwsA(isA<TaskException>()));
    });
  });

  group('syncFromNote (kéo trạng thái từ ghi chú về việc)', () {
    test('khối được tích/đổi chữ trong ghi chú → việc theo; việc không thuộc ghi chú và việc mồ côi không đổi; trả số việc đã cập nhật', () async {
      final c = make(FakeTasksRepository(empty: true));
      await c.read(tasksProvider.future);
      final n = c.read(tasksProvider.notifier);
      final a = await n.assignFromBlock(doc(), 't1', due: due, members: members);
      final b = await n.assignFromBlock(doc(), 't2', due: due, members: members);
      final edited = doc(blocks: const [DocBlock(id: 't1', kind: DocBlockKind.task, text: 'Gửi báo giá!', done: true)]); // t2 đã bị xóa → mồ côi
      final changed = await n.syncFromNote(edited);
      expect(changed, 1);
      final data = c.read(tasksProvider).value!;
      expect((data.byId(a.id)!.done, data.byId(a.id)!.title), (true, 'Gửi báo giá!'));
      expect((data.byId(b.id)!.done, data.byId(b.id)!.title), (false, 'Chốt lịch'));
    });

    test('một việc lưu hỏng: các việc khác vẫn được cập nhật, rồi báo lỗi cho nơi gọi (Q312)', () async {
      final repo = _FailOne();
      final c = make(repo);
      await c.read(tasksProvider.future);
      final n = c.read(tasksProvider.notifier);
      final a = await n.assignFromBlock(doc(), 't1', due: due, members: members);
      final b = await n.assignFromBlock(doc(), 't2', due: due, members: members);
      repo.badId = a.id;
      final edited = doc(blocks: const [
        DocBlock(id: 't1', kind: DocBlockKind.task, text: 'Gửi báo giá', done: true),
        DocBlock(id: 't2', kind: DocBlockKind.task, text: 'Chốt lịch', done: true),
      ]);
      await expectLater(n.syncFromNote(edited), throwsA(isA<TaskException>()));
      final data = c.read(tasksProvider).value!;
      expect((data.byId(a.id)!.done, data.byId(b.id)!.done), (false, true));
    });

    test('không có gì đổi: không gọi repository (0)', () async {
      final repo = FakeTasksRepository(empty: true);
      final c = make(repo);
      await c.read(tasksProvider.future);
      final n = c.read(tasksProvider.notifier);
      await n.assignFromBlock(doc(), 't1', due: due, members: members);
      repo.failSave = true; // nếu bị gọi sẽ lỗi
      expect(await n.syncFromNote(doc()), 0);
    });

    test('người xem không kéo về được dù có việc gắn ghi chú đã đổi (repository không bị ghi)', () async {
      final repo = FakeTasksRepository(empty: true);
      final owner = make(repo);
      await owner.read(tasksProvider.future);
      final a = await owner.read(tasksProvider.notifier).assignFromBlock(doc(), 't1', due: due, members: members);
      final viewer = make(repo, role: WorkspaceRole.viewer);
      await viewer.read(tasksProvider.future);
      final edited = doc(blocks: const [DocBlock(id: 't1', kind: DocBlockKind.task, text: 'Gửi báo giá', done: true)]);
      expect(await viewer.read(tasksProvider.notifier).syncFromNote(edited), 0);
      final fresh = make(repo);
      expect((await fresh.read(tasksProvider.future)).byId(a.id)!.done, isFalse);
    });

    test('người xem không kéo về được (không ghi)', () async {
      final c = make(FakeTasksRepository(), role: WorkspaceRole.viewer);
      await c.read(tasksProvider.future);
      expect(await c.read(tasksProvider.notifier).syncFromNote(doc()), 0);
    });
  });
}
