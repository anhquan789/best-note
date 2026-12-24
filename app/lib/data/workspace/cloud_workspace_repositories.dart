import '../../core/models/workspace_role.dart';
import '../errors/err_code.dart';
import '../firebase/doc_store.dart';
import '../models/member.dart';
import '../repositories/members_repository.dart';
import '../repositories/workspace_admin_repository.dart';
import 'danger_policy.dart';
import 'functions_gateway.dart';
import 'workspace_policy.dart';

WorkspaceAdminError adminErrorOf(FunctionsFailure f) => throw UnimplementedError();
ErrCode memberErrorOf(FunctionsFailure f, {required ErrCode denied, required ErrCode fallback}) => throw UnimplementedError();

/// Tạo không gian chung (chỉ kho trên máy chủ làm được).
abstract class SharedWorkspaceCreator {
  Future<String> create(String name);
}

class CloudWorkspaceAdminRepository implements WorkspaceAdminRepository, SharedWorkspaceCreator {
  CloudWorkspaceAdminRepository({required this.local, required this.store, required this.functions, required this.uid, required this.wipe, required this.now});
  final WorkspaceAdminRepository local;
  final DocStore store;
  final FunctionsGateway functions;
  final String uid;
  final Future<void> Function(String wid) wipe;
  final DateTime Function() now;

  @override
  Future<List<WorkspaceSummary>> loadAll() => throw UnimplementedError();
  @override
  Future<String> create(String name) => throw UnimplementedError();
  @override
  Future<void> updateInfo(String id, {required String name, required int colorIndex}) => throw UnimplementedError();
  @override
  Future<void> transferOwnership(String id, String toMemberId) => throw UnimplementedError();
  @override
  Future<void> leave(String id, {required bool wipeLocal}) => throw UnimplementedError();
  @override
  Future<DeletionPlan> scheduleDelete(String id, {required String typedName}) => throw UnimplementedError();
  @override
  Future<void> undoDelete(String id) => throw UnimplementedError();
}

class CloudMembersRepository implements MembersRepository {
  CloudMembersRepository({required this.store, required this.functions, required this.wid, required this.local});
  final DocStore store;
  final FunctionsGateway functions;
  final String wid;
  final MembersRepository local;

  @override
  Future<List<Member>> load() => throw UnimplementedError();
  @override
  Future<List<PendingInvite>> loadPending() => throw UnimplementedError();
  @override
  Future<void> setRole(String id, {required WorkspaceRole expected, required WorkspaceRole to}) => throw UnimplementedError();
  @override
  Future<void> setDisplayName(String id, String name) => throw UnimplementedError();
  @override
  Future<void> remove(String id) => throw UnimplementedError();
}
