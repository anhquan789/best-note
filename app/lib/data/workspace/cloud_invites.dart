import '../../core/models/workspace_role.dart';
import '../../core/utils/sha256.dart';
import '../errors/err_code.dart';
import '../firebase/doc_store.dart';
import '../models/invite.dart';
import '../repositories/share_link_gateway.dart';
import '../repositories/workspace_repository.dart';
import '../share/share_links.dart';
import 'functions_gateway.dart';

/// Mã người dùng dán vào (mã trần hoặc liên kết `/join/<mã>`) → mã mời.
String inviteCodeFrom(String pasted) {
  final text = pasted.trim();
  final i = text.lastIndexOf('/join/');
  return i < 0 ? text : text.substring(i + '/join/'.length);
}

/// Lời mời của một không gian chung trên máy chủ: tạo/thu hồi qua Functions, danh sách đọc từ `invites/` (chỉ chủ sở hữu/quản trị viên, chỉ có băm).
/// Mã gốc chỉ trả về MỘT LẦN lúc tạo.
class CloudShareLinkGateway implements ShareLinkGateway {
  CloudShareLinkGateway({required this.store, required this.functions, required this.wid, required this.now});
  final DocStore store;
  final FunctionsGateway functions;
  final String wid;
  final DateTime Function() now;

  Future<Map<String, Object?>> _call(String function, Map<String, Object?> data) async {
    try {
      return await functions.call(function, data);
    } on FunctionsFailure catch (f) {
      throw ShareLinkException(switch (f.code) {
        'permission-denied' || 'unauthenticated' => ShareLinkError.forbidden,
        'unavailable' || 'deadline-exceeded' => ShareLinkError.needsNetwork,
        'resource-exhausted' => ShareLinkError.limitReached,
        'failed-precondition' when f.message == 'pendingDeletion' => ShareLinkError.pendingDeletion,
        _ => ShareLinkError.failed,
      });
    }
  }

  @override
  Future<IssuedLink> issue({required LinkKind kind, required String targetId, WorkspaceRole? role, Duration? ttl, int? maxUses, DateTime? occurrenceUtc}) async {
    if (kind != LinkKind.invite || role == null) throw const ShareLinkException(ShareLinkError.unavailable);
    final res = await _call('createInvite', {'workspaceId': wid, 'role': role.name, 'expiresInDays': ?ttl?.inDays, 'maxUses': ?maxUses});
    final token = '${res['token']}';
    final expires = res['expiresAt'];
    return IssuedLink(
      token,
      LinkRecord(
        id: '${res['inviteId']}',
        kind: kind,
        targetId: targetId,
        tokenHash: sha256Hex(token.substring(token.indexOf('.') + 1)),
        role: role,
        createdAtUtc: now().toUtc(),
        expiresAtUtc: expires is int ? DateTime.fromMillisecondsSinceEpoch(expires, isUtc: true) : null,
        maxUses: maxUses,
      ),
    );
  }

  @override
  Future<bool> revoke(String id) async {
    await _call('revokeInvite', {'workspaceId': wid, 'inviteId': id});
    return true;
  }

  @override
  Future<List<LinkRecord>> list({LinkKind? kind, String? targetId}) async {
    final List<DocSnap> docs;
    try {
      docs = await store.list('workspaces/$wid/invites', limit: 200);
    } on DocUnavailable {
      throw const ShareLinkException(ShareLinkError.needsNetwork);
    } on DocPermissionDenied {
      throw const ShareLinkException(ShareLinkError.forbidden);
    }
    DateTime? time(Object? v) => v is DateTime ? v.toUtc() : null;
    final out = [
      for (final d in docs)
        LinkRecord(
          id: d.id,
          kind: LinkKind.invite,
          targetId: targetId ?? wid,
          tokenHash: '${d.data['tokenHash'] ?? ''}'.padRight(4, '·'),
          role: WorkspaceRole.values.asNameMap()[d.data['role']],
          createdAtUtc: time(d.data['createdAt']) ?? DateTime.utc(1970),
          expiresAtUtc: time(d.data['expiresAt']),
          revokedAtUtc: time(d.data['revokedAt']),
          maxUses: d.data['maxUses'] is int ? d.data['maxUses']! as int : null,
          uses: d.data['uses'] is int ? d.data['uses']! as int : 0,
        ),
    ];
    return out..sort((a, b) => b.createdAtUtc.compareTo(a.createdAtUtc));
  }

  /// Xem lời mời đi qua [CloudInviteRepository]; liên kết sự kiện/ghi chú chưa có bản thật.
  @override
  Future<LinkResolution> resolve(String token) async => throw const ShareLinkException(ShareLinkError.unavailable);
}

/// Xem và nhận lời mời thật (`previewInvite`, `acceptInvite`). Sai, hết hạn, thu hồi, hết lượt cho CÙNG một kết quả; thông báo không bao giờ chứa mã.
class CloudInviteRepository implements WorkspaceRepository {
  CloudInviteRepository({required this.local, required this.functions, required this.onJoined, this.onAccepted});

  /// Mã không gian vừa nhận lời mời (để mở đúng nơi đó).
  final void Function(String workspaceId)? onAccepted;
  final WorkspaceRepository local;
  final FunctionsGateway functions;

  /// Kéo không gian vừa tham gia về máy.
  final Future<void> Function() onJoined;

  static const _blank = Invite(status: InviteStatus.needLogin, workspaceName: '', inviterName: '', memberCount: 0, sentTo: '', currentEmail: '');

  WorkspaceException _error(FunctionsFailure f) => WorkspaceException(switch (f.code) {
        'not-found' => ErrCode.inviteInvalid.msg,
        'resource-exhausted' => ErrCode.inviteJoinBlocked.msg,
        'unavailable' || 'deadline-exceeded' => ErrCode.serverUnreachable.msg,
        _ => ErrCode.actionFailed.msg,
      });

  @override
  Future<Invite> loadInvite(String token, {required bool signedIn}) async {
    if (!signedIn) return _blank;
    try {
      final res = await functions.call('previewInvite', {'token': token});
      return Invite(
        status: InviteStatus.valid,
        workspaceName: '${res['workspaceName'] ?? ''}',
        role: WorkspaceRole.values.asNameMap()[res['role']] ?? WorkspaceRole.viewer,
        inviterName: '',
        memberCount: 0,
        sentTo: '',
        currentEmail: '',
      );
    } on FunctionsFailure catch (f) {
      if (f.code == 'unauthenticated') return _blank;
      if (f.code == 'not-found') {
        return const Invite(status: InviteStatus.notFound, workspaceName: '', inviterName: '', memberCount: 0, sentTo: '', currentEmail: '');
      }
      throw _error(f);
    }
  }

  @override
  Future<void> acceptInvite(String token) async {
    final Map<String, Object?> res;
    try {
      res = await functions.call('acceptInvite', {'token': token});
    } on FunctionsFailure catch (f) {
      throw _error(f);
    }
    final wid = res['workspaceId'];
    if (wid is String) onAccepted?.call(wid);
    await onJoined();
  }

  @override
  Future<void> createWorkspace({required String name, required int colorIndex, required String icon}) => local.createWorkspace(name: name, colorIndex: colorIndex, icon: icon);
}
