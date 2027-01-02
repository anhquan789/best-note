import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/data/fake/fake_tasks_repository.dart';
import 'package:best_note/data/models/day_task.dart';
import 'package:best_note/data/providers/editor_providers.dart';
import 'package:best_note/data/providers/tasks_providers.dart';
import 'package:best_note/data/repositories/tasks_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../editor/editor_notifier_test.dart' show existing, open;

/// SCR-DAY-DONE: một việc, hai nơi — tick ở Lịch hoặc ở Ghi chú đều được, nơi kia cập nhật; có trạng thái đang lưu; lỗi thì hoàn tác.
Future<(ProviderContainer, FakeTasksRepository, EditorNotifier, TasksNotifier)> setup({WorkspaceRole role = WorkspaceRole.owner, bool failSave = false}) async {
  final repo = FakeTasksRepository(failSave: failSave);
  final (c, _, ed) = await open(existing, role: role, extra: [tasksRepositoryProvider.overrideWithValue(repo)]);
  c.listen(tasksProvider, (_, _) {});
  await c.read(tasksProvider.future);
  return (c, repo, ed, c.read(tasksProvider.notifier));
}

DayTask task(ProviderContainer c, String id) => c.read(tasksProvider).requireValue.tasks.firstWhere((t) => t.id == id);

void main() {
  group('trạng thái đang lưu', () {
    test('trong lúc lưu: có mã việc trong taskSavingProvider; lưu xong thì hết', () async {
      final (c, _, _, n) = await setup();
      expect(c.read(taskSavingProvider), isEmpty);
      final f = n.toggleDone('t2');
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(c.read(taskSavingProvider), {'t2'});
      expect(task(c, 't2').done, isTrue, reason: 'cập nhật lạc quan ngay');
      await f;
      expect(c.read(taskSavingProvider), isEmpty);
      expect(task(c, 't2').done, isTrue);
    });

    test('lỗi lưu: hoàn tác về trạng thái cũ, báo lỗi, hết trạng thái đang lưu', () async {
      final (c, _, _, n) = await setup(failSave: true);
      await expectLater(n.toggleDone('t2'), throwsA(isA<TaskException>()));
      expect(task(c, 't2').done, isFalse, reason: 'đã hoàn tác');
      expect(c.read(taskSavingProvider), isEmpty);
    });

    test('hai việc lưu cùng lúc: theo dõi riêng từng việc', () async {
      final (c, _, _, n) = await setup();
      final a = n.toggleDone('t2'), b = n.toggleDone('t4');
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(c.read(taskSavingProvider), {'t2', 't4'});
      await Future.wait([a, b]);
      expect(c.read(taskSavingProvider), isEmpty);
    });

    test('chỉ xem/bình luận: không tick được, không vào trạng thái đang lưu', () async {
      for (final r in [WorkspaceRole.viewer, WorkspaceRole.commenter]) {
        final (c, _, _, n) = await setup(role: r);
        await expectLater(n.toggleDone('t2'), throwsA(isA<TaskException>()), reason: '$r');
        expect(c.read(taskSavingProvider), isEmpty);
        expect(task(c, 't2').done, isFalse);
      }
    });

    test('người chỉnh sửa tick được kể cả khi không phải người được giao', () async {
      final (c, _, _, n) = await setup(role: WorkspaceRole.editor);
      await n.toggleDone('t2');
      expect(task(c, 't2').done, isTrue);
    });
  });

  group('hai chiều giữa Lịch và Ghi chú (một nguồn dữ liệu)', () {
    Future<DayTask> link(ProviderContainer c, TasksNotifier n) {
      final doc = c.read(editorProvider(existing)).requireValue.doc;
      return n.assignFromBlock(doc, 'b', due: DateTime(2026, 12, 7), members: const {'u1'});
    }

    test('tick việc ở LỊCH → khối việc trong ghi chú cũng xong', () async {
      final (c, _, ed, n) = await setup();
      final t = await link(c, n);
      await n.toggleDone(t.id);
      ed.applyLinkedTasks(c.read(tasksProvider).requireValue.tasks);
      expect(c.read(editorProvider(existing)).requireValue.doc.blocks.firstWhere((b) => b.id == 'b').done, isTrue);
    });

    test('tick ở GHI CHÚ → việc đến hạn trên Lịch cũng xong', () async {
      final (c, _, ed, n) = await setup();
      final t = await link(c, n);
      ed.toggleDone('b');
      await n.syncFromNote(c.read(editorProvider(existing)).requireValue.doc);
      expect(task(c, t.id).done, isTrue);
    });

    test('bỏ tick ở cả hai chiều; đã khớp thì không đổi (không dội lại)', () async {
      final (c, _, ed, n) = await setup();
      final t = await link(c, n);
      ed.toggleDone('b');
      await n.syncFromNote(c.read(editorProvider(existing)).requireValue.doc);
      ed.toggleDone('b');
      await n.syncFromNote(c.read(editorProvider(existing)).requireValue.doc);
      expect(task(c, t.id).done, isFalse);
      expect(ed.applyLinkedTasks(c.read(tasksProvider).requireValue.tasks), 0, reason: 'đã khớp nên không đổi');
    });
  });
}
