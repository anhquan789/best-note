import 'package:best_note/data/models/day_task.dart';
import 'package:best_note/data/repositories/tasks_repository.dart';
import 'package:flutter_test/flutter_test.dart';

final _today = DateTime(2026, 11, 20);
final _from = DateTime(2026, 11, 1);
final _to = DateTime(2026, 11, 30);

Future<List<DayTask>> _load(TasksRepository r) async => (await r.load(today: _today, from: _from, to: _to)).tasks;

DayTask _dated(String id, {String title = 'Việc', int day = 20, int revision = 0}) => DayTask.dated(id: id, title: title, dueDate: DateTime.utc(2026, 11, day), revision: revision);

/// Hợp đồng chung của TasksRepository. [factory] trả về repository RỖNG, mới tinh cho mỗi test.
void tasksContract(String label, TasksRepository Function() factory) {
  group('TasksRepository hợp đồng ($label)', () {
    late TasksRepository repo;
    setUp(() => repo = factory());

    test('ban đầu rỗng', () async {
      expect(await _load(repo), isEmpty);
    });

    test('tạo: revision tăng so với đầu vào và việc xuất hiện khi load', () async {
      final saved = await repo.create(_dated('a'));
      expect(saved.revision, greaterThan(0));
      final items = await _load(repo);
      expect(items.single.id, 'a');
      expect(items.single.title, 'Việc');
      expect(items.single.hasTime, isFalse);
    });

    test('tạo cùng id hai lần (gửi lại) không tạo trùng, không ghi đè và trả về đúng bản đang lưu', () async {
      final first = await repo.create(_dated('a', title: 'Cũ'));
      final second = await repo.create(_dated('a', title: 'Mới'));
      final items = await _load(repo);
      expect(items, hasLength(1));
      expect(items.single.title, 'Cũ');
      expect(second.title, 'Cũ');
      expect(second.revision, first.revision);
    });

    test('gửi lại create sau khi đã sửa lên revision 2: vẫn là bản revision 2, không mất thay đổi', () async {
      final a = _dated('a', title: 'Gốc');
      final v1 = await repo.create(a);
      final v2 = await repo.update(v1.copyWith(title: 'Đã sửa', done: true));
      expect(v2.revision, v1.revision + 1);
      final replay = await repo.create(a); // hàng đợi phát lại lệnh tạo ban đầu
      expect(replay.title, 'Đã sửa');
      expect(replay.done, isTrue);
      expect(replay.revision, v2.revision);
      final stored = (await _load(repo)).single;
      expect(stored.title, 'Đã sửa');
      expect(stored.done, isTrue);
      expect(stored.revision, v2.revision);
      // và việc sửa tiếp theo với revision 2 vẫn thành công (không bị đẩy lên revision cao hơn bởi lần phát lại)
      final v3 = await repo.update(stored.copyWith(title: 'Lần 3'));
      expect(v3.revision, v2.revision + 1);
    });

    test('việc có giờ giữ nguyên thời điểm UTC và múi giờ', () async {
      final due = DateTime.utc(2026, 11, 20, 9, 30);
      await repo.create(DayTask.timed(id: 't', title: 'Họp', dueUtc: due, tz: 'Asia/Tokyo'));
      final t = (await _load(repo)).single;
      expect(t.hasTime, isTrue);
      expect(t.dueUtc, due);
      expect(t.tz, 'Asia/Tokyo');
    });

    test('sửa với revision hiện tại thành công, lưu trường mới và revision tăng đơn điệu', () async {
      var cur = await repo.create(_dated('a'));
      final revs = <int>[cur.revision];
      for (var i = 0; i < 3; i++) {
        cur = await repo.update(cur.copyWith(done: i.isEven, title: 'Lần $i'));
        revs.add(cur.revision);
      }
      expect([for (var i = 1; i < revs.length; i++) revs[i] > revs[i - 1]], everyElement(isTrue));
      final t = (await _load(repo)).single;
      expect(t.title, 'Lần 2');
      expect(t.done, isTrue);
      expect(t.revision, cur.revision);
    });

    test('sửa với revision cũ ném xung đột kèm bản mới nhất và không ghi đè', () async {
      final v1 = await repo.create(_dated('a', title: 'V1'));
      final v2 = await repo.update(v1.copyWith(title: 'V2'));
      try {
        await repo.update(v1.copyWith(title: 'Ghi đè'));
        fail('phải ném TaskException.conflict');
      } on TaskException catch (e) {
        expect(e.isConflict, isTrue);
        expect(e.remote!.title, 'V2');
        expect(e.remote!.revision, v2.revision);
      }
      expect((await _load(repo)).single.title, 'V2');
    });

    test('sửa việc không tồn tại ném lỗi thường (không phải xung đột)', () async {
      try {
        await repo.update(_dated('khong-co', revision: 1));
        fail('phải ném TaskException');
      } on TaskException catch (e) {
        expect(e.isConflict, isFalse);
      }
    });

    test('chuyển từ chỉ-có-ngày sang có giờ rồi lưu', () async {
      final v1 = await repo.create(_dated('a'));
      await repo.update(v1.withTime(14 * 60, 'Asia/Ho_Chi_Minh'));
      final t = (await _load(repo)).single;
      expect(t.hasTime, isTrue);
      expect(t.tz, 'Asia/Ho_Chi_Minh');
    });

    test('load chỉ trả việc trong khoảng ngày đã yêu cầu', () async {
      await repo.create(_dated('trong', day: 15));
      await repo.create(DayTask.dated(id: 'truoc', title: 'x', dueDate: DateTime.utc(2026, 9, 1)));
      await repo.create(DayTask.dated(id: 'sau', title: 'x', dueDate: DateTime.utc(2027, 3, 1)));
      expect([for (final t in await _load(repo)) t.id], ['trong']);
    });

    group('người nhận và liên kết ghi chú', () {
      DayTask linked(String id, {String assignee = 'u2', String note = 'n1', String block = 't1'}) => DayTask.dated(id: id, title: 'Việc', dueDate: DateTime.utc(2026, 11, 20), assigneeId: assignee, noteId: note, blockId: block);

      test('tạo rồi tải: giữ người nhận, ghi chú và khối (dạng chỉ-có-ngày và có giờ)', () async {
        await repo.create(linked('a'));
        await repo.create(DayTask.timed(id: 'b', title: 'Có giờ', dueUtc: DateTime.utc(2026, 11, 20, 8), tz: 'Asia/Ho_Chi_Minh', assigneeId: 'u3', noteId: 'n2', blockId: 't9'));
        final all = {for (final t in await _load(repo)) t.id: t};
        expect((all['a']!.assigneeId, all['a']!.noteId, all['a']!.blockId), ('u2', 'n1', 't1'));
        expect((all['b']!.assigneeId, all['b']!.noteId, all['b']!.blockId), ('u3', 'n2', 't9'));
      });
      test('đổi và bỏ người nhận khi sửa', () async {
        final v1 = await repo.create(linked('a'));
        final v2 = await repo.update(v1.copyWith(assigneeId: 'u3'));
        expect(v2.assigneeId, 'u3');
        await repo.update(v2.copyWith(assigneeId: ''));
        final t = (await _load(repo)).single;
        expect(t.assigneeId, '');
        expect((t.noteId, t.blockId), ('n1', 't1'));
      });
      test('tạo lại cùng id không ghi đè người nhận đã lưu', () async {
        await repo.create(linked('a'));
        await repo.create(linked('a', assignee: 'u9', note: 'nX', block: 'tX'));
        final t = (await _load(repo)).single;
        expect((t.assigneeId, t.noteId, t.blockId), ('u2', 'n1', 't1'));
      });
      test('đổi giờ/bỏ giờ (đổi dạng) giữ nguyên người nhận và liên kết', () async {
        final v1 = await repo.create(linked('a'));
        final v2 = await repo.update(v1.withTime(540, 'Asia/Ho_Chi_Minh'));
        expect((v2.assigneeId, v2.noteId, v2.blockId), ('u2', 'n1', 't1'));
        await repo.update(v2.withoutTime('Asia/Ho_Chi_Minh'));
        final t = (await _load(repo)).single;
        expect((t.assigneeId, t.noteId, t.blockId), ('u2', 'n1', 't1'));
      });
    });
  });
}
