import 'dart:ui' show Rect;

import '../../data/db/rescue.dart';
import '../../data/export/note_file_sink.dart';
import '../../l10n/app_localizations.dart';

/// Chạy cứu dữ liệu rồi mở bảng chia sẻ; trả câu báo cho người dùng. [done] khác null khi đã lưu xong hoặc không có gì để lưu.
/// Dùng chung cho màn tệp hỏng (Q329) và bản giữ lại trong Cài đặt (Q340).
Future<({List<String> lines, Rescue? done, bool saved})> rescueAndShare(Future<Rescue> Function() run, NoteFileSink? sink, AppLocalizations l, {Rect? origin}) async {
  try {
    final r = await run();
    final file = r.file;
    final lost = [
      if (r.unreadable > 0) l.dbRescueLost(r.unreadable),
      if (r.unknownLost) l.dbRescueLostUnknown,
      if (r.partial > 0) l.dbRescuePartial(r.partial),
      if (r.locked > 0) l.dbRescueLocked(r.locked),
    ];
    if (file == null) return (lines: [l.dbRescueNothing, ...lost], done: r, saved: false);
    if (sink != null && await sink.share(file, origin: origin)) return (lines: [l.dbRescueDone(r.notes, r.events, r.tasks), ...lost], done: r, saved: true);
    return (lines: [l.dbRescueCancelled], done: null, saved: false);
  } catch (_) {
    return (lines: [l.dbRescueFail], done: null, saved: false);
  }
}
