import 'dart:io';

/// Xóa các tệp cục bộ [paths] (tệp đính kèm của ghi chú đã xóa vĩnh viễn). Chỉ xóa TỆP; bỏ qua đường dẫn rỗng, không tồn tại,
/// là thư mục hoặc lỗi quyền (không bao giờ ném lỗi, một tệp lỗi không chặn các tệp còn lại).
Future<void> deleteLocalFiles(List<String> paths) async {
  for (final p in paths) {
    if (p.isEmpty) continue;
    try {
      if (await FileSystemEntity.type(p, followLinks: false) == FileSystemEntityType.file) await File(p).delete();
    } catch (_) {
      // Tệp đang bị khóa/không đủ quyền/đường dẫn hỏng: bỏ qua, xử lý tệp kế tiếp.
    }
  }
}
