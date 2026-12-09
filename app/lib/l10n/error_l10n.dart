import 'app_localizations.dart';

/// Thông báo lỗi của tầng dữ liệu (`*Exception.message`) viết bằng tiếng Việt; nơi hiển thị gọi `context.l10n.errMsg(...)`
/// để đổi sang ngôn ngữ đang chọn. Thông báo không có trong bảng (ví dụ lỗi kỹ thuật) được trả nguyên văn.
extension ErrorL10n on AppLocalizations {
  String errMsg(String message) {
    final fn = _table[message];
    if (fn != null) return fn(this);
    final m = _roleChanged.firstMatch(message);
    if (m != null) return errRoleChangedElsewhere(m.group(1)!, m.group(2)!);
    return message;
  }

  static final _roleChanged = RegExp(
    r'^Vai trò của (.+) vừa được đổi thành (.+)$',
  );

  static final Map<String, String Function(AppLocalizations)> _table = {
    'Không tìm thấy khối việc trong ghi chú.': (l) => l.errTaskBlockMissing,
    'Chỉ giao việc cho khối việc cần làm.': (l) => l.errTaskBlockOnly,
    'Hãy nhập nội dung việc trước khi giao.': (l) => l.errTaskNeedsText,
    'Người được giao không còn trong không gian làm việc.': (l) =>
        l.errAssigneeGone,
    'Chỉ chọn một kiểu hạn.': (l) => l.errOnePeriodType,
    'Hạn có giờ cần múi giờ.': (l) => l.errDueNeedsTz,
    'Hãy chọn hạn cho việc.': (l) => l.errPickDue,
    'Bạn không có quyền tạo ghi chú cho cuộc họp': (l) =>
        l.errNoPermMeetingNote,
    'Không tìm thấy sự kiện (có thể đã bị xóa).': (l) =>
        l.errEventNotFoundDeleted,
    'Lần họp này đã có ghi chú.': (l) => l.errOccurrenceHasNote,
    'Không lưu được ghi chú. Thử lại khi có mạng.': (l) =>
        l.errNoteSaveRetryOnline,
    'Không gắn được ghi chú vào cuộc họp.': (l) => l.errNoteLinkFailed,
    'Bạn không có quyền gắn ghi chú': (l) => l.errNoPermAttachNote,
    'Bạn không có quyền gỡ ghi chú': (l) => l.errNoPermDetachNote,
    'Không tìm thấy sự kiện.': (l) => l.errEventNotFound,
    'Sự kiện này đã có ghi chú.': (l) => l.errEventHasNote,
    'Bạn không có quyền tạo sự kiện': (l) => l.errNoPermCreateEvent,
    'Bạn không có quyền sửa sự kiện': (l) => l.errNoPermEditEvent,
    'Bạn không có quyền xóa sự kiện': (l) => l.errNoPermDeleteEvent,
    'Bạn không có quyền khôi phục sự kiện': (l) => l.errNoPermRestoreEvent,
    'Giờ kết thúc phải sau giờ bắt đầu.': (l) => l.errEndAfterStart,
    'Lịch chưa tải xong, thử lại sau giây lát.': (l) => l.errCalendarNotLoaded,
    'Không lưu được sự kiện. Kiểm tra mạng rồi thử lại.': (l) =>
        l.errEventSaveFailed,
    'Không xóa được sự kiện. Kiểm tra mạng rồi thử lại.': (l) =>
        l.errEventDeleteFailed,
    'Không khôi phục được sự kiện. Kiểm tra mạng rồi thử lại.': (l) =>
        l.errEventRestoreFailed,
    'Bạn không có quyền ghi chú cho cuộc họp': (l) => l.errNoPermMeetingNotes,
    'Hãy ghi ít nhất một dòng': (l) => l.errWriteOneLine,
    'Bạn không có quyền sửa ghi chú này': (l) => l.errNoPermEditNote,
    'Bạn không có quyền sửa mẫu': (l) => l.errNoPermEditTemplate,
    'Chỉ sửa được mẫu của team': (l) => l.errOnlyTeamTemplates,
    'Không thực hiện được. Kiểm tra mạng rồi thử lại.': (l) =>
        l.errActionFailed,
    'Không chia sẻ được ghi chú này': (l) => l.errCannotShareNote,
    'Chỉ Chủ sở hữu hoặc Quản trị viên mới bật được liên kết công khai': (l) =>
        l.errPublicLinkOnPerm,
    'Cần mạng để bật liên kết công khai': (l) => l.errPublicLinkOnNet,
    'Chỉ Chủ sở hữu hoặc Quản trị viên mới tắt được liên kết công khai': (l) =>
        l.errPublicLinkOffPerm,
    'Cần mạng để tạo liên kết': (l) => l.errLinkCreateNet,
    'Cần mạng để tắt liên kết công khai': (l) => l.errPublicLinkOffNet,
    'Bạn không có quyền sửa thư mục': (l) => l.errNoPermEditFolder,
    'Bạn không có quyền sửa thẻ': (l) => l.errNoPermEditTag,
    'Không gộp được thẻ này': (l) => l.errTagMergeFailed,
    'Bạn không có quyền sửa việc': (l) => l.errNoPermEditTask,
    'Danh sách việc chưa tải xong, thử lại sau giây lát.': (l) =>
        l.errTasksNotLoaded,
    'Không lưu được việc. Kiểm tra mạng rồi thử lại.': (l) =>
        l.errTaskSaveFailed,
    'Bạn không có quyền giao việc': (l) => l.errNoPermAssignTask,
    'Không tìm thấy việc (có thể đã bị xóa).': (l) => l.errTaskNotFoundDeleted,
    'Bạn không có quyền ghi vào ghi chú họp': (l) => l.errNoPermWriteMeeting,
    'Ghi chú vừa được sửa ở nơi khác. Hãy thử lại.': (l) =>
        l.errNoteEditedElsewhereRetry,
    'Không lưu được. Thử lại khi có mạng.': (l) => l.errSaveRetryOnline,
    'Cần có mạng để xóa vĩnh viễn': (l) => l.errDeleteForeverNet,
    'Không hoàn tác được. Kiểm tra mạng rồi thử lại.': (l) => l.errUndoFailed,
    'Thành viên này không còn trong không gian làm việc': (l) =>
        l.errMemberGone,
    'Bạn không thể đổi vai trò của chính mình': (l) => l.errCannotChangeOwnRole,
    'Bạn không có quyền đặt vai trò này': (l) => l.errNoPermSetRole,
    'Không đổi được vai trò. Kiểm tra mạng rồi thử lại.': (l) =>
        l.errRoleChangeFailed,
    'Bạn không có quyền xóa thành viên này': (l) => l.errNoPermRemoveMember,
    'Không xóa được thành viên. Kiểm tra mạng rồi thử lại.': (l) =>
        l.errMemberRemoveFailed,
    'Bạn chỉ có quyền xem nên không thêm hay gỡ tệp được': (l) =>
        l.errAttachViewOnly,
    'Việc đã được sửa ở nơi khác': (l) => l.errTaskEditedElsewhere,
    'Ghi chú đã được sửa ở nơi khác': (l) => l.errNoteEditedElsewhere,
    'Sự kiện đã được sửa ở nơi khác': (l) => l.errEventEditedElsewhere,
    'Không tìm thấy sự kiện (có thể đã bị xóa ở nơi khác).': (l) =>
        l.errEventNotFoundElsewhere,
    'Không tìm thấy ghi chú (có thể đã bị xóa).': (l) =>
        l.errNoteNotFoundDeleted,
    'Không tìm thấy ghi chú (có thể đã bị xóa ở nơi khác).': (l) =>
        l.errNoteNotFoundElsewhere,
    'Không tìm thấy việc (có thể đã bị xóa ở nơi khác).': (l) =>
        l.errTaskNotFoundElsewhere,
    'Chương trình họp cần ít nhất một mục': (l) => l.errAgendaNeedsItem,
    'Xung đột này không còn cần xử lý.': (l) => l.errConflictNoLonger,
    'Không kết nối được máy chủ': (l) => l.errServerUnreachable,
    'Thay đổi này không còn bị từ chối.': (l) => l.errNotRejectedAnymore,
    'Chưa tải được lịch. Thử lại khi có mạng.': (l) => l.errCalendarLoadFail,
    'Bạn chưa có quyền xem lịch của không gian này': (l) =>
        l.errNoPermViewCalendar,
    'Chưa tải được mẫu. Thử lại khi có mạng.': (l) => l.errTemplatesLoadFail,
    'Chưa tải được thẻ. Thử lại khi có mạng.': (l) => l.errTagsLoadFail,
    'Chưa tải được danh sách thành viên. Thử lại khi có mạng.': (l) =>
        l.errMembersLoadFail,
    'Chưa tải được thùng rác. Thử lại khi có mạng.': (l) => l.errTrashLoadFail,
    'Chưa tải được thư mục. Thử lại khi có mạng.': (l) => l.errFoldersLoadFail,
    'Không tải được lời mời. Kiểm tra mạng rồi thử lại.': (l) =>
        l.errInviteLoadFail,
    'Không tạo được không gian. Kiểm tra mạng rồi thử lại.': (l) =>
        l.errWorkspaceCreateFail,
    'Dữ liệu đã lưu trên máy vẫn dùng được. Thử lại khi có mạng.': (l) =>
        l.errLocalDataOk,
    'Có thể do mạng yếu. Bản đã lưu trên máy không bị mất. Thử lại khi có mạng.':
        (l) => l.errWeakNetLocalSafe,
    'Bạn không có quyền xem ghi chú này': (l) => l.errNoPermViewNote,
    'Không lưu được': (l) => l.errSaveFailed,
    'Chưa tải được trạng thái chia sẻ. Thử lại khi có mạng.': (l) =>
        l.errShareStateLoadFail,
  };

  /// Mọi thông báo tiếng Việt đã biết (cho test đối chiếu với nơi ném lỗi).
  static Iterable<String> get knownMessages => _table.keys;
}
