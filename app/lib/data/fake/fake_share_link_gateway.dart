import 'dart:ui' show Rect;
import '../../core/models/workspace_role.dart';
import '../repositories/share_link_gateway.dart';
import '../share/share_links.dart';

/// Bản giả dùng [LinkVault] (chỉ lưu băm). Chỉ debug và test.
class FakeShareLinkGateway implements ShareLinkGateway {
  FakeShareLinkGateway({LinkVault? vault, DateTime Function()? now}) : vault = vault ?? LinkVault(), _now = now ?? DateTime.now;
  final LinkVault vault;
  final DateTime Function() _now;

  @override
  Future<IssuedLink> issue({required LinkKind kind, required String targetId, WorkspaceRole? role, Duration? ttl, int? maxUses, DateTime? occurrenceUtc}) async {
    await Future<void>.delayed(const Duration(milliseconds: 150));
    return vault.issue(kind: kind, targetId: targetId, role: role, nowUtc: _now().toUtc(), ttl: ttl, maxUses: maxUses, occurrenceUtc: occurrenceUtc);
  }

  @override
  Future<bool> revoke(String id) async {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    return vault.revoke(id, _now().toUtc());
  }

  @override
  Future<List<LinkRecord>> list({LinkKind? kind, String? targetId}) async => vault.list(kind: kind, targetId: targetId);

  @override
  Future<LinkResolution> resolve(String token) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    final r = vault.lookup(token);
    if (r == null) return const LinkResolution(LinkStatus.notFound);
    return LinkResolution(statusOf(r, _now().toUtc()), kind: r.kind, targetId: r.targetId, role: r.role, occurrenceUtc: r.occurrenceUtc);
  }
}

/// Cổng gửi giả: ghi lại nội dung đã gửi.
class FakeSharePort implements SharePort {
  final sent = <String>[];
  final origins = <Rect?>[];
  @override
  Future<bool> shareText(String text, {Rect? origin}) async {
    sent.add(text);
    origins.add(origin);
    return true;
  }
}
