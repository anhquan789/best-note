import '../../core/utils/note_time.dart';

/// Model ghi chú dùng chung giữa tầng data và giao diện.
class NoteUser {
  const NoteUser(this.name, this.short, this.colorIndex)
      : isFormer = false,
        isUnknown = false,
        isMe = false;

  /// Người viết ở không gian chung mà máy này chưa hỏi được máy chủ là ai (đang tải, mất mạng): giao diện không hiện tác giả, không khẳng định họ đã rời.
  const NoteUser.unknown()
      : name = '',
        short = '',
        colorIndex = 0,
        isFormer = false,
        isUnknown = true,
        isMe = false;

  /// Chính người đang dùng app, khi chưa có tên hiển thị (bản dùng thử một người, hoặc chưa đặt tên ở Hồ sơ): giao diện hiện "Bạn" theo ngôn ngữ.
  const NoteUser.me()
      : name = '',
        short = '',
        colorIndex = 0,
        isFormer = false,
        isUnknown = false,
        isMe = true;

  /// Tác giả đã rời không gian: không có tên; giao diện hiện "Thành viên cũ" theo ngôn ngữ.
  const NoteUser.former()
      : name = '',
        short = '?',
        colorIndex = 0,
        isFormer = true,
        isUnknown = false,
        isMe = false;
  final String name, short;
  final bool isFormer, isMe, isUnknown;

  /// Chỉ số màu trong bảng màu theo token (`eventColors`), cùng quy ước với avatar thành viên.
  final int colorIndex;

  /// Prototype hiển thị từ cuối của tên (vd. "Linh Trần" → "Trần").
  String get displayName => name.split(' ').last;
}

class NoteItem {
  const NoteItem({
    required this.id,
    required this.title,
    required this.preview,
    this.time = NoteTime.none,
    required this.pinned,
    required this.folderId,
    required this.tagIds,
    required this.by,
    required this.collab,
    required this.colorIndex,
    this.icon = '',
    this.locked = false,
    this.updatedAtUtc,
    this.hasChecklist = false,
  });
  final String id, title, preview;

  /// Lần sửa cuối ở dạng có kiểu; hiển thị bằng `AppLocalizations.noteTimeText`.
  final NoteTime time;

  /// Nhãn để vẽ lúc [nowUtc]. Dữ liệu thật chỉ giữ mốc [updatedAtUtc] nên nhãn đổi theo ngày; [time] chỉ dùng cho dữ liệu mẫu có nhãn cố định.
  NoteTime timeAt(DateTime nowUtc, String tz) => time.kind != NoteTimeKind.none || updatedAtUtc == null ? time : noteTimeOf(updatedAtUtc!, nowUtc, tz);

  /// Id thư mục chứa ghi chú ('' = không thư mục); tên được tra từ danh sách thư mục nên đổi tên không làm mất liên kết.
  final String folderId;

  /// Id các thẻ gắn vào ghi chú; tên và màu tra từ danh sách thẻ.
  final List<String> tagIds;
  final bool pinned;
  final NoteUser by;
  final int collab;
  final int colorIndex; // 0..7 ↔ --c1..--c8

  /// Biểu tượng (tên trong `AppIcon`); rỗng = mặc định.
  final String icon;

  /// Ghi chú đã bật khóa (SCR-NOTE-LOCK): danh sách có thể ẩn xem trước ([preview] rỗng) và hiện biểu tượng khóa.
  final bool locked;

  /// Lần sửa cuối (UTC); null khi nguồn dữ liệu không có (bản giả cũ). Dùng cho thư mục thông minh và chế độ thư viện.
  final DateTime? updatedAtUtc;

  /// Có ít nhất một việc (checklist) có chữ. Suy từ nội dung nên bị xóa khi ghi chú khóa ẩn nội dung.
  final bool hasChecklist;

  NoteItem copyWith({String? id, String? title, bool? pinned, String? folderId, List<String>? tagIds, int? colorIndex, String? icon, String? preview, bool? locked, bool? hasChecklist}) => NoteItem(
        id: id ?? this.id,
        title: title ?? this.title,
        preview: preview ?? this.preview,
        time: time,
        pinned: pinned ?? this.pinned,
        folderId: folderId ?? this.folderId,
        tagIds: tagIds ?? this.tagIds,
        by: by,
        collab: collab,
        colorIndex: colorIndex ?? this.colorIndex,
        icon: icon ?? this.icon,
        locked: locked ?? this.locked,
        updatedAtUtc: updatedAtUtc,
        hasChecklist: hasChecklist ?? this.hasChecklist,
      );
}


/// Kết quả một lần tải danh sách ghi chú. Thư mục và thẻ có nguồn riêng (foldersProvider, tagsProvider).
class NotesSnapshot {
  const NotesSnapshot({required this.notes});
  final List<NoteItem> notes;
}

/// Ghi chú trong thùng rác: giữ [retentionDays] ngày kể từ [trashedAt] rồi tự xóa hẳn.
/// Hạn luôn tính từ đồng hồ truyền vào (không chốt lúc tải) để màn hình mở qua nửa đêm vẫn đúng.
class TrashedNote {
  const TrashedNote({required this.id, required this.title, required this.preview, required this.deletedBy, required this.trashedAt, this.folderId = '', this.colorIndex = 0});
  static const retentionDays = 30;
  final String id, title, preview, deletedBy;

  /// Id thư mục gốc ('' = không có). Nếu id không còn trong danh sách thư mục thì thư mục đã bị xóa.
  final String folderId;
  final DateTime trashedAt;
  final int colorIndex;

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
