// Quyền và trạng thái của không gian làm việc (Gói WP-13). Logic thuần, chưa cài đặt.
import '../../core/models/workspace_role.dart';
import '../models/member.dart';

enum PermCell { yes, conditional, no }

class PermRow {
  const PermRow({required this.id, required this.label, this.capability, this.conditionalFor = const {}});
  final String id, label;
  final String? capability;
  final Set<WorkspaceRole> conditionalFor;
}

const permRows = <PermRow>[];

PermCell permCell(PermRow row, WorkspaceRole role) => throw UnimplementedError();

bool canEditWorkspaceInfo(WorkspaceRole role) => throw UnimplementedError();
bool canTransferOwnership(WorkspaceRole role) => throw UnimplementedError();
bool canDeleteWorkspace(WorkspaceRole role) => throw UnimplementedError();

int ownerCount(List<Member> members) => throw UnimplementedError();
bool hasNoOwner(List<Member> members) => throw UnimplementedError();
bool canRemoveMember(WorkspaceRole actor, String meId, Member target, List<Member> all) => throw UnimplementedError();

class WorkspaceSummary {
  const WorkspaceSummary({required this.id, required this.name, required this.initial, required this.colorIndex, required this.role, this.unread = 0, this.removed = false});
  final String id, name, initial;
  final int colorIndex, unread;
  final WorkspaceRole role;
  final bool removed;
}

enum SwitcherState { single, many }

SwitcherState switcherState(List<WorkspaceSummary> all) => throw UnimplementedError();
List<WorkspaceSummary> switchable(List<WorkspaceSummary> all) => throw UnimplementedError();
List<WorkspaceSummary> removedFrom(List<WorkspaceSummary> all) => throw UnimplementedError();
int totalUnreadElsewhere(List<WorkspaceSummary> all, String currentId) => throw UnimplementedError();
