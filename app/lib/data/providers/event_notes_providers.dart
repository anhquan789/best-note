import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/state/app_state.dart';
import '../repositories/calendar_repository.dart' show CalendarException;

import '../fake/fake_event_notes_repository.dart';
import '../meeting/meeting_notes.dart';
import '../repositories/event_notes_repository.dart';

final eventNotesRepositoryProvider = Provider<EventNotesRepository>((ref) => FakeEventNotesRepository());

/// Liên kết sự kiện ⇄ ghi chú (tờ họp). Lạc quan, hoàn lại khi lỗi, kiểm quyền (editor+) như `CalendarNotifier`.
class EventNotesNotifier extends AsyncNotifier<List<EventNoteLink>> {
  @override
  Future<List<EventNoteLink>> build() => ref.watch(eventNotesRepositoryProvider).load();

  Future<void> link(EventNoteLink link) async {
    _needEdit('gắn ghi chú');
    final before = state.value ?? const <EventNoteLink>[];
    await _apply(before, addLink(before, link), () => ref.read(eventNotesRepositoryProvider).link(link));
  }

  Future<void> unlinkEvent(String eventId) async {
    _needEdit('gỡ ghi chú');
    final before = state.value ?? const <EventNoteLink>[];
    await _apply(before, [for (final k in before) if (k.eventId != eventId) k], () => ref.read(eventNotesRepositoryProvider).unlinkEvent(eventId));
  }

  Future<void> unlinkNote(String noteId) async {
    _needEdit('gỡ ghi chú');
    final before = state.value ?? const <EventNoteLink>[];
    await _apply(before, [for (final k in before) if (k.noteId != noteId) k], () => ref.read(eventNotesRepositoryProvider).unlinkNote(noteId));
  }

  void _needEdit(String verb) {
    if (!ref.read(currentRoleProvider).canEdit) throw CalendarException('Bạn không có quyền $verb');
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
