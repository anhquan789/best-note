import '../../l10n/app_localizations.dart';

/// Một bản phát hành trong màn "Có gì mới". Chữ nằm trong ARB; [items] trả danh sách theo ngôn ngữ đã chọn.
class ReleaseNote {
  const ReleaseNote({required this.version, required this.date, required this.items});
  final String version;
  final DateTime date;
  final List<String> Function(AppLocalizations l) items;
}

/// Mới nhất đứng đầu. Chỉ ghi chức năng chạy được ở bản phát hành (không bịa lịch sử, không khoe tính năng chưa nối).
/// Ngày 0.1.0 là ngày mở PR release v0.1.0. Thêm bản mới khi Tech Lead phát hành.
final List<ReleaseNote> releaseNotes = [
  ReleaseNote(version: '0.1.0', date: DateTime(2026, 12, 3), items: (l) => [l.releaseNote010Item1, l.releaseNote010Item2, l.releaseNote010Item3, l.releaseNote010Item4, l.releaseNote010Item5, l.releaseNote010Item6, l.releaseNote010Item7]),
];
