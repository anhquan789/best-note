/// Liên kết chia sẻ một ghi chú: chỉ là tên miền của app + mã ngẫu nhiên, KHÔNG chứa tiêu đề hay nội dung.
class ShareLink {
  const ShareLink({required this.code, required this.isPublic});
  final String code;

  /// true = liên kết công khai (/p/…, ai có liên kết cũng xem được, chỉ đọc); false = liên kết thành viên (/n/…, mở theo vai trò của từng người).
  final bool isPublic;

  /// Dạng rút gọn để hiển thị (khung khai báo, bước ĐỎ).
  String get shortCode => code;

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
