/// Cổng đo lường (SCR-PRIV-CONSENT, WP-15). Bản cục bộ ghi vào bộ nhớ; bản Firebase Analytics nối sau khi có Firebase (không gọi Firebase, không đặt khóa ngoài ở đây).
/// Mọi sự kiện đi qua `canSendAnalytics` (đã đồng ý + đúng phiên bản chính sách + cờ từ xa + hệ điều hành không hạn chế theo dõi), tại thời điểm ghi.
abstract class AnalyticsSink {
  /// Ghi một sự kiện. Không bao giờ ném; sự kiện ngoài danh sách cho phép hoặc khi chưa được phép gửi thì bị bỏ.
  void log(String name, [Map<String, Object> props = const {}]);
}

/// Danh sách cho phép: tên sự kiện → các khóa thuộc tính được phép. Không có khóa nào mang nội dung ghi chú, tên người, email hay vị trí.
const analyticsAllowlist = <String, Set<String>>{
  'app_open': {},
  'screen_view': {'screen'},
  'feature_used': {'feature'},
  'note_created': {'source'},
  'sync_finished': {'result'},
};

/// Số sự kiện tối đa giữ trong bộ nhớ (vòng: bỏ cái cũ nhất).
const analyticsBufferCap = 200;

final _safeValue = RegExp(r'^[a-z0-9_:.\-]{1,40}$');

/// Giá trị thuộc tính hợp lệ: chuỗi ngắn chỉ gồm chữ thường không dấu, số, `_ : . -` (loại tên người, câu chữ, email), hoặc số, hoặc đúng/sai.
bool isSafeAnalyticsValue(Object? v) => switch (v) {
      final String s => _safeValue.hasMatch(s),
      final num n => n.isFinite,
      bool _ => true,
      _ => false,
    };

class AnalyticsRecord {
  const AnalyticsRecord({required this.name, required this.props, required this.atUtc});
  final String name;
  final Map<String, Object> props;
  final DateTime atUtc;
}

class LocalAnalyticsSink implements AnalyticsSink {
  LocalAnalyticsSink({required this.canSend, required this.now});

  /// Điều kiện gửi, kiểm mỗi lần ghi (rút đồng ý giữa chừng thì dừng ngay).
  final bool Function() canSend;
  final DateTime Function() now;
  final _records = <AnalyticsRecord>[];

  List<AnalyticsRecord> get records => List.unmodifiable(_records);

  @override
  void log(String name, [Map<String, Object> props = const {}]) {
    try {
      final allowed = analyticsAllowlist[name];
      if (allowed == null) return;
      if (props.keys.any((k) => !allowed.contains(k)) || props.values.any((v) => !isSafeAnalyticsValue(v))) return;
      if (!canSend()) return;
      _records.add(AnalyticsRecord(name: name, props: Map.unmodifiable(props), atUtc: now().toUtc()));
      if (_records.length > analyticsBufferCap) _records.removeRange(0, _records.length - analyticsBufferCap);
    } catch (_) {
      // Đo lường không được tự gây lỗi.
    }
  }
}
