import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/data/calendar/recurrence_edit.dart';
import 'package:best_note/data/fake/fake_calendar_repository.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/providers/calendar_providers.dart';
import 'package:best_note/data/repositories/calendar_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _Role extends CurrentRoleNotifier {
  _Role(this.r);
  final WorkspaceRole r;
  @override
  WorkspaceRole build() => r;
}

/// SCR-CAL-DELETE: hoàn tác xóa sự kiện lặp theo phạm vi (chỉ lần này / từ đây / tất cả).
void main() {
  final first = DateTime.utc(2026, 10, 26, 2);
  final second = DateTime.utc(2026, 11, 2, 2);
  CalendarEvent series() => CalendarEvent.timed(id: 'ser', title: 'Họp tuần', startUtc: first, endUtc: first.add(const Duration(hours: 1)), tz: 'Asia/Ho_Chi_Minh', rrule: 'FREQ=WEEKLY;COUNT=6');

  Future<(ProviderContainer, FakeCalendarRepository, CalendarEvent)> setup({WorkspaceRole role = WorkspaceRole.owner}) async {
    final repo = FakeCalendarRepository();
    final saved = await repo.createEvent(series());
    final c = ProviderContainer(overrides: [
      calendarRepositoryProvider.overrideWithValue(repo),
      clockProvider.overrideWithValue(() => DateTime(2026, 10, 26, 10)),
      currentRoleProvider.overrideWith(() => _Role(role)),
    ]);
    addTearDown(c.dispose);
    c.listen(calendarProvider, (_, _) {});
    await c.read(calendarProvider.future);
    return (c, repo, saved);
  }

  CalendarEvent? find(ProviderContainer c, String id) => c.read(calendarProvider).value!.eventById(id);

  for (final scope in EditScope.values) {
    test('hoàn tác xóa phạm vi ${scope.name}: chuỗi trở lại đúng như trước (luật lặp, ngoại lệ, số lần)', () async {
      final (c, _, s) = await setup();
      final n = c.read(calendarProvider.notifier);
      final before = find(c, 'ser')!;
      final change = await n.deleteScoped('ser', second, scope);
      await n.restoreScoped(before, change);
      final back = find(c, 'ser')!;
      expect(back.rrule, s.rrule);
      expect(back.exdates, isEmpty);
      expect(back.title, 'Họp tuần');
      final index = c.read(eventIndexProvider)!;
      expect(index.on(DateTime(2026, 11, 2)).map((e) => e.title), contains('Họp tuần'));
      expect(index.on(DateTime(2026, 11, 9)).map((e) => e.title), contains('Họp tuần'));
    });
  }

  test('hoàn tác xong vẫn sửa tiếp được (revision mới, không bị coi là xung đột với chính mình)', () async {
    final (c, _, _) = await setup();
    final n = c.read(calendarProvider.notifier);
    final before = find(c, 'ser')!;
    final change = await n.deleteScoped('ser', second, EditScope.thisOnly);
    await n.restoreScoped(before, change);
    final cur = find(c, 'ser')!;
    await n.edit(cur.copyWith(title: 'Đổi tên'));
    expect(find(c, 'ser')!.title, 'Đổi tên');
  });

  test('hoàn tác ghi vào repository (không chỉ danh sách trong bộ nhớ)', () async {
    final (c, repo, _) = await setup();
    final n = c.read(calendarProvider.notifier);
    final before = find(c, 'ser')!;
    final change = await n.deleteScoped('ser', second, EditScope.all);
    await n.restoreScoped(before, change);
    final stored = (await repo.load(DateTime(2026, 10, 26))).events.where((e) => e.id == 'ser');
    expect(stored, hasLength(1));
  });

  test('người xem không hoàn tác được', () async {
    final (c, _, _) = await setup(role: WorkspaceRole.viewer);
    final before = find(c, 'ser')!;
    await expectLater(c.read(calendarProvider.notifier).restoreScoped(before, const ScopedChange(upserts: [], deletes: [])), throwsA(isA<CalendarException>()));
  });
}
