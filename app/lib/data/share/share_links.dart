// Liên kết chia sẻ (Gói WP-14 lát 1): token, băm, hạn/lượt dùng/thu hồi, phân tích liên kết, thẻ xem trước. Chưa cài đặt.
import 'dart:math';

import '../../core/models/workspace_role.dart';

enum LinkKind { invite, event, note }

enum LinkStatus { valid, expired, revoked, exhausted, notFound }

/// Hạn dùng chọn được ở màn mời.
enum LinkTtl {
  day(Duration(hours: 24)),
  week(Duration(days: 7)),
  month(Duration(days: 30));

  const LinkTtl(this.duration);
  final Duration duration;
}

/// Vai trò cấp được qua liên kết: không bao giờ Quản trị viên hay Chủ sở hữu (liên kết có thể bị chuyển tiếp).
const inviteLinkRoles = <WorkspaceRole>[WorkspaceRole.viewer, WorkspaceRole.commenter, WorkspaceRole.editor];

class LinkRecord {
  const LinkRecord({required this.id, required this.kind, required this.targetId, required this.tokenHash, this.role, required this.createdAtUtc, this.expiresAtUtc, this.maxUses, this.uses = 0, this.revokedAtUtc, this.occurrenceUtc});
  final String id, targetId, tokenHash;
  final LinkKind kind;
  final WorkspaceRole? role;
  final DateTime createdAtUtc;
  final DateTime? expiresAtUtc, revokedAtUtc, occurrenceUtc;
  final int? maxUses;
  final int uses;
}

class IssuedLink {
  const IssuedLink(this.token, this.record);
  final String token;
  final LinkRecord record;
}

String hashLinkToken(String token) => throw UnimplementedError();

LinkStatus statusOf(LinkRecord r, DateTime nowUtc) => throw UnimplementedError();

class LinkVault {
  IssuedLink issue({required LinkKind kind, required String targetId, WorkspaceRole? role, required DateTime nowUtc, Duration? ttl, int? maxUses, DateTime? occurrenceUtc, Random? random}) => throw UnimplementedError();
  LinkRecord? lookup(String token) => throw UnimplementedError();
  ({LinkStatus status, LinkRecord? record}) redeem(String token, DateTime nowUtc) => throw UnimplementedError();
  bool revoke(String id, DateTime nowUtc) => throw UnimplementedError();
  List<LinkRecord> list({LinkKind? kind, String? targetId}) => throw UnimplementedError();

  /// Mọi chuỗi đang lưu (chỉ để test chứng minh không có token gốc).
  Iterable<String> get storedStrings => throw UnimplementedError();
}

class LinkTarget {
  const LinkTarget(this.kind, this.code);
  final LinkKind kind;
  final String code;
}

LinkTarget? parseShareLink(String url, {required String host}) => throw UnimplementedError();
String linkUrl(LinkKind kind, String host, String token) => throw UnimplementedError();

/// Thẻ xem trước trong chat (Zalo/LINE): như nhau cho mọi loại liên kết, không mang tiêu đề/giờ/địa điểm/tên không gian.
({String title, String domain}) chatPreview(String host) => throw UnimplementedError();

/// Lời nhắn kèm có nêu tên không gian không (không phân biệt hoa thường và dấu): nếu có thì không cho gửi vì thẻ xem trước có thể lộ.
bool messageLeaksWorkspace(String message, String workspaceName) => throw UnimplementedError();
