import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/note.dart';
import '../notes/note_views.dart';

enum SmartFolderError { forbidden, noRules, nameTooLong, badRange, badDays, notFound, limit }

class SmartFolderException implements Exception {
  const SmartFolderException(this.error);
  final SmartFolderError error;
  @override
  String toString() => 'SmartFolderException($error)';
}

const smartFolderMax = 20;

/// Thư mục thông minh của máy này (lưu cục bộ). Chưa lưu gì thì có hai thư mục gợi ý (Việc cần làm, Mới sửa tuần này).
/// Tạo/xóa cần quyền sửa; thư mục chỉ gom để xem, không chuyển ghi chú đi. TODO(sync): lưu theo không gian.
class SmartFoldersNotifier extends Notifier<List<SmartFolder>> {
  @override
  List<SmartFolder> build() => throw UnimplementedError();

  /// Tạo thư mục; trả thư mục mới. Ném [SmartFolderException] khi không hợp lệ hoặc không có quyền.
  SmartFolder add({required String name, required List<SmartRule> rules, bool matchAll = true}) => throw UnimplementedError();

  void remove(String id) => throw UnimplementedError();
}

final smartFoldersProvider = NotifierProvider<SmartFoldersNotifier, List<SmartFolder>>(SmartFoldersNotifier.new);

/// Ghi chú khớp một thư mục thông minh (theo giờ hiện tại và múi giờ người xem). Ghi chú khóa ẩn nội dung giữ nguyên chế độ che.
final smartFolderNotesProvider = FutureProvider.autoDispose.family<List<NoteItem>, String>((ref, id) => throw UnimplementedError());

class GallerySortNotifier extends Notifier<GallerySort> {
  @override
  GallerySort build() => throw UnimplementedError();
  void set(GallerySort s) => throw UnimplementedError();
}

/// Cách sắp xếp của chế độ thư viện, nhớ trên máy này.
final gallerySortProvider = NotifierProvider<GallerySortNotifier, GallerySort>(GallerySortNotifier.new);
