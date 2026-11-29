import '../models/note_template.dart';

/// Mẫu ghi chú của không gian (mẫu có sẵn + mẫu của team). M2: bản thật đọc/ghi Firestore.
/// Quyền (lưu/đổi tên/xóa mẫu của team: editor+) PHẢI do Security Rules thực thi.
abstract class TemplatesRepository {
  Future<List<NoteTemplate>> load();

  /// Lưu [blocks] thành mẫu của team với tên [name].
  Future<NoteTemplate> create(String name, List<TemplateBlock> blocks);
  Future<void> rename(String id, String name);
  Future<void> delete(String id);

  /// Khôi phục mẫu vừa xóa (nút "Hoàn tác").
  Future<void> restore(NoteTemplate template);
}

class TemplateException implements Exception {
  const TemplateException(this.message);
  final String message;
  @override
  String toString() => message;
}
