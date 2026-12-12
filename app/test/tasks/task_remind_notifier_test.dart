import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/data/fake/fake_tasks_repository.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/providers/tasks_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _Role extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

const members = {'u1'};
final due = DateTime(2026, 10, 28);
const doc = NoteDocument(id: 'n1', title: 'Họp', blocks: [DocBlock(id: 't1', kind: DocBlockKind.task, text: 'Gửi báo giá')]);

ProviderContainer make() {
  var n = 0;
  final c = ProviderContainer(overrides: [
    tasksRepositoryProvider.overrideWithValue(FakeTasksRepository(empty: true)),
    clockProvider.overrideWithValue(() => DateTime(2026, 10, 26, 10)),
    currentRoleProvider.overrideWith(_Role.new),
    taskIdProvider.overrideWithValue(() => 'k${n++}'),
  ]);
  addTearDown(c.dispose);
  c.listen(tasksProvider, (_, _) {});
  return c;
}

/// Đặt mức nhắc cho việc có hạn trong checklist (SCR-NOTE-CHECKDUE).
void main() {
  test('giao việc kèm mức nhắc: lưu mức hợp lệ (0/15/60)', () async {
    final c = make();
    await c.read(tasksProvider.future);
    for (final m in [0, 15, 60]) {
      final t = await c.read(tasksProvider.notifier).assignFromBlock(doc, 't1', due: due, timeMinutes: 9 * 60, members: members, remindMinutes: m, setRemind: true);
      expect(t.remindMinutes, m);
    }
  });

  test('mức nhắc lạ bị bỏ (không nhắc)', () async {
    final c = make();
    await c.read(tasksProvider.future);
    final t = await c.read(tasksProvider.notifier).assignFromBlock(doc, 't1', due: due, members: members, remindMinutes: 7, setRemind: true);
    expect(t.remindMinutes, isNull);
  });

  test('giao lại không nói gì về nhắc thì giữ mức nhắc cũ; setRemind với null thì bỏ nhắc', () async {
    final c = make();
    await c.read(tasksProvider.future);
    final n = c.read(tasksProvider.notifier);
    final a = await n.assignFromBlock(doc, 't1', due: due, timeMinutes: 9 * 60, members: members, remindMinutes: 15, setRemind: true);
    final b = await n.assignFromBlock(doc, 't1', due: DateTime(2026, 10, 30), members: members);
    expect((b.id, b.remindMinutes), (a.id, 15));
    final c2 = await n.assignFromBlock(doc, 't1', due: DateTime(2026, 10, 30), members: members, setRemind: true);
    expect(c2.remindMinutes, isNull);
  });

  test('đổi giờ hoặc ngày hạn vẫn giữ mức nhắc', () async {
    final c = make();
    await c.read(tasksProvider.future);
    final n = c.read(tasksProvider.notifier);
    final a = await n.assignFromBlock(doc, 't1', due: due, timeMinutes: 9 * 60, members: members, remindMinutes: 60, setRemind: true);
    final b = await n.assignFromBlock(doc, 't1', due: due, timeMinutes: 14 * 60, members: members);
    expect((b.id, b.hasTime, b.remindMinutes), (a.id, true, 60));
  });
}
