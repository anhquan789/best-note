import '../../core/models/workspace_role.dart';
import '../db/app_database.dart';
import '../models/member.dart';
import '../repositories/members_repository.dart';

class DriftMembersRepository implements MembersRepository {
  DriftMembersRepository(this.db);
  final AppDatabase db;

  @override
  Future<List<Member>> load() => throw UnimplementedError();
  @override
  Future<List<PendingInvite>> loadPending() => throw UnimplementedError();
  @override
  Future<void> setRole(String id, {required WorkspaceRole expected, required WorkspaceRole to}) => throw UnimplementedError();
}
