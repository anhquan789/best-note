import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/fake/fake_notes_repository.dart';
import '../../data/models/note.dart';
import '../../data/repositories/notes_repository.dart';

/// Bản release phải nối repository thật (M2: Drift/Firestore); chỉ debug/test dùng bản giả.
final notesRepositoryProvider = Provider<NotesRepository>((ref) {
  if (kReleaseMode) throw UnimplementedError('NotesRepository thật chưa được nối (M2). Ghi đè notesRepositoryProvider.');
  return const FakeNotesRepository();
});

/// Tắt tự thử lại của Riverpod 3 để lỗi hiện ngay và người dùng bấm "Thử lại".
/// `dependencies` để ProviderScope lồng nhau (kịch bản debug) ghi đè được repository.
final notesProvider = FutureProvider.autoDispose<NotesSnapshot>(
  (ref) => ref.watch(notesRepositoryProvider).loadNotes(),
  retry: (_, _) => null,
  dependencies: [notesRepositoryProvider],
);
