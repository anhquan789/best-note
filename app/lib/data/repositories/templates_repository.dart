import '../models/note_template.dart';

/// Kho đặt được mô tả, biểu tượng, màu của một mẫu team (dùng khi nhập bản sao lưu, Q353).
abstract class TemplateStyler {
  Future<void> restyle(String id, {required String description, required String icon, required int colorIndex});
}

/// Mẫu CỦA TEAM trong không gian hiện tại (mẫu có sẵn nằm trong `builtin_templates.dart`, notifier tự ghép). M2: bản thật đọc/ghi Firestore.
/// Quyền (lưu/đổi tên/xóa mẫu của team: editor+) PHẢI do Security Rules thực thi.
abstract class TemplatesRepository {
  Future<List<NoteTemplate>> load();

  /// Lưu [blocks] thành mẫu của team với tên [name].
  Future<NoteTemplate> create(String name, List<TemplateBlock> blocks);
  Future<void> rename(String id, String name);
  Future<void> delete(String id);

  /// Khôi phục mẫu vừa xóa (nút "Hoàn tác").
  /// [index] là vị trí cũ trong danh sách mẫu của team để chèn lại đúng chỗ.
  Future<void> restore(NoteTemplate template, {required int index});
}

class TemplateException implements Exception {
  const TemplateException(this.message);
  final String message;
  @override
  String toString() => message;
}
