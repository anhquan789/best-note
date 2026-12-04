/// Đường dẫn tới sự kiện, kèm lần xảy ra (`at` = mili giây UTC của giờ bắt đầu) khi mở từ một lần của sự kiện lặp.
/// Sự kiện cả ngày dùng ngày thuần UTC (nửa đêm UTC).
String eventPath(String id, {DateTime? at, bool edit = false}) {
  final base = '/calendar/event/$id${edit ? '/edit' : ''}';
  return at == null ? base : '$base?at=${at.toUtc().millisecondsSinceEpoch}';
}
