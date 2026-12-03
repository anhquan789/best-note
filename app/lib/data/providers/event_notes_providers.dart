import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../fake/fake_event_notes_repository.dart';
import '../meeting/meeting_notes.dart';
import '../repositories/event_notes_repository.dart';

final eventNotesRepositoryProvider = Provider<EventNotesRepository>((ref) => FakeEventNotesRepository());

/// Liên kết sự kiện ⇄ ghi chú (tờ họp). Lạc quan, hoàn lại khi lỗi, kiểm quyền (editor+) như `CalendarNotifier`.
class EventNotesNotifier extends AsyncNotifier<List<EventNoteLink>> {
  @override
  Future<List<EventNoteLink>> build() => ref.watch(eventNotesRepositoryProvider).load();

  Future<void> link(EventNoteLink link) => throw UnimplementedError();
  Future<void> unlinkEvent(String eventId) => throw UnimplementedError();
  Future<void> unlinkNote(String noteId) => throw UnimplementedError();
}

final eventNotesProvider = AsyncNotifierProvider.autoDispose<EventNotesNotifier, List<EventNoteLink>>(EventNotesNotifier.new, retry: (_, _) => null, dependencies: [eventNotesRepositoryProvider]);
