import 'dart:ui' show Locale;

import '../core/models/workspace_role.dart';
import '../data/errors/err_code.dart';
import 'member_name_l10n.dart';
import 'role_l10n.dart';
import 'app_localizations.dart';

/// Thông báo lỗi của tầng dữ liệu (`*Exception.message`) là tiếng Việt lấy từ ARB theo [ErrCode]; nơi hiển thị gọi `context.l10n.errMsg(...)`
/// để đổi sang ngôn ngữ đang chọn: tra ngược chữ tiếng Việt về mã rồi lấy bản dịch. Thông báo không có mã (ví dụ lỗi kỹ thuật) được trả nguyên văn.
extension ErrorL10n on AppLocalizations {
  String errMsg(String message) {
    final code = _byViText[message];
    if (code != null) return errText(code);
    final loc = _locationTooLong.firstMatch(message);
    if (loc != null) return errEventLocationTooLong(int.parse(loc.group(1)!));
    final t = _titleTooLong.firstMatch(message);
    if (t != null) return wsfNameTooLong(int.parse(t.group(1)!), int.parse(t.group(2)!));
    final m = _roleChanged.firstMatch(message);
    if (m != null) {
      // Tên vai trò trong câu là tiếng Việt: đổi sang vai trò theo ngôn ngữ đang chọn.
      final vi = lookupAppLocalizations(const Locale('vi'));
      final role = WorkspaceRole.values.where((r) => vi.roleName(r) == m.group(2)).firstOrNull;
      final name = m.group(1) == vi.memberUnnamed ? '' : m.group(1)!;
      return withMember(name, (n) => errRoleChangedElsewhere(n, role == null ? m.group(2)! : roleName(role)));
    }
    return message;
  }

  static final _locationTooLong = RegExp(r'^Địa điểm tối đa (\d+) ký tự\.$');
  static final _titleTooLong = RegExp(r'^Tên tối đa (\d+) ký tự, đang dư (\d+)$');
  static final _roleChanged = RegExp(r'^Vai trò của (.+) vừa được đổi thành (.+)$');

  static final Map<String, ErrCode> _byViText = {for (final c in ErrCode.values) c.msg: c};

  /// Mọi thông báo tiếng Việt đã biết (cho test đối chiếu).
  static Iterable<String> get knownMessages => _byViText.keys;

  String errText(ErrCode c) => switch (c) {
        ErrCode.taskBlockMissing => errTaskBlockMissing,
        ErrCode.noteLinkSaveFailed => errNoteLinkSaveFailed,
        ErrCode.tagNameEmpty => errTagNameEmpty,
        ErrCode.folderNameEmpty => errFolderNameEmpty,
        ErrCode.templateNameEmpty => errTemplateNameEmpty,
        ErrCode.tagTaken => errTagTaken,
        ErrCode.folderNameTaken => errFolderNameTaken,
        ErrCode.templateNameTaken => errTemplateNameTaken,
        ErrCode.ruleOnlyOwnerTransfer => errRuleOnlyOwnerTransfer,
        ErrCode.ruleAlreadyOwner => errRuleAlreadyOwner,
        ErrCode.ruleRecipientNotMember => errRuleRecipientNotMember,
        ErrCode.ruleYouNotMember => errRuleYouNotMember,
        ErrCode.ruleOnlyMemberDelete => errRuleOnlyMemberDelete,
        ErrCode.ruleOwnerMustTransfer => errRuleOwnerMustTransfer,
        ErrCode.rulePersonGone => errRulePersonGone,
        ErrCode.ruleUseLeaveInstead => errRuleUseLeaveInstead,
        ErrCode.ruleNoPermRemove => errRuleNoPermRemove,
        ErrCode.ruleNoPermRemoveThis => errRuleNoPermRemoveThis,
        ErrCode.ruleOnlyOwnerDelete => errRuleOnlyOwnerDelete,
        ErrCode.ruleNameMismatch => errRuleNameMismatch,
        ErrCode.eventTitleEmpty => errEventTitleEmpty,
        ErrCode.taskTitleEmpty => errTaskTitleEmpty,
        ErrCode.taskBlockOnly => errTaskBlockOnly,
        ErrCode.taskNeedsText => errTaskNeedsText,
        ErrCode.assigneeGone => errAssigneeGone,
        ErrCode.onePeriodType => errOnePeriodType,
        ErrCode.dueNeedsTz => errDueNeedsTz,
        ErrCode.pickDue => errPickDue,
        ErrCode.noPermMeetingNote => errNoPermMeetingNote,
        ErrCode.eventNotFoundDeleted => errEventNotFoundDeleted,
        ErrCode.itemDeletedElsewhere => errItemDeletedElsewhere,
        ErrCode.occurrenceHasNote => errOccurrenceHasNote,
        ErrCode.noteSaveRetryOnline => errNoteSaveRetryOnline,
        ErrCode.noteLinkFailed => errNoteLinkFailed,
        ErrCode.noPermAttachNote => errNoPermAttachNote,
        ErrCode.noPermDetachNote => errNoPermDetachNote,
        ErrCode.eventNotFound => errEventNotFound,
        ErrCode.eventHasNote => errEventHasNote,
        ErrCode.noPermCreateEvent => errNoPermCreateEvent,
        ErrCode.noPermEditEvent => errNoPermEditEvent,
        ErrCode.noPermDeleteEvent => errNoPermDeleteEvent,
        ErrCode.noPermRestoreEvent => errNoPermRestoreEvent,
        ErrCode.endAfterStart => errEndAfterStart,
        ErrCode.calendarNotLoaded => errCalendarNotLoaded,
        ErrCode.eventSaveFailed => errEventSaveFailed,
        ErrCode.eventDeleteFailed => errEventDeleteFailed,
        ErrCode.eventRestoreFailed => errEventRestoreFailed,
        ErrCode.noPermMeetingNotes => errNoPermMeetingNotes,
        ErrCode.writeOneLine => errWriteOneLine,
        ErrCode.noPermEditNote => errNoPermEditNote,
        ErrCode.noPermEditTemplate => errNoPermEditTemplate,
        ErrCode.onlyTeamTemplates => errOnlyTeamTemplates,
        ErrCode.actionFailed => errActionFailed,
        ErrCode.diskFull => errDiskFull,
        ErrCode.cannotShareNote => errCannotShareNote,
        ErrCode.publicLinkOnPerm => errPublicLinkOnPerm,
        ErrCode.publicLinkOnNet => errPublicLinkOnNet,
        ErrCode.publicLinkOffPerm => errPublicLinkOffPerm,
        ErrCode.linkCreateNet => errLinkCreateNet,
        ErrCode.publicLinkOffNet => errPublicLinkOffNet,
        ErrCode.noPermEditFolder => errNoPermEditFolder,
        ErrCode.noPermEditTag => errNoPermEditTag,
        ErrCode.tagMergeFailed => errTagMergeFailed,
        ErrCode.noPermEditTask => errNoPermEditTask,
        ErrCode.tasksNotLoaded => errTasksNotLoaded,
        ErrCode.taskSaveFailed => errTaskSaveFailed,
        ErrCode.noPermAssignTask => errNoPermAssignTask,
        ErrCode.taskNotFoundDeleted => errTaskNotFoundDeleted,
        ErrCode.noPermWriteMeeting => errNoPermWriteMeeting,
        ErrCode.noteEditedElsewhereRetry => errNoteEditedElsewhereRetry,
        ErrCode.saveRetryOnline => errSaveRetryOnline,
        ErrCode.deleteForeverNet => errDeleteForeverNet,
        ErrCode.undoFailed => errUndoFailed,
        ErrCode.memberGone => errMemberGone,
        ErrCode.cannotChangeOwnRole => errCannotChangeOwnRole,
        ErrCode.noPermSetRole => errNoPermSetRole,
        ErrCode.roleChangeFailed => errRoleChangeFailed,
        ErrCode.noPermRemoveMember => errNoPermRemoveMember,
        ErrCode.memberRemoveFailed => errMemberRemoveFailed,
        ErrCode.attachViewOnly => errAttachViewOnly,
        ErrCode.taskEditedElsewhere => errTaskEditedElsewhere,
        ErrCode.noteEditedElsewhere => errNoteEditedElsewhere,
        ErrCode.eventEditedElsewhere => errEventEditedElsewhere,
        ErrCode.eventNotFoundElsewhere => errEventNotFoundElsewhere,
        ErrCode.noteNotFoundDeleted => errNoteNotFoundDeleted,
        ErrCode.noteNotFoundElsewhere => errNoteNotFoundElsewhere,
        ErrCode.taskNotFoundElsewhere => errTaskNotFoundElsewhere,
        ErrCode.agendaNeedsItem => errAgendaNeedsItem,
        ErrCode.conflictNoLonger => errConflictNoLonger,
        ErrCode.serverUnreachable => errServerUnreachable,
        ErrCode.featureUnavailable => errFeatureUnavailable,
        ErrCode.exportWriteFailed => errExportWriteFailed,
        ErrCode.notRejectedAnymore => errNotRejectedAnymore,
        ErrCode.calendarLoadFail => errCalendarLoadFail,
        ErrCode.noPermViewCalendar => errNoPermViewCalendar,
        ErrCode.templatesLoadFail => errTemplatesLoadFail,
        ErrCode.tagsLoadFail => errTagsLoadFail,
        ErrCode.membersLoadFail => errMembersLoadFail,
        ErrCode.trashLoadFail => errTrashLoadFail,
        ErrCode.foldersLoadFail => errFoldersLoadFail,
        ErrCode.inviteLoadFail => errInviteLoadFail,
        ErrCode.workspaceCreateFail => errWorkspaceCreateFail,
        ErrCode.localDataOk => errLocalDataOk,
        ErrCode.weakNetLocalSafe => errWeakNetLocalSafe,
        ErrCode.noPermViewNote => errNoPermViewNote,
        ErrCode.saveFailed => errSaveFailed,
        ErrCode.shareStateLoadFail => errShareStateLoadFail,
        ErrCode.workspacePendingDeletion => errWorkspacePendingDeletion,
        ErrCode.inviteInvalid => errInviteInvalid,
        ErrCode.inviteJoinBlocked => errInviteJoinBlocked,
      };
}
