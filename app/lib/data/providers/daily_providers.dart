import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/calendar_dates.dart';
import '../daily/daily_note.dart';
import '../fake/fake_note_documents_repository.dart';
import '../models/note_document.dart';
import '../repositories/note_documents_repository.dart';
import 'editor_providers.dart';

/// Tra ghi chú theo mã mà không coi "chưa có" là lỗi. Bản giả của debug trả ghi chú mẫu cho mọi mã lạ nên phải hỏi kho trực tiếp.
extension FindNote on NoteDocumentsRepository {
  Future<NoteDocument?> findNote(String id) async {
    final self = this;
    if (self is FakeNoteDocumentsRepository) return self.peek(id);
    try {
      return await load(id);
    } on DocumentException {
      return null;
    }
  }
}

/// Ghi chú hằng ngày của một ngày (khóa `yyyy-MM-dd`); null nếu chưa có. Gọi `ref.invalidate` sau khi tạo/lưu để ô trong lịch ngày cập nhật.
final dailyNoteProvider = FutureProvider.autoDispose.family<NoteDocument?, String>((ref, key) async {
  final day = parseDateKey(key);
  if (day == null) return null;
  return ref.watch(noteDocumentsRepositoryProvider).findNote(dailyNoteId(day));
});
