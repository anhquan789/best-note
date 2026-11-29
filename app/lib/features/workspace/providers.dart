import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/router/guards.dart';

/// Vai trò trong không gian làm việc (docs/ARCHITECTURE.md mục 4).
enum WorkspaceRole { owner, admin, editor, commenter, viewer }

extension WorkspaceRoleText on WorkspaceRole {
  String get label => switch (this) {
        WorkspaceRole.owner => 'Chủ sở hữu',
        WorkspaceRole.admin => 'Quản trị viên',
        WorkspaceRole.editor => 'Người chỉnh sửa',
        WorkspaceRole.commenter => 'Người bình luận',
        WorkspaceRole.viewer => 'Người xem',
      };

  String get description => switch (this) {
        WorkspaceRole.owner => 'Quản lý mọi thứ: thành viên, gói, xóa không gian làm việc, chuyển quyền.',
        WorkspaceRole.admin => 'Quản lý thành viên và cài đặt chung; không xóa được không gian làm việc.',
        WorkspaceRole.editor => 'Tạo, sửa, xóa ghi chú, sự kiện và công việc.',
        WorkspaceRole.commenter => 'Đọc mọi thứ và bình luận; không sửa nội dung.',
        WorkspaceRole.viewer => 'Chỉ đọc.',
      };

  /// (được làm, không được làm) — hiện trong thẻ lời mời.
  (List<String>, List<String>) get abilities => switch (this) {
        WorkspaceRole.commenter => (['Đọc mọi thứ và bình luận'], ['Sửa nội dung']),
        WorkspaceRole.viewer => (['Đọc ghi chú và lịch'], ['Bình luận hoặc sửa']),
        _ => (['Xem và sửa mọi ghi chú', 'Tạo sự kiện lịch, giao việc'], ['Mời hay xóa thành viên']),
      };
}

enum InviteStatus { valid, needLogin, expired, revoked, alreadyMember, wrongAccount, notFound }

class Invite {
  const Invite({
    required this.status,
    this.workspaceName = 'Studio Hoa Mai',
    this.colorIndex = 0,
    this.inviterName = 'Linh Trần',
    this.role = WorkspaceRole.editor,
    this.memberCount = 6,
    this.sentTo = 'yamada@example.com',
    this.currentEmail = 'quan@example.com',
  });
  final InviteStatus status;
  final String workspaceName, inviterName, sentTo, currentEmail;
  final int colorIndex, memberCount;
  final WorkspaceRole role;
}

class WorkspaceException implements Exception {
  const WorkspaceException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Giao diện truy cập dữ liệu không gian làm việc.
abstract class WorkspaceRepository {
  Future<Invite> loadInvite(String token, {required bool signedIn});
  Future<void> acceptInvite(String token);
  Future<void> createWorkspace({required String name, required int colorIndex, required String icon});
}

/// Bản giả lập cho tới M1 (Firebase). Token đặc biệt dùng để thử từng trạng thái:
/// `expired`, `revoked`, `member`, `wrong`, `viewer`, `commenter`, `invalid` (không tìm thấy), `error` (lỗi mạng).
/// Tên không gian chính xác là `lỗi mạng` sẽ làm việc tạo thất bại.
class FakeWorkspaceRepository implements WorkspaceRepository {
  @override
  Future<Invite> loadInvite(String token, {required bool signedIn}) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    switch (token) {
      case 'error':
        throw const WorkspaceException('Không tải được lời mời. Kiểm tra mạng rồi thử lại.');
      case 'invalid':
        return const Invite(status: InviteStatus.notFound);
      case 'expired':
        return const Invite(status: InviteStatus.expired);
      case 'revoked':
        return const Invite(status: InviteStatus.revoked);
    }
    if (!signedIn) return const Invite(status: InviteStatus.needLogin);
    return switch (token) {
      'member' => const Invite(status: InviteStatus.alreadyMember, role: WorkspaceRole.owner),
      'wrong' => const Invite(status: InviteStatus.wrongAccount),
      'viewer' => const Invite(status: InviteStatus.valid, role: WorkspaceRole.viewer),
      'commenter' => const Invite(status: InviteStatus.valid, role: WorkspaceRole.commenter),
      _ => const Invite(status: InviteStatus.valid),
    };
  }

  @override
  Future<void> acceptInvite(String token) => Future<void>.delayed(const Duration(milliseconds: 900));

  @override
  Future<void> createWorkspace({required String name, required int colorIndex, required String icon}) async {
    await Future<void>.delayed(const Duration(milliseconds: 950));
    if (name.trim() == 'lỗi mạng') throw const WorkspaceException('Không tạo được không gian. Kiểm tra mạng rồi thử lại.');
  }
}

final workspaceRepositoryProvider = Provider<WorkspaceRepository>((ref) => FakeWorkspaceRepository());

/// Tải lời mời theo token; phụ thuộc trạng thái đăng nhập để ra "cần đăng nhập".
/// Tắt tự thử lại của Riverpod 3 để lỗi hiện ngay và người dùng chủ động bấm "Thử lại".
final inviteProvider = FutureProvider.autoDispose.family<Invite, String>(
  (ref, token) {
    final signedIn = ref.watch(sessionProvider.select((s) => s.signedIn));
    return ref.watch(workspaceRepositoryProvider).loadInvite(token, signedIn: signedIn);
  },
  retry: (_, _) => null,
);

/// TODO(M1): nối với connectivity_plus; hiện mặc định có mạng và test có thể ghi đè.
class OfflineNotifier extends Notifier<bool> {
  @override
  bool build() => false;
  void set(bool v) => state = v;
}

final offlineProvider = NotifierProvider<OfflineNotifier, bool>(OfflineNotifier.new);
