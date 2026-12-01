import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/state/app_state.dart';
import '../drift/drift_notes_repository.dart';
import '../fake/fake_notes_repository.dart';
import 'database_providers.dart';
import '../models/note.dart';
import '../repositories/notes_repository.dart';

/// Release dùng repository Drift (dữ liệu thật trong máy); debug/test dùng bản giả.
final notesRepositoryProvider = Provider<NotesRepository>((ref) {
  if (ref.watch(useLocalDataProvider)) return DriftNotesRepository(ref.watch(appDatabaseProvider), now: () => DateTime.now().toUtc(), timeZone: () => ref.read(viewerTzProvider));
  return const FakeNotesRepository();
});

/// Tắt tự thử lại của Riverpod 3 để lỗi hiện ngay và người dùng bấm "Thử lại".
/// `dependencies` để ProviderScope lồng nhau (kịch bản debug) ghi đè được repository.
final notesProvider = FutureProvider.autoDispose<NotesSnapshot>(
  (ref) => ref.watch(notesRepositoryProvider).loadNotes(),
  retry: (_, _) => null,
  dependencies: [notesRepositoryProvider],
);
