import 'dart:ui' show Rect;

import '../../core/models/workspace_role.dart';
import '../share/share_links.dart';

/// Kết quả mở một liên kết (không tiêu thụ lượt dùng; việc vào không gian/mở sự kiện thật mới tiêu thụ).
class LinkResolution {
  const LinkResolution(this.status, {this.kind, this.targetId, this.role, this.occurrenceUtc});
  final LinkStatus status;
  final LinkKind? kind;
  final String? targetId;
  final WorkspaceRole? role;
  final DateTime? occurrenceUtc;
}

/// Cổng tạo/thu hồi/mở liên kết. M4: bản thật gọi Cloud Function (token ngẫu nhiên ≥128 bit, chỉ lưu băm, thu hồi tức thì).
/// Quyền tạo (lời mời: Chủ sở hữu/Quản trị viên) và quyền mở sự kiện (phải là thành viên) PHẢI do Security Rules/Function thực thi.
abstract class ShareLinkGateway {
  Future<IssuedLink> issue({required LinkKind kind, required String targetId, WorkspaceRole? role, Duration? ttl, int? maxUses, DateTime? occurrenceUtc});
  Future<bool> revoke(String id);
  Future<List<LinkRecord>> list({LinkKind? kind, String? targetId});
  Future<LinkResolution> resolve(String token);
}

/// Cổng gửi ra ngoài app (bảng chia sẻ của hệ điều hành: Zalo, LINE…).
abstract class SharePort {
  /// [origin]: vị trí nút bấm (iPad neo popover). Trả true chỉ khi người dùng đã chọn nơi nhận; đóng bảng chia sẻ (hay nền tảng không cho biết)
  /// trả false và không phải lỗi; lỗi nền tảng thì ném.
  Future<bool> shareText(String text, {Rect? origin});
}
