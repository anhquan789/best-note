import 'dart:ui' show Locale;

import '../core/utils/note_time.dart' show noteTimeYesterday;
import '../data/notes/note_views.dart';
import '../data/security/note_lock.dart';
import 'app_localizations.dart';

/// Chữ do tầng dữ liệu tạo sẵn bằng tiếng Việt nhưng hiện cho người dùng: nhãn thời gian của ghi chú và tên thư mục thông minh gợi ý.
extension NoteTextL10n on AppLocalizations {
  /// `Note.time` là chuỗi ngắn từ `formatNoteTime` ("14:05", "Hôm qua", "T2".."CN", "05/11"); chỉ "Hôm qua" và thứ cần đổi ngôn ngữ.
  String noteTimeText(String time) {
    if (time == noteTimeYesterday) return notifYesterday;
    const wd = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];
    final i = wd.indexOf(time);
    if (i < 0) return time;
    return [noteTimeWd1, noteTimeWd2, noteTimeWd3, noteTimeWd4, noteTimeWd5, noteTimeWd6, noteTimeWd7][i];
  }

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
