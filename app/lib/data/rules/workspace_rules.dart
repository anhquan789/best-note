import '../../core/models/workspace_role.dart';
import '../models/member.dart';

sealed class RuleResult {
  const RuleResult();
}

class RuleOk extends RuleResult {
  const RuleOk();
}

class RuleError extends RuleResult {
  const RuleError(this.code, this.message);
  final RuleCode code;
  final String message;
}

enum RuleCode { notOwner, targetNotMember, targetIsSelf, ownerMustTransfer, onlyMemberDeleteInstead, insufficientRole, nameMismatch, noOwner, multipleOwners }

RuleResult checkTransferOwnership(List<Member> members, {required String actorId, required String targetId}) => throw UnimplementedError();
List<Member> applyOwnershipTransfer(List<Member> members, {required String fromId, required String toId}) => throw UnimplementedError();
RuleCode? findOwnershipIssue(List<Member> members) => throw UnimplementedError();
RuleResult checkLeave(List<Member> members, {required String memberId}) => throw UnimplementedError();
List<Member> applyLeave(List<Member> members, {required String memberId}) => throw UnimplementedError();
RuleResult checkRemoveMember(List<Member> members, {required String actorId, required String targetId}) => throw UnimplementedError();
RuleResult checkDeleteWorkspace({required WorkspaceRole role, required String workspaceName, required String typedName}) => throw UnimplementedError();
