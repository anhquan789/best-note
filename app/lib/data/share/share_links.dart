// Liên kết chia sẻ (Gói WP-14 lát 1): token, băm, hạn/lượt dùng/thu hồi, phân tích liên kết, thẻ xem trước. Logic thuần.
import 'dart:math';

import '../../core/models/workspace_role.dart';
import '../../core/utils/secure_code.dart';
import '../../core/utils/sha256.dart';
import '../../core/utils/text_fold.dart';

enum LinkKind { invite, event, note }

enum LinkStatus { valid, expired, revoked, exhausted, notFound }

enum ShareLinkError { unavailable, forbidden, needsNetwork, messageLeaks, failed, limitReached, pendingDeletion }

class ShareLinkException implements Exception {
  const ShareLinkException(this.error);
  final ShareLinkError error;
  @override
  String toString() => 'ShareLinkException($error)';
}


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

  LinkRecord copyWith({int? uses, DateTime? revokedAtUtc}) => LinkRecord(id: id, kind: kind, targetId: targetId, tokenHash: tokenHash, role: role, createdAtUtc: createdAtUtc, expiresAtUtc: expiresAtUtc, maxUses: maxUses, uses: uses ?? this.uses, revokedAtUtc: revokedAtUtc ?? this.revokedAtUtc, occurrenceUtc: occurrenceUtc);
}

class IssuedLink {
  const IssuedLink(this.token, this.record);
  final String token;
  final LinkRecord record;
}

/// Băm SHA-256 (hex) của token: máy chủ/kho chỉ lưu băm, không bao giờ lưu token gốc.
String hashLinkToken(String token) => sha256Hex(token);

/// Trạng thái tại [nowUtc]. Thứ tự ưu tiên: thu hồi > hết hạn > hết lượt (hạn đúng bằng [nowUtc] là đã hết).
LinkStatus statusOf(LinkRecord r, DateTime nowUtc) {
  if (r.revokedAtUtc != null) return LinkStatus.revoked;
  final exp = r.expiresAtUtc;
  if (exp != null && !nowUtc.isBefore(exp)) return LinkStatus.expired;
  final max = r.maxUses;
  if (max != null && r.uses >= max) return LinkStatus.exhausted;
  return LinkStatus.valid;
}

final _tokenShape = RegExp('^[0-9A-Za-z]{$secureCodeLength,}\$');

/// Kho liên kết trong bộ nhớ (bản giả của máy chủ): chỉ giữ băm, tra cứu bằng băm của token người dùng đưa vào.
class LinkVault {
  final _byHash = <String, LinkRecord>{};
  var _seq = 0;

  IssuedLink issue({required LinkKind kind, required String targetId, WorkspaceRole? role, required DateTime nowUtc, Duration? ttl, int? maxUses, DateTime? occurrenceUtc, Random? random}) {
    if (kind == LinkKind.invite) {
      if (role == null || !inviteLinkRoles.contains(role)) throw ArgumentError.value(role, 'role', 'Lời mời chỉ cấp xem, bình luận hoặc chỉnh sửa');
    } else if (role != null) {
      throw ArgumentError.value(role, 'role', 'Chỉ lời mời mới có vai trò');
    }
    if (ttl != null && ttl <= Duration.zero) throw ArgumentError.value(ttl, 'ttl', 'Hạn dùng phải dương');
    if (maxUses != null && maxUses < 0) throw ArgumentError.value(maxUses, 'maxUses', 'Số lượt không âm');
    final token = newSecureCode(random: random);
    final record = LinkRecord(
      id: 'lnk${++_seq}',
      kind: kind,
      targetId: targetId,
      tokenHash: hashLinkToken(token),
      role: role,
      createdAtUtc: nowUtc.toUtc(),
      expiresAtUtc: ttl == null ? null : nowUtc.toUtc().add(ttl),
      maxUses: maxUses,
      occurrenceUtc: occurrenceUtc?.toUtc(),
    );
    _byHash[record.tokenHash] = record;
    return IssuedLink(token, record);
  }

  LinkRecord? lookup(String token) => _tokenShape.hasMatch(token) ? _byHash[hashLinkToken(token)] : null;

  /// Dùng liên kết: mỗi lần hợp lệ tăng số lượt; trạng thái khác thì không đổi gì.
  ({LinkStatus status, LinkRecord? record}) redeem(String token, DateTime nowUtc) {
    final r = lookup(token);
    if (r == null) return (status: LinkStatus.notFound, record: null);
    final st = statusOf(r, nowUtc);
    if (st != LinkStatus.valid) return (status: st, record: r);
    final next = r.copyWith(uses: r.uses + 1);
    _byHash[r.tokenHash] = next;
    return (status: LinkStatus.valid, record: next);
  }

  /// Thu hồi theo mã bản ghi; true nếu vừa thu hồi, false nếu không có hoặc đã thu hồi từ trước.
  bool revoke(String id, DateTime nowUtc) {
    final r = _byHash.values.where((x) => x.id == id).firstOrNull;
    if (r == null || r.revokedAtUtc != null) return false;
    _byHash[r.tokenHash] = r.copyWith(revokedAtUtc: nowUtc.toUtc());
    return true;
  }

  List<LinkRecord> list({LinkKind? kind, String? targetId}) => [
        for (final r in _byHash.values)
          if ((kind == null || r.kind == kind) && (targetId == null || r.targetId == targetId)) r,
      ];

  /// Mọi chuỗi đang lưu (chỉ để test chứng minh không có token gốc).
  Iterable<String> get storedStrings => [for (final r in _byHash.values) ...[r.id, r.targetId, r.tokenHash, r.kind.name, r.role?.name ?? '']];
}

class LinkTarget {
  const LinkTarget(this.kind, this.code);
  final LinkKind kind;
  final String code;
}

const _prefix = {LinkKind.invite: 'i', LinkKind.event: 'e', LinkKind.note: 'n'};
final _codeShape = RegExp('^[A-Za-z0-9_-]{$secureCodeLength,}\$');

/// Nhận liên kết https đúng tên miền [host] dạng `/i/<mã>`, `/e/<mã>`, `/n/<mã>`; mọi thứ khác (http, tên miền lạ, mã ngắn, đường dẫn thừa) là null.
LinkTarget? parseShareLink(String url, {required String host}) {
  final u = Uri.tryParse(url.trim());
  if (u == null || u.scheme != 'https' || u.host.toLowerCase() != host.toLowerCase()) return null;
  final seg = [...u.pathSegments];
  if (seg.isNotEmpty && seg.last.isEmpty) seg.removeLast();
  if (seg.length != 2 || !_codeShape.hasMatch(seg[1])) return null;
  for (final e in _prefix.entries) {
    if (e.value == seg[0]) return LinkTarget(e.key, seg[1]);
  }
  return null;
}

String linkUrl(LinkKind kind, String host, String token) => 'https://$host/${_prefix[kind]}/$token';

/// Thẻ xem trước trong chat (Zalo/LINE): như nhau cho mọi loại liên kết, không mang tiêu đề/giờ/địa điểm/tên không gian.
({String title, String domain}) chatPreview(String host) => (title: 'Team Calendar Notes', domain: host);

/// Lời nhắn kèm có nêu tên không gian không (không phân biệt hoa thường và dấu): nếu có thì không cho gửi vì thẻ xem trước có thể lộ.
bool messageLeaksWorkspace(String message, String workspaceName) {
  final name = foldText(workspaceName.trim()).text;
  if (name.isEmpty) return false;
  return foldText(message).text.contains(name);
}
