import '../models/share_link.dart';

/// Liên kết chia sẻ ghi chú. M4: bản thật gọi Cloud Function (mã ngẫu nhiên đủ dài, lưu băm, thu hồi tức thì).
/// Quyền bật liên kết công khai (chủ/quản trị viên) và "người xem được ghi chú mới chia sẻ được" PHẢI do Security Rules/Function thực thi.
/// Trạng thái của một mã liên kết khi có người mở.
enum ShareResolve { active, revoked, notFound }

abstract class ShareRepository {
  /// Trạng thái hiện tại; [ShareState.blocked] khi ghi chú trong thùng rác hoặc người gọi không xem được.
  Future<ShareState> load(String noteId);

  /// Tạo (hoặc trả về) liên kết thành viên. Cần mạng.
  Future<ShareLink> createMemberLink(String noteId);

  /// Bật liên kết công khai (trả liên kết mới) hoặc tắt (thu hồi, liên kết ngừng dùng ngay).
  Future<ShareLink> enablePublic(String noteId);
  Future<void> disablePublic(String noteId);

  /// Mã này còn dùng được, đã bị thu hồi, hay không tồn tại.
  Future<ShareResolve> resolve(String code);
}

class ShareException implements Exception {
  const ShareException(this.message);
  final String message;
  @override
  String toString() => message;
}
