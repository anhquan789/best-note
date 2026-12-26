import '../firebase/doc_store.dart';
import '../repositories/workspace_admin_repository.dart';
import '../firebase/firestore_remote_gateway.dart' show isPersonalCloudId;
import 'cloud_workspace_repositories.dart' show adminErrorOf;
import 'functions_gateway.dart';

/// Rời mọi không gian chung NGAY TRƯỚC khi xóa tài khoản (Q187). Chỉ gọi Function khi thật sự có không gian chung trong `memberships`:
/// không gian chung chỉ Functions tạo ra được, nên không có thì không cần gọi (và xóa tài khoản không phụ thuộc Functions đã deploy hay chưa).
/// Mất mạng ném [DocUnavailable]; Function từ chối ném [WorkspaceAdminException].
Future<void> leaveSharedWorkspaces({required DocStore store, required FunctionsGateway functions, required String uid}) async {
  final List<DocSnap> memberships;
  try {
    memberships = await store.list('users/$uid/memberships', limit: 500);
  } on DocPermissionDenied {
    return; // Rules R3 chưa deploy: chưa thể có không gian chung.
  }
  if (memberships.every((m) => isPersonalCloudId(m.id))) return;
  try {
    await functions.call('leaveAllWorkspaces', const {});
  } on FunctionsFailure catch (f) {
    throw WorkspaceAdminException(adminErrorOf(f));
  }
}
