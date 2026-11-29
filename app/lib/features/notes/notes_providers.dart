import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/fake/fake_notes_repository.dart';
import 'notes_data.dart';

/// Nguồn danh sách ghi chú. [scenario] chỉ để thử trạng thái (prototype `?state=`): '', `empty`, `loading`, `error`.
abstract class NotesRepository {
  Future<List<NoteItem>> loadNotes(String scenario);
}

class NotesLoadException implements Exception {
  const NotesLoadException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Bản release phải nối repository thật (M2: Drift/Firestore); chỉ debug/test dùng bản giả.
final notesRepositoryProvider = Provider<NotesRepository>((ref) {
  if (kReleaseMode) throw UnimplementedError('NotesRepository thật chưa được nối (M2). Ghi đè notesRepositoryProvider.');
  return FakeNotesRepository();
});

/// Tắt tự thử lại của Riverpod 3 để lỗi hiện ngay và người dùng bấm "Thử lại".
final notesProvider = FutureProvider.autoDispose.family<List<NoteItem>, String>(
  (ref, scenario) => ref.watch(notesRepositoryProvider).loadNotes(scenario),
  retry: (_, _) => null,
);
