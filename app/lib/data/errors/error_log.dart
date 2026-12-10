import 'dart:convert';

/// Nguồn của lỗi chưa bắt: khung giao diện (build/callback), nền tảng (PlatformDispatcher), hoặc Future/Zone.
enum ErrorSource { flutter, platform, zone }

/// Một mục nhật ký lỗi: CHỈ nguồn, loại lỗi (tên kiểu), thời điểm và màn (đường dẫn đã thay id bằng `:id`).
/// Không có thông điệp lỗi, ngăn xếp, tiêu đề/nội dung ghi chú, email hay token (thông điệp lỗi có thể chứa các thứ đó).
class ErrorLogEntry {
  const ErrorLogEntry({required this.source, required this.type, required this.atUtc, required this.screen});
  final ErrorSource source;
  final String type;
  final DateTime atUtc;
  final String screen;

  Map<String, Object?> toMap() => {'s': source.name, 't': type, 'a': atUtc.toUtc().toIso8601String(), 'c': screen};

  static ErrorLogEntry? fromMap(Object? m) {
    if (m is! Map) return null;
    final source = ErrorSource.values.where((s) => s.name == m['s']).firstOrNull;
    final at = DateTime.tryParse('${m['a']}');
    if (source == null || m['t'] is! String || m['c'] is! String || at == null) return null;
    return ErrorLogEntry(source: source, type: m['t'] as String, atUtc: at.toUtc(), screen: m['c'] as String);
  }
}

/// Nhật ký lỗi cục bộ dạng vòng: giữ tối đa [maxEntries] mục gần nhất.
class ErrorLog {
  ErrorLog([Iterable<ErrorLogEntry> initial = const []]) {
    initial.forEach(add);
  }

  static const maxEntries = 200;
  final List<ErrorLogEntry> _entries = [];

  List<ErrorLogEntry> get entries => List.unmodifiable(_entries);

  void add(ErrorLogEntry e) {
    _entries.add(e);
    if (_entries.length > maxEntries) _entries.removeRange(0, _entries.length - maxEntries);
  }

  String toJson() => jsonEncode([for (final e in _entries) e.toMap()]);

  /// Đọc lại từ JSON; dữ liệu thiếu hoặc hỏng cho nhật ký rỗng (không bao giờ ném).
  factory ErrorLog.fromJson(String? json) {
    if (json == null) return ErrorLog();
    try {
      final data = jsonDecode(json);
      if (data is! List) return ErrorLog();
      return ErrorLog([for (final m in data) ?ErrorLogEntry.fromMap(m)]);
    } on FormatException {
      return ErrorLog();
    }
  }
}

/// Đường dẫn màn đã bỏ phần truy vấn; đoạn có chữ số, quá dài hoặc không phải chữ Latin (id, mã, token, nội dung người dùng) thành `:id`.
String screenOf(String path) {
  final clean = path.split('?').first.split('#').first;
  final segs = [for (final s in clean.split('/')) if (s.isNotEmpty) s];
  if (segs.isEmpty) return '/';
  final ok = RegExp(r'^[A-Za-z_-]+$');
  return '/${segs.map((s) => ok.hasMatch(s) && s.length < 16 && !s.contains('-') ? s : ':id').join('/')}';
}
