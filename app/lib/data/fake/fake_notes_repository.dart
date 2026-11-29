import 'dart:async';

import '../../features/notes/notes_data.dart';
import '../../features/notes/notes_providers.dart';

/// Bản giả cho tới M2. Kịch bản: `empty` (rỗng), `loading` (không bao giờ xong), `error` (lỗi mạng).
class FakeNotesRepository implements NotesRepository {
  @override
  Future<List<NoteItem>> loadNotes(String scenario) async {
    switch (scenario) {
      case 'loading':
        return Completer<List<NoteItem>>().future;
      case 'error':
        await Future<void>.delayed(const Duration(milliseconds: 300));
        throw const NotesLoadException('Dữ liệu đã lưu trên máy vẫn dùng được. Thử lại khi có mạng.');
      case 'empty':
        await Future<void>.delayed(const Duration(milliseconds: 300));
        return const [];
    }
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return mockNotes;
  }
}
