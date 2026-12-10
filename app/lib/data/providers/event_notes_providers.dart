import '../errors/err_code.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/state/app_state.dart';
import '../repositories/calendar_repository.dart' show CalendarException;

import '../drift/drift_event_notes_repository.dart';
import '../fake/fake_event_notes_repository.dart';
import 'database_providers.dart';
import '../meeting/meeting_notes.dart';
import '../repositories/event_notes_repository.dart';

/// Release dùng Drift (liên kết nằm cùng DB với ghi chú, xếp outbox); debug/test dùng bản giả.
final eventNotesRepositoryProvider = Provider<EventNotesRepository>((ref) {
  if (ref.watch(useLocalDataProvider)) return DriftEventNotesRepository(ref.watch(appDatabaseProvider), outbox: ref.watch(outboxRecorderProvider));
  return FakeEventNotesRepository();
});

/// Liên kết sự kiện ⇄ ghi chú (tờ họp). Lạc quan, hoàn lại khi lỗi, kiểm quyền (editor+) như `CalendarNotifier`.
class EventNotesNotifier extends AsyncNotifier<List<EventNoteLink>> {
  @override
  Future<List<EventNoteLink>> build() => ref.watch(eventNotesRepositoryProvider).load();

  Future<void> link(EventNoteLink link) async {
    _needEdit(ErrCode.noPermAttachNote);
    final before = state.value ?? const <EventNoteLink>[];
    await _apply(before, addLink(before, link), () => ref.read(eventNotesRepositoryProvider).link(link));
  }

  Future<void> unlinkEvent(String eventId) async {
    _needEdit(ErrCode.noPermDetachNote);
    final before = state.value ?? const <EventNoteLink>[];
    await _apply(before, [for (final k in before) if (k.eventId != eventId) k], () => ref.read(eventNotesRepositoryProvider).unlinkEvent(eventId));
  }

  Future<void> unlinkNote(String noteId) async {
    _needEdit(ErrCode.noPermDetachNote);
    final before = state.value ?? const <EventNoteLink>[];
    await _apply(before, [for (final k in before) if (k.noteId != noteId) k], () => ref.read(eventNotesRepositoryProvider).unlinkNote(noteId));
  }

  void _needEdit(ErrCode denied) {
    if (!ref.read(currentRoleProvider).canEdit) throw CalendarException(denied.msg);
  }

  Future<void> _apply(List<EventNoteLink> before, List<EventNoteLink> after, Future<void> Function() write) async {
    state = AsyncData(after);
    try {
      await write();
    } catch (e) {
      state = AsyncData(before);
      throw CalendarException(e is CalendarException ? e.message : 'Không lưu được liên kết ghi chú');
    }
  }
}

final eventNotesProvider = AsyncNotifierProvider.autoDispose<EventNotesNotifier, List<EventNoteLink>>(EventNotesNotifier.new, retry: (_, _) => null, dependencies: [eventNotesRepositoryProvider]);
