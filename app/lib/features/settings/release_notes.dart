/// Một bản phát hành trong màn "Có gì mới".
class ReleaseNote {
  const ReleaseNote({required this.version, required this.date, required this.items});
  final String version;
  final DateTime date;
  final List<String> items;
}

/// Mới nhất đứng đầu.
final List<ReleaseNote> releaseNotes = [];
