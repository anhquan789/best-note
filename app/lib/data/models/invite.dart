import '../../core/models/workspace_role.dart';

enum InviteStatus { valid, needLogin, expired, revoked, alreadyMember, wrongAccount, notFound }

class Invite {
  const Invite({
    required this.status,
    this.workspaceName = '',
    this.colorIndex = 0,
    this.inviterName = '',
    this.role = WorkspaceRole.editor,
    this.memberCount = 0,
    this.sentTo = '',
    this.currentEmail = '',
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
