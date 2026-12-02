import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/data/models/day_task.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/sync/payloads.dart';
import 'package:best_note/data/tasks/note_tasks.dart';
import 'package:flutter_test/flutter_test.dart';

NoteDocument doc({List<DocBlock>? blocks}) => NoteDocument(id: 'n1', title: 'Họp', blocks: blocks ?? const [
      DocBlock(id: 'h', kind: DocBlockKind.heading, text: 'Việc cần làm'),
      DocBlock(id: 't1', kind: DocBlockKind.task, text: '  Gửi báo giá  '),
      DocBlock(id: 't2', kind: DocBlockKind.task, text: 'Chốt lịch', done: true),
      DocBlock(id: 'e', kind: DocBlockKind.task, text: '   '),
      DocBlock(id: 'p', kind: DocBlockKind.paragraph, text: 'Ghi chú'),
    ]);

const members = {'u1', 'u2', 'u3'};

void main() {
  group('mô hình DayTask', () {
    test('mặc định không người nhận, không liên kết ghi chú; hai dạng đều mang các trường', () {
      final a = DayTask.dated(id: 'a', title: 'x', dueDate: DateTime.utc(2026, 11, 20));
      expect((a.assigneeId, a.noteId, a.blockId), ('', '', ''));
      final b = DayTask.dated(id: 'b', title: 'x', dueDate: DateTime.utc(2026, 11, 20), assigneeId: 'u2', noteId: 'n1', blockId: 't1');
      expect((b.assigneeId, b.noteId, b.blockId), ('u2', 'n1', 't1'));
      final c = DayTask.timed(id: 'c', title: 'x', dueUtc: DateTime.utc(2026, 11, 20, 8), tz: 'Asia/Ho_Chi_Minh', assigneeId: 'u3', noteId: 'n1', blockId: 't2');
      expect((c.assigneeId, c.noteId, c.blockId), ('u3', 'n1', 't2'));
    });
    test('copyWith / withTime / withoutTime giữ và đổi người nhận và liên kết', () {
      final t = DayTask.dated(id: 'a', title: 'x', dueDate: DateTime.utc(2026, 11, 20), assigneeId: 'u2', noteId: 'n1', blockId: 't1');
      expect(t.copyWith(title: 'y').assigneeId, 'u2');
      expect(t.copyWith(assigneeId: 'u3').assigneeId, 'u3');
      expect(t.copyWith(assigneeId: '').assigneeId, '');
      expect(t.withTime(540, 'Asia/Ho_Chi_Minh').assigneeId, 'u2');
      expect(t.withTime(540, 'Asia/Ho_Chi_Minh').blockId, 't1');
      expect(t.withTime(540, 'Asia/Ho_Chi_Minh').withoutTime('Asia/Ho_Chi_Minh').noteId, 'n1');
    });
    test('payload đồng bộ có người nhận và liên kết', () {
      final p = taskPayload(DayTask.dated(id: 'a', title: 'x', dueDate: DateTime.utc(2026, 11, 20), assigneeId: 'u2', noteId: 'n1', blockId: 't1'));
      expect(p['assigneeId'], 'u2');
      expect(p['noteId'], 'n1');
      expect(p['blockId'], 't1');
    });
  });

  group('quyền giao việc', () {
    test('chủ sở hữu, quản trị viên, người chỉnh sửa giao được; người bình luận và người xem thì không', () {
      expect([for (final r in WorkspaceRole.values) canAssignTasks(r)], [true, true, true, false, false]);
    });
  });

  group('taskFromBlock', () {
    test('lấy tiêu đề (đã cắt), trạng thái xong, liên kết ghi chú/khối, người nhận và hạn chỉ-có-ngày', () {
      final t = taskFromBlock(doc(), 't1', id: 'k1', assigneeId: 'u2', members: members, dueDate: DateTime(2026, 11, 20));
      expect((t.id, t.title, t.done), ('k1', 'Gửi báo giá', false));
      expect((t.noteId, t.blockId, t.assigneeId), ('n1', 't1', 'u2'));
      expect(t.hasTime, isFalse);
      expect(t.dueDate, DateTime.utc(2026, 11, 20));
    });
    test('khối đã tích xong thì việc xong; hạn có giờ lưu UTC kèm múi giờ', () {
      final t = taskFromBlock(doc(), 't2', id: 'k2', members: members, dueUtc: DateTime.utc(2026, 11, 20, 8), tz: 'Asia/Ho_Chi_Minh');
      expect(t.done, isTrue);
      expect((t.hasTime, t.tz, t.dueUtc), (true, 'Asia/Ho_Chi_Minh', DateTime.utc(2026, 11, 20, 8)));
      expect(t.assigneeId, '');
    });
    test('lỗi: khối không có, không phải việc, chữ trống; người nhận không phải thành viên; thiếu hạn; hạn có giờ thiếu múi giờ', () {
      void bad(Object? Function() f, String reason) => expect(f, throwsA(isA<NoteTaskException>()), reason: reason);
      bad(() => taskFromBlock(doc(), 'zzz', id: 'k', members: members, dueDate: DateTime(2026, 11, 20)), 'không có khối');
      bad(() => taskFromBlock(doc(), 'p', id: 'k', members: members, dueDate: DateTime(2026, 11, 20)), 'đoạn văn');
      bad(() => taskFromBlock(doc(), 'h', id: 'k', members: members, dueDate: DateTime(2026, 11, 20)), 'tiêu đề');
      bad(() => taskFromBlock(doc(), 'e', id: 'k', members: members, dueDate: DateTime(2026, 11, 20)), 'chữ trống');
      bad(() => taskFromBlock(doc(), 't1', id: 'k', assigneeId: 'ghost', members: members, dueDate: DateTime(2026, 11, 20)), 'người nhận lạ');
      bad(() => taskFromBlock(doc(), 't1', id: 'k', members: members), 'thiếu hạn');
      bad(() => taskFromBlock(doc(), 't1', id: 'k', members: members, dueUtc: DateTime.utc(2026, 11, 20, 8)), 'thiếu múi giờ');
    });
  });

  group('đồng bộ hai chiều giữa việc và khối trong ghi chú', () {
    final task = DayTask.dated(id: 'k1', title: 'Gửi báo giá', dueDate: DateTime.utc(2026, 11, 20), noteId: 'n1', blockId: 't1');

    test('đánh dấu xong ở lịch → khối trong ghi chú xong; đổi tên theo; các khối khác không đổi', () {
      final out = applyTaskToDocument(doc(), task.copyWith(done: true, title: 'Gửi báo giá v2'));
      final b = out.blocks.firstWhere((x) => x.id == 't1');
      expect((b.done, b.text), (true, 'Gửi báo giá v2'));
      expect(out.blocks.firstWhere((x) => x.id == 't2').done, isTrue);
      expect(out.blocks.length, doc().blocks.length);
    });
    test('việc không thuộc ghi chú này, hoặc khối đã bị xóa: ghi chú giữ nguyên', () {
      final original = doc();
      expect(identical(applyTaskToDocument(original, task.copyWith(noteId: 'n2')), original), isTrue);
      expect(identical(applyTaskToDocument(original, task.copyWith(blockId: 'zzz')), original), isTrue);
      expect(identical(applyTaskToDocument(original, task.copyWith(blockId: '')), original), isTrue);
    });
    test('khối được tích/đổi chữ trong ghi chú → việc theo; khối bị xóa hoặc đổi thành đoạn văn → việc mồ côi (giữ nguyên nội dung)', () {
      final ticked = doc(blocks: [const DocBlock(id: 't1', kind: DocBlockKind.task, text: 'Gửi báo giá!', done: true)]);
      final s = syncTaskFromDocument(task, ticked);
      expect(s.orphaned, isFalse);
      expect((s.task.done, s.task.title), (true, 'Gửi báo giá!'));
      final removed = syncTaskFromDocument(task, doc(blocks: const []));
      expect(removed.orphaned, isTrue);
      expect((removed.task.title, removed.task.done), ('Gửi báo giá', false));
      final asPara = syncTaskFromDocument(task, doc(blocks: const [DocBlock(id: 't1', kind: DocBlockKind.paragraph, text: 'x')]));
      expect(asPara.orphaned, isTrue);
    });
    test('khối không đổi gì so với việc: trả đúng đối tượng việc cũ (không tạo bản sao, tránh ghi thừa)', () {
      final same = doc(blocks: [const DocBlock(id: 't1', kind: DocBlockKind.task, text: ' Gửi báo giá ')]);
      final s = syncTaskFromDocument(task, same);
      expect(s.orphaned, isFalse);
      expect(identical(s.task, task), isTrue);
    });
    test('chữ trong khối bị xóa sạch: việc giữ tiêu đề cũ (không thành tiêu đề rỗng) nhưng vẫn theo trạng thái xong', () {
      final cleared = doc(blocks: [const DocBlock(id: 't1', kind: DocBlockKind.task, text: '   ', done: true)]);
      final s = syncTaskFromDocument(task, cleared);
      expect(s.orphaned, isFalse);
      expect(s.task.title, 'Gửi báo giá');
      expect(s.task.done, isTrue);
    });
    test('việc không gắn ghi chú thì không bao giờ mồ côi và không đổi', () {
      final free = DayTask.dated(id: 'f', title: 'Tự do', dueDate: DateTime.utc(2026, 11, 20));
      final s = syncTaskFromDocument(free, doc());
      expect(s.orphaned, isFalse);
      expect(identical(s.task, free), isTrue);
    });
  });

  group('lọc việc', () {
    final a = DayTask.dated(id: 'a', title: 'a', dueDate: DateTime.utc(2026, 11, 20), assigneeId: 'u2', noteId: 'n1');
    final b = DayTask.dated(id: 'b', title: 'b', dueDate: DateTime.utc(2026, 11, 20), assigneeId: 'u3', noteId: 'n1');
    final c = DayTask.dated(id: 'c', title: 'c', dueDate: DateTime.utc(2026, 11, 20), noteId: 'n2');
    test('việc của một người; việc của một ghi chú; id rỗng không khớp việc chưa giao', () {
      expect(tasksAssignedTo([a, b, c], 'u2').map((t) => t.id), ['a']);
      expect(tasksAssignedTo([a, b, c], '').map((t) => t.id), isEmpty);
      expect(tasksOfNote([a, b, c], 'n1').map((t) => t.id), ['a', 'b']);
      expect(tasksOfNote([a, b, c], '').map((t) => t.id), isEmpty);
    });
  });
}
