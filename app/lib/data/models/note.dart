/// Model ghi chú dùng chung giữa tầng data và giao diện.
class NoteUser {
  const NoteUser(this.name, this.short, this.color);
  final String name, short;
  final int color;

  /// Prototype hiển thị từ cuối của tên (vd. "Linh Trần" → "Trần").
  String get displayName => name.split(' ').last;
}

class NoteItem {
  const NoteItem({
    required this.title,
    required this.preview,
    required this.time,
    required this.pinned,
    required this.folder,
    required this.tags,
    required this.by,
    required this.collab,
    required this.colorIndex,
  });
  final String title, preview, time, folder;
  final bool pinned;
  final List<String> tags;
  final NoteUser by;
  final int collab;
  final int colorIndex; // 0..7 ↔ --c1..--c8
}

class FolderItem {
  const FolderItem(this.name, this.colorIndex);
  final String name;
  final int colorIndex;
}


/// Kết quả một lần tải danh sách ghi chú: ghi chú, thư mục và thẻ của không gian hiện tại.
class NotesSnapshot {
  const NotesSnapshot({required this.notes, this.folders = const [], this.tags = const []});
  final List<NoteItem> notes;
  final List<FolderItem> folders;
  final List<String> tags;
}

/// Ghi chú trong thùng rác: giữ [retentionDays] ngày kể từ [trashedAt] rồi tự xóa hẳn.
/// Hạn luôn tính từ đồng hồ truyền vào (không chốt lúc tải) để màn hình mở qua nửa đêm vẫn đúng.
class TrashedNote {
  const TrashedNote({required this.id, required this.title, required this.preview, required this.deletedBy, required this.trashedAt, this.folder = '', this.folderGone = false, this.colorIndex = 0});
  static const retentionDays = 30;
  final String id, title, preview, deletedBy, folder;
  final DateTime trashedAt;
  final int colorIndex;

  /// Thư mục gốc đã bị xóa: ghi chú sẽ về "Không thư mục" khi khôi phục.
  final bool folderGone;

  DateTime get expiresAt => trashedAt.add(const Duration(days: retentionDays));

  /// Số ngày còn lại, làm tròn lên; 0 khi đã hết hạn.
  int daysLeft(DateTime now) {
    final rem = expiresAt.difference(now);
    if (rem <= Duration.zero) return 0;
    return (rem.inMinutes / Duration.minutesPerDay).ceil();
  }

  bool isExpired(DateTime now) => daysLeft(now) == 0;

  /// Số ngày nguyên đã trôi qua kể từ lúc xóa.
  int daysAgo(DateTime now) => now.difference(trashedAt).inDays;
}
