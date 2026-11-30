import 'dart:async';

import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/data/fake/fake_tasks_repository.dart';
import 'package:best_note/data/models/day_task.dart';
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

ProviderContainer make(FakeTasksRepository repo, {WorkspaceRole role = WorkspaceRole.owner}) {
  final c = ProviderContainer(overrides: [
    tasksRepositoryProvider.overrideWithValue(repo),
    clockProvider.overrideWithValue(() => DateTime(2026, 10, 26, 10)),
    currentRoleProvider.overrideWith(() => _Role(role)),
  ]);
  addTearDown(c.dispose);
  c.listen(tasksProvider, (_, _) {});
  return c;
}

final due = DateTime(2026, 10, 26);
const vn = 'Asia/Ho_Chi_Minh';

void main() {
  test('tải dữ liệu mẫu quanh hôm nay: 5 việc, có việc quá hạn và việc có giờ', () async {
    final c = make(FakeTasksRepository());
    final list = (await c.read(tasksProvider.future)).tasks;
    expect(list, hasLength(5));
    expect(list.where((t) => t.dayIn(vn).isBefore(due) && !t.done), hasLength(1));
    expect(list.where((t) => t.hasTime), hasLength(1));
  });

  test('tạo việc: hiện ngay với id UUID máy khách, giữ id sau khi lưu, tên được cắt khoảng trắng', () async {
    final c = make(FakeTasksRepository());
    await c.read(tasksProvider.future);
    final f = c.read(tasksProvider.notifier).create('  Gửi hợp đồng  ', due);
    final during = c.read(tasksProvider).value!.tasks;
    expect(during.last.title, 'Gửi hợp đồng');
    expect(during.last.id, matches(RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$')));
    final saved = await f;
    expect(saved.id, during.last.id);
    expect(saved.revision, 1);
    expect(c.read(tasksProvider).value!.tasks.where((t) => t.id == saved.id), hasLength(1));
  });

  test('tạo lặp cùng id sau lỗi mạng không tạo trùng', () async {
    final repo = FakeTasksRepository(failSave: true);
    final c = make(repo);
    await c.read(tasksProvider.future);
    const id = '11111111-1111-4111-8111-111111111111';
    await expectLater(c.read(tasksProvider.notifier).create('Việc', due, id: id), throwsA(isA<TaskException>()));
    expect(c.read(tasksProvider).value!.tasks.any((t) => t.id == id), isFalse, reason: 'đã hoàn lại');
    repo.failSave = false;
    await c.read(tasksProvider.notifier).create('Việc', due, id: id);
    await c.read(tasksProvider.notifier).create('Việc (sửa)', due, id: id);
    expect(c.read(tasksProvider).value!.tasks.where((t) => t.id == id), hasLength(1));
    expect((await make(repo).read(tasksProvider.future)).tasks.where((t) => t.id == id), hasLength(1));
  });

  test('kiểm tên: rỗng, khoảng trắng, quá dài (đếm theo ký tự kể cả emoji)', () async {
    final c = make(FakeTasksRepository());
    await c.read(tasksProvider.future);
    for (final bad in ['', '   ', 'a' * (maxTaskTitle + 1), '😀' * (maxTaskTitle + 1)]) {
      await expectLater(c.read(tasksProvider.notifier).create(bad, due), throwsA(isA<TaskException>()), reason: bad.length.toString());
    }
    await c.read(tasksProvider.notifier).create('😀' * maxTaskTitle, due);
  });

  test('quyền: người xem và người bình luận không tạo hay đổi được', () async {
    for (final role in [WorkspaceRole.viewer, WorkspaceRole.commenter]) {
      final c = make(FakeTasksRepository(), role: role);
      await c.read(tasksProvider.future);
      await expectLater(c.read(tasksProvider.notifier).create('X', due), throwsA(isA<TaskException>()), reason: '$role');
      await expectLater(c.read(tasksProvider.notifier).toggleDone('t2'), throwsA(isA<TaskException>()), reason: '$role');
      await expectLater(c.read(tasksProvider.notifier).setTime('t2', 600), throwsA(isA<TaskException>()), reason: '$role');
      expect(c.read(tasksProvider).value!.tasks.firstWhere((t) => t.id == 't2').done, isFalse);
    }
  });

  test('đánh dấu xong: đổi ngay, lưu, revision tăng, đảo lại được', () async {
    final repo = FakeTasksRepository();
    final c = make(repo);
    await c.read(tasksProvider.future);
    final n = c.read(tasksProvider.notifier);
    final f = n.toggleDone('t2');
    expect(c.read(tasksProvider).value!.tasks.firstWhere((t) => t.id == 't2').done, isTrue, reason: 'lạc quan');
    final saved = await f;
    expect(saved.revision, 2);
    final back = await n.toggleDone('t2');
    expect(back.done, isFalse);
    expect(back.revision, 3);
    expect((await make(repo).read(tasksProvider.future)).tasks.firstWhere((t) => t.id == 't2').done, isFalse);
  });

  test('đặt giờ và bỏ giờ', () async {
    final c = make(FakeTasksRepository());
    await c.read(tasksProvider.future);
    final n = c.read(tasksProvider.notifier);
    expect((await n.setTime('t2', 9 * 60 + 30)).minutesIn(vn), 570);
    expect(c.read(tasksProvider).value!.tasks.firstWhere((t) => t.id == 't2').minutesIn(vn), 570);
    expect((await n.setTime('t2', null)).minutesIn(vn), isNull);
    expect(c.read(tasksProvider).value!.tasks.firstWhere((t) => t.id == 't2').minutesIn(vn), isNull);
  });

  test('đổi lỗi repository: hoàn lại bản cũ; không tìm thấy việc thì từ chối', () async {
    final repo = FakeTasksRepository();
    final c = make(repo);
    await c.read(tasksProvider.future);
    repo.failSave = true;
    await expectLater(c.read(tasksProvider.notifier).toggleDone('t2'), throwsA(isA<TaskException>()));
    expect(c.read(tasksProvider).value!.tasks.firstWhere((t) => t.id == 't2').done, isFalse);
    await expectLater(c.read(tasksProvider.notifier).toggleDone('khong-co'), throwsA(isA<TaskException>()));
  });

  test('xung đột: người khác đã đổi trước thì ném conflict, danh sách quay về bản mới, máy chủ không bị ghi đè', () async {
    final repo = FakeTasksRepository();
    final c = make(repo);
    await c.read(tasksProvider.future);
    repo.simulateRemoteToggle('t2'); // máy chủ: xong (revision 2)
    Object? err;
    try {
      await c.read(tasksProvider.notifier).toggleDone('t2'); // người dùng thấy "chưa xong" rồi bấm xong
    } catch (e) {
      err = e;
    }
    expect(err, isA<TaskException>().having((e) => e.isConflict, 'isConflict', isTrue));
    final shown = c.read(tasksProvider).value!.tasks.firstWhere((t) => t.id == 't2');
    expect(shown.done, isTrue);
    expect(shown.revision, 2);
    expect((await make(repo).read(tasksProvider.future)).tasks.firstWhere((t) => t.id == 't2').revision, 2);
  });

  test('hoàn lại khi lỗi KHÔNG ghi đè thay đổi mới hơn lên cùng việc', () async {
    final repo = _Gated();
    final c = make(repo);
    await c.read(tasksProvider.future);
    final n = c.read(tasksProvider.notifier);
    final first = n.setTime('t2', 9 * 60); // chờ rồi lỗi
    await Future<void>.delayed(Duration.zero);
    final second = await n.setTime('t2', 15 * 60); // thành công trong lúc lần 1 còn chờ
    expect(second.minutesIn(vn), 900);
    repo.releaseFirst();
    await expectLater(first, throwsA(isA<TaskException>()));
    expect(c.read(tasksProvider).value!.tasks.firstWhere((t) => t.id == 't2').minutesIn(vn), 900, reason: 'không bị hoàn lại về bản gốc');
  });

  test('tạo việc chỉ có ngày: ngày thuần UTC, không phụ thuộc múi giờ máy; tạo việc có giờ: UTC + múi giờ người đặt', () async {
    final c = make(FakeTasksRepository());
    await c.read(tasksProvider.future);
    final n = c.read(tasksProvider.notifier);
    final d = await n.create('Chỉ ngày', DateTime(2026, 10, 28));
    expect(d.hasTime, isFalse);
    expect(d.dueDate, DateTime.utc(2026, 10, 28));
    final t = await n.create('Có giờ', DateTime(2026, 10, 28), timeMinutes: 15 * 60);
    expect(t.hasTime, isTrue);
    expect(t.dueUtc, DateTime.utc(2026, 10, 28, 8));
    expect(t.tz, vn);
    expect(t.minutesIn('Asia/Tokyo'), 17 * 60);
  });

  test('đặt giờ rồi bỏ giờ qua notifier giữ đúng ngày theo lịch của người xem', () async {
    final c = make(FakeTasksRepository());
    await c.read(tasksProvider.future);
    final n = c.read(tasksProvider.notifier);
    final a = await n.setTime('t2', 23 * 60);
    expect(a.dayIn(vn), DateTime(2026, 10, 26));
    expect(a.dayIn('Asia/Tokyo'), DateTime(2026, 10, 27), reason: '23:00 Việt Nam là 01:00 hôm sau ở Nhật');
    final b = await n.setTime('t2', null);
    expect(b.dayIn(vn), DateTime(2026, 10, 26));
    expect(b.dayIn('Asia/Tokyo'), DateTime(2026, 10, 26), reason: 'bỏ giờ thì thành ngày thuần');
  });
}

/// updateEvent đầu tiên chờ rồi báo lỗi khi được thả; các lần sau chạy bình thường.
class _Gated extends FakeTasksRepository {
  final _gate = Completer<void>();
  bool _first = true;

  void releaseFirst() => _gate.complete();

  @override
  Future<DayTask> update(DayTask task) async {
    if (_first) {
      _first = false;
      await _gate.future;
      throw const TaskException('Không lưu được việc. Kiểm tra mạng rồi thử lại.');
    }
    return super.update(task);
  }
}
