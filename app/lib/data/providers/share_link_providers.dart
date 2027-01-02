import '../export/share_plus_port.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/workspace_role.dart';
import '../../core/state/app_state.dart';
import '../fake/fake_share_link_gateway.dart';
import '../repositories/share_link_gateway.dart';
import '../local/local_workspace_store.dart' show localWorkspaceId;
import '../share/share_links.dart';
import '../workspace/cloud_invites.dart';
import 'silent_reload.dart' show stayAlive;
import 'cloud_workspace_providers.dart';
import 'sync_providers.dart' show docStoreProvider;
import 'workspace_admin_providers.dart' show currentWorkspaceIdProvider;
import 'reminder_providers.dart' show releaseModeProvider;
import 'share_providers.dart';

export '../share/share_links.dart' show ShareLinkError, ShareLinkException;

/// Cổng liên kết: null (ẩn chia sẻ) khi flavor không có tên miền (prod chưa có) hoặc release chưa nối bản thật (TODO(chờ chủ dự án): nối máy chủ).
final shareLinkGatewayProvider = Provider<ShareLinkGateway?>((ref) {
  if (!ref.watch(shareAvailableProvider) || ref.watch(releaseModeProvider)) return null;
  return FakeShareLinkGateway();
});

/// Cổng của LỜI MỜI cho không gian đang mở.
final inviteLinkGatewayProvider = Provider<ShareLinkGateway?>((ref) {
  if (ref.watch(cloudAdminUidProvider) == null) return ref.watch(shareLinkGatewayProvider);
  final wid = ref.watch(currentWorkspaceIdProvider);
  if (wid == localWorkspaceId) return null; // không gian cá nhân không mời ai
  return CloudShareLinkGateway(store: ref.watch(docStoreProvider)!, functions: ref.watch(functionsGatewayProvider)!, wid: wid, now: ref.watch(clockProvider));
});

/// Mời bằng mã để sao chép (chưa có tên miền cho liên kết).
final inviteUsesCodeProvider = Provider<bool>((ref) => ref.watch(cloudAdminUidProvider) != null);

/// Cổng gửi ra bảng chia sẻ của hệ điều hành: bản phát hành dùng `share_plus`, debug/test dùng cổng giả; null thì chỉ có nút Sao chép.
final sharePortProvider = Provider<SharePort?>((ref) => ref.watch(releaseModeProvider) ? SharePlusPort() : FakeSharePort());

/// Liên kết mời của không gian đang mở: tạo (Chủ sở hữu/Quản trị viên, cần mạng, lời nhắn không nêu tên không gian), thu hồi, liệt kê.
/// Token gốc chỉ trả về MỘT LẦN lúc tạo; danh sách chỉ có bản ghi (không có token).
class InviteLinksNotifier extends AsyncNotifier<List<LinkRecord>> {
  String get _ws => 'workspace';

  @override
  Future<List<LinkRecord>> build() async {
    final g = ref.watch(inviteLinkGatewayProvider);
    if (g == null) throw const ShareLinkException(ShareLinkError.unavailable);
    return g.list(kind: LinkKind.invite, targetId: _ws);
  }

  Future<IssuedLink> create({required WorkspaceRole role, required LinkTtl ttl, int? maxUses, String message = ''}) => stayAlive(ref, () => _create(role: role, ttl: ttl, maxUses: maxUses, message: message));

  Future<IssuedLink> _create({required WorkspaceRole role, required LinkTtl ttl, int? maxUses, String message = ''}) async {
    final g = ref.read(inviteLinkGatewayProvider);
    if (g == null) throw const ShareLinkException(ShareLinkError.unavailable);
    if (!ref.read(currentRoleProvider).canAdmin) throw const ShareLinkException(ShareLinkError.forbidden);
    if (ref.read(offlineProvider)) throw const ShareLinkException(ShareLinkError.needsNetwork);
    if (messageLeaksWorkspace(message, ref.read(currentWorkspaceNameProvider))) throw const ShareLinkException(ShareLinkError.messageLeaks);
    await future;
    final IssuedLink issued;
    try {
      issued = await g.issue(kind: LinkKind.invite, targetId: _ws, role: role, ttl: ttl.duration, maxUses: maxUses);
    } on ShareLinkException {
      rethrow;
    } on ArgumentError {
      throw const ShareLinkException(ShareLinkError.forbidden);
    } catch (_) {
      throw const ShareLinkException(ShareLinkError.failed);
    }
    state = AsyncData([...(state.asData?.value ?? const []), issued.record]);
    return issued;
  }

  Future<void> revoke(String id) => stayAlive(ref, () => _revoke(id));

  Future<void> _revoke(String id) async {
    final g = ref.read(inviteLinkGatewayProvider);
    if (g == null) throw const ShareLinkException(ShareLinkError.unavailable);
    if (!ref.read(currentRoleProvider).canAdmin) throw const ShareLinkException(ShareLinkError.forbidden);
    if (ref.read(offlineProvider)) throw const ShareLinkException(ShareLinkError.needsNetwork);
    try {
      await g.revoke(id);
    } on ShareLinkException {
      rethrow;
    } catch (_) {
      throw const ShareLinkException(ShareLinkError.failed);
    }
    state = AsyncData([for (final r in await g.list(kind: LinkKind.invite, targetId: _ws)) r]);
  }
}

final inviteLinksProvider = AsyncNotifierProvider.autoDispose<InviteLinksNotifier, List<LinkRecord>>(InviteLinksNotifier.new, retry: (_, _) => null);

/// Mở liên kết (SCR-LINK-OPEN): tra cứu trạng thái của token; null cổng thì "chưa khả dụng".
final linkResolutionProvider = FutureProvider.autoDispose.family<LinkResolution, String>(retry: (_, _) => null, (ref, token) async {
  final g = ref.watch(shareLinkGatewayProvider);
  if (g == null) throw const ShareLinkException(ShareLinkError.unavailable);
  try {
    return await g.resolve(token);
  } catch (_) {
    throw const ShareLinkException(ShareLinkError.failed);
  }
});
