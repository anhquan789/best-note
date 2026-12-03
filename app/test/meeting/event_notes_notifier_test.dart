import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/data/fake/fake_event_notes_repository.dart';
import 'package:best_note/data/meeting/meeting_notes.dart';
import 'package:best_note/data/providers/event_notes_providers.dart';
import 'package:best_note/data/repositories/calendar_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _Role extends CurrentRoleNotifier {
  _Role(this.r);
  final WorkspaceRole r;
  @override
  WorkspaceRole build() => r;
}

class _Repo extends FakeEventNotesRepository {
  bool fail = false;
  @override
  Future<void> link(EventNoteLink link) async {
    if (fail) throw StateError('mất mạng');
    return super.link(link);
  }

  @override
  Future<void> unlinkEvent(String eventId) async {
    if (fail) throw StateError('mất mạng');
    return super.unlinkEvent(eventId);
  }

  @override
  Future<void> unlinkNote(String noteId) async {
    if (fail) throw StateError('mất mạng');
    return super.unlinkNote(noteId);
  }
}

final o1 = DateTime.utc(2026, 11, 2, 2);
final o2 = DateTime.utc(2026, 11, 9, 2);
EventNoteLink l(String e, String n, [DateTime? o]) => EventNoteLink(eventId: e, occurrenceStartUtc: o, noteId: n);
String show(List<EventNoteLink> x) => [for (final k in x) '${k.eventId}|${k.occurrenceStartUtc?.toUtc().toIso8601String() ?? 's'}|${k.noteId}'].join(' ; ');

Future<(ProviderContainer, _Repo)> make({WorkspaceRole role = WorkspaceRole.owner, List<EventNoteLink> seed = const []}) async {
  final repo = _Repo();
  for (final s in seed) {
    await repo.link(s);
  }
  final c = ProviderContainer(overrides: [eventNotesRepositoryProvider.overrideWithValue(repo), currentRoleProvider.overrideWith(() => _Role(role))]);
  addTearDown(c.dispose);
  c.listen(eventNotesProvider, (_, _) {});
  await c.read(eventNotesProvider.future);
  return (c, repo);
}

List<EventNoteLink> state(ProviderContainer c) => c.read(eventNotesProvider).value!;

void main() {
  test('tải các liên kết đã lưu', () async {
    final (c, _) = await make(seed: [l('e1', 'n1', o1), l('e1', 'ser')]);
    expect(show(state(c)), 'e1|s|ser ; e1|2026-11-02T02:00:00.000Z|n1');
  });

  test('link: hiện ngay (lạc quan), thay liên kết cùng (sự kiện, lần xảy ra), ghi vào kho', () async {
    final (c, repo) = await make(seed: [l('e1', 'old', o1)]);
    final f = c.read(eventNotesProvider.notifier).link(l('e1', 'new', o1));
    expect(show(state(c)), 'e1|2026-11-02T02:00:00.000Z|new', reason: 'lạc quan, không nhân đôi');
    await f;
    expect(show(await repo.load()), 'e1|2026-11-02T02:00:00.000Z|new');
  });

  test('link lỗi: hoàn lại đúng danh sách cũ và ném CalendarException', () async {
    final (c, repo) = await make(seed: [l('e1', 'old', o1)]);
    repo.fail = true;
    await expectLater(c.read(eventNotesProvider.notifier).link(l('e1', 'new', o1)), throwsA(isA<CalendarException>()));
    expect(show(state(c)), 'e1|2026-11-02T02:00:00.000Z|old');
    await expectLater(c.read(eventNotesProvider.notifier).link(l('e2', 'x')), throwsA(isA<CalendarException>()));
    expect(state(c), hasLength(1));
  });

  test('người bình luận và người xem không gắn được', () async {
    for (final role in [WorkspaceRole.commenter, WorkspaceRole.viewer]) {
      final (c, repo) = await make(role: role);
      await expectLater(c.read(eventNotesProvider.notifier).link(l('e1', 'n')), throwsA(isA<CalendarException>()), reason: '$role');
      expect(state(c), isEmpty);
      expect(await repo.load(), isEmpty);
    }
  });

  test('unlinkEvent: gỡ mọi liên kết của sự kiện, giữ các sự kiện khác; lỗi thì hoàn lại', () async {
    final (c, repo) = await make(seed: [l('e1', 'a', o1), l('e1', 'ser'), l('e2', 'x')]);
    repo.fail = true;
    await expectLater(c.read(eventNotesProvider.notifier).unlinkEvent('e1'), throwsA(isA<CalendarException>()));
    expect(state(c), hasLength(3));
    repo.fail = false;
    await c.read(eventNotesProvider.notifier).unlinkEvent('e1');
    expect(show(state(c)), 'e2|s|x');
    expect(show(await repo.load()), 'e2|s|x');
  });

  test('unlinkNote: gỡ mọi liên kết tới ghi chú ở mọi sự kiện; lỗi thì hoàn lại', () async {
    final (c, repo) = await make(seed: [l('e1', 'shared', o1), l('e2', 'shared'), l('e2', 'keep', o2)]);
    repo.fail = true;
    await expectLater(c.read(eventNotesProvider.notifier).unlinkNote('shared'), throwsA(isA<CalendarException>()));
    expect(state(c), hasLength(3));
    repo.fail = false;
    await c.read(eventNotesProvider.notifier).unlinkNote('shared');
    expect(show(state(c)), 'e2|2026-11-09T02:00:00.000Z|keep');
  });
}
