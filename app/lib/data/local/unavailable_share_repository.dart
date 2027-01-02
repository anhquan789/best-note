import '../errors/err_code.dart';
import '../models/share_link.dart';
import '../repositories/share_repository.dart';

/// Chia sẻ cho bản release khi chưa có máy chủ (R0): mọi thao tác báo "chưa khả dụng" có lý do, không giả làm đã tạo liên kết.
/// Mã liên kết nào cũng "không tìm thấy" (không có gì được chia sẻ).
class UnavailableShareRepository implements ShareRepository {
  Never _no() => throw ShareException(ErrCode.featureUnavailable.msg);

  @override
  Future<ShareState> load(String noteId) async => _no();

  @override
  Future<ShareLink> createMemberLink(String noteId) async => _no();

  @override
  Future<ShareLink> enablePublic(String noteId) async => _no();

  @override
  Future<void> disablePublic(String noteId) async => _no();

  @override
  Future<ShareResolve> resolve(String code) async => ShareResolve.notFound;
}
