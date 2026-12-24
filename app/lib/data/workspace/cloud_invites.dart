import '../../core/models/workspace_role.dart';
import '../firebase/doc_store.dart';
import '../models/invite.dart';
import '../repositories/share_link_gateway.dart';
import '../repositories/workspace_repository.dart';
import '../share/share_links.dart';
import 'functions_gateway.dart';

/// Mã người dùng dán vào (mã trần hoặc liên kết `/join/<mã>`) → mã mời.
String inviteCodeFrom(String pasted) => throw UnimplementedError();

/// Lời mời của một không gian chung trên máy chủ.
class CloudShareLinkGateway implements ShareLinkGateway {
  CloudShareLinkGateway({required this.store, required this.functions, required this.wid, required this.now});
  final DocStore store;
  final FunctionsGateway functions;
  final String wid;
  final DateTime Function() now;

  @override
  Future<IssuedLink> issue({required LinkKind kind, required String targetId, WorkspaceRole? role, Duration? ttl, int? maxUses, DateTime? occurrenceUtc}) => throw UnimplementedError();
  @override
  Future<bool> revoke(String id) => throw UnimplementedError();
  @override
  Future<List<LinkRecord>> list({LinkKind? kind, String? targetId}) => throw UnimplementedError();
  @override
  Future<LinkResolution> resolve(String token) => throw UnimplementedError();
}

/// Xem và nhận lời mời thật.
class CloudInviteRepository implements WorkspaceRepository {
  CloudInviteRepository({required this.local, required this.functions, required this.onJoined});
  final WorkspaceRepository local;
  final FunctionsGateway functions;
  final Future<void> Function() onJoined;

  @override
  Future<Invite> loadInvite(String token, {required bool signedIn}) => throw UnimplementedError();
  @override
  Future<void> acceptInvite(String token) => throw UnimplementedError();
  @override
  Future<void> createWorkspace({required String name, required int colorIndex, required String icon}) => throw UnimplementedError();
}
