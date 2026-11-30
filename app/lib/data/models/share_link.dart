import '../../core/utils/secure_code.dart';

final _validCode = RegExp('^[A-Za-z0-9_-]{$secureCodeLength,}\$');

/// Liên kết chia sẻ một ghi chú: chỉ là tên miền của app + mã ngẫu nhiên, KHÔNG chứa tiêu đề hay nội dung.
/// Mã phải đủ mạnh (>= [secureCodeLength] ký tự base62/base64url, ≥ 128 bit): mã ngắn hơn bị từ chối ngay khi tạo,
/// để không bao giờ có liên kết dò được hàng loạt (đặc biệt liên kết công khai). Sinh mã bằng `newSecureCode()`.
class ShareLink {
  ShareLink({required this.code, required this.isPublic}) {
    if (!_validCode.hasMatch(code)) {
      throw ArgumentError.value(code.length > 4 ? '${code.substring(0, 4)}…' : code, 'code', 'Mã liên kết phải có ít nhất $secureCodeLength ký tự base62/base64url');
    }
  }
  final String code;

  /// true = liên kết công khai (/p/…, ai có liên kết cũng xem được, chỉ đọc); false = liên kết thành viên (/n/…, mở theo vai trò của từng người).
  final bool isPublic;

  /// Dạng rút gọn để hiển thị (4 ký tự đầu rồi …); sao chép luôn dùng [url] đủ mã.
  String get shortCode => '${code.substring(0, 4)}…';

  String url(String host) => 'https://$host/${isPublic ? 'p' : 'n'}/$code';
  String display(String host) => '$host/${isPublic ? 'p' : 'n'}/';
}

/// Lý do không chia sẻ được ghi chú.
enum ShareBlock { trash, noAccess }

/// Trạng thái chia sẻ của một ghi chú. [member] null = chưa có liên kết; [public] null = công khai đang tắt.
class ShareState {
  const ShareState({this.member, this.public, this.blocked});
  final ShareLink? member, public;
  final ShareBlock? blocked;

  ShareState copyWith({ShareLink? member, ShareLink? public, bool clearPublic = false}) =>
      ShareState(member: member ?? this.member, public: clearPublic ? null : (public ?? this.public), blocked: blocked);
}
