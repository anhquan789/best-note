import 'dart:ui' show Locale;

import '../core/utils/note_time.dart';
import '../data/models/note.dart' show NoteUser;
import '../data/notes/note_views.dart';
import '../data/presence/presence.dart' show PresenceSummary;
import '../data/security/app_lock.dart' show AuthReason;
import '../data/security/note_lock.dart';
import 'app_localizations.dart';

/// Chữ do tầng dữ liệu tạo sẵn bằng tiếng Việt nhưng hiện cho người dùng: nhãn thời gian của ghi chú và tên thư mục thông minh gợi ý.
extension NoteTextL10n on AppLocalizations {
  /// Nhãn thời gian ngắn của ghi chú theo ngôn ngữ đang chọn; giờ và ngày/tháng giữ nguyên, "hôm qua" và thứ lấy từ ARB.
  String noteTimeText(NoteTime t) => switch (t.kind) {
        NoteTimeKind.none => '',
        NoteTimeKind.clock || NoteTimeKind.date => t.text,
        NoteTimeKind.yesterday => notifYesterday,
        NoteTimeKind.weekday => [noteTimeWd1, noteTimeWd2, noteTimeWd3, noteTimeWd4, noteTimeWd5, noteTimeWd6, noteTimeWd7][(t.weekday - 1).clamp(0, 6)],
      };

  /// Thời gian còn lại để hoàn tác xóa không gian: "còn 6 ngày", "còn 5 giờ", "còn 12 phút", "sắp hết hạn".
  String undoRemainingText(Duration d) {
    if (d.inDays >= 1) return wsUndoLeftDays(d.inDays);
    if (d.inHours >= 1) return wsUndoLeftHours(d.inHours);
    if (d.inMinutes >= 1) return wsUndoLeftMinutes(d.inMinutes);
    return wsUndoLeftSoon;
  }

  /// Lý do hiện trong hộp thoại xác thực của hệ điều hành.
  String authReasonText(AuthReason r, {required String app}) => switch (r) {
        AuthReason.unlockApp => authReasonUnlockApp(app),
        AuthReason.enableLock => authReasonEnableLock,
        AuthReason.disableLock => authReasonDisableLock,
        AuthReason.openNote => authReasonOpenNote,
      };

  /// Nhãn gọn cho trình đọc màn hình: tên tối đa 3 người và số người còn lại.
  String presenceLabelText(PresenceSummary s, {required String meLabel}) {
    final names = [for (final v in s.avatars) v.isMe ? meLabel : v.member.name].join(', ');
    return s.extra > 0 ? presenceLabelMore(names, s.extra) : presenceLabelOne(names);
  }

  /// Tên tác giả hiện ở danh sách: từ cuối của tên, hoặc "Thành viên cũ" khi đã rời.
  String noteAuthorName(NoteUser u) => u.isMe ? commentsMe : (u.isFormer ? commentsUnknownAuthor : (u.name.trim().isEmpty ? membersPageNoName : u.displayName));

  /// Chữ cái đầu trong ảnh đại diện: của chữ "Bạn" khi là mình, ngược lại chữ viết tắt đã lưu.
  String noteAuthorInitial(NoteUser u) => u.isMe ? String.fromCharCode(commentsMe.runes.first) : u.short;

  /// Hai thư mục thông minh gợi ý (chưa lưu) có tên tiếng Việt cố định ở tầng dữ liệu; thư mục người dùng tạo giữ nguyên tên.
  String smartFolderName(SmartFolder f) {
    final vi = lookupAppLocalizations(const Locale('vi'));
    if (f.id == 'sf-todo' && f.name == vi.smartDefaultTodo) return smartDefaultTodo;
    if (f.id == 'sf-week' && f.name == vi.smartDefaultWeek) return smartDefaultWeek;
    return f.name;
  }

  /// Nhãn lựa chọn "Khóa lại sau" của khóa ghi chú.
  String noteRelockLabel(NoteRelock r) => switch (r) {
        NoteRelock.immediately => lockRelockImmediately,
        NoteRelock.oneMinute => lockRelockOneMinute,
        NoteRelock.fiveMinutes => lockRelockFiveMinutes,
      };
}
