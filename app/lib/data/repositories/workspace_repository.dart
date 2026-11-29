import '../models/invite.dart';

/// Giao diện truy cập dữ liệu không gian làm việc.
abstract class WorkspaceRepository {
  Future<Invite> loadInvite(String token, {required bool signedIn});
  Future<void> acceptInvite(String token);
  Future<void> createWorkspace({required String name, required int colorIndex, required String icon});
}
