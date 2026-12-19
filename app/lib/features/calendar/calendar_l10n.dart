import '../../l10n/formats.dart';
import '../../data/calendar/offline_queue.dart';
import '../../data/db/outbox_op.dart';
import '../../l10n/app_localizations.dart';

/// Mỗi màu kèm một hình riêng để phân biệt được khi không thấy rõ màu (NFR-022). Không phụ thuộc ngôn ngữ.
const calendarColorGlyphs = ['●', '▲', '■', '◆', '★', '✚', '▼', '♥'];

/// Các mức thời lượng (phút) trong bảng chọn giờ.
const timeSheetDurations = [15, 30, 45, 60, 90, 120];

/// Nhãn nút thời lượng nhanh: +1h, +2h, còn lại +phút (không phụ thuộc ngôn ngữ).
String calendarDurationLabel(int minutes) => minutes == 60 ? '+1h' : (minutes == 120 ? '+2h' : '+$minutes');

/// Chuỗi của nhóm Lịch cần chọn/ghép theo giá trị. Văn bản nằm trong ARB; ở đây chỉ chọn khóa và ghép phần không phụ thuộc ngôn ngữ.
extension CalendarL10n on AppLocalizations {
  /// Chênh lệch múi giờ so với giờ của bạn: "Cùng giờ", "+7 giờ", "−3:30 giờ".
  String tzDiff(int minutes) {
    if (minutes == 0) return calTzSame;
    final a = minutes.abs();
    final mm = a % 60 == 0 ? '' : ':${(a % 60).toString().padLeft(2, '0')}';
    return calTzDiffHours(minutes < 0 ? '−' : '+', a ~/ 60, mm);
  }

  List<String> get calColorNames => [calColor0, calColor1, calColor2, calColor3, calColor4, calColor5, calColor6, calColor7];

  String dayChecked(bool done) => done ? dayCheckedOn : dayCheckedOff;

  String tickLabel(String task, bool done) => done ? meetTasksReopenLabel(task) : meetTasksTickLabel(task);
  String dueDate(DateTime d) => formatMonthDay(localeName, d);
  String sourceLine(String title, DateTime d) => '$title · ${formatMonthDay(localeName, d)}';

  String offlineCache(DateTime from, DateTime to) => from.year == to.year ? calOfflineCacheSameYear(from.month, to.month, to.year) : calOfflineCacheDiffYear(from.month, from.year, to.month, to.year);
  String offlineKind(OutboxKind k, String hm) => '${switch (k) { OutboxKind.create => calOfflineKindCreate, OutboxKind.update => calOfflineKindUpdate, OutboxKind.delete => calOfflineKindDelete }} · $hm';
  String offlineState(OfflineItemState s) => switch (s) { OfflineItemState.waiting => calOfflineStateWaiting, OfflineItemState.conflict => calOfflineStateConflict, OfflineItemState.rejected => calOfflineStateRejected };
  String offlineRejected(String? error) => error == null || error.isEmpty ? calOfflineRejectedWithout : calOfflineRejectedWith(error);

  String timeDuration(int minutes) {
    final h = minutes ~/ 60, m = minutes % 60;
    if (h == 0) return timeSheetMinutes(m);
    return m == 0 ? timeSheetHours(h) : timeSheetHoursMinutes(h, m);
  }

  String timeSummary(String from, String to, int minutes) => timeSheetSummary(from, to, timeDuration(minutes));
}
