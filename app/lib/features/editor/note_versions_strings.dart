/// Chuỗi của Lịch sử phiên bản (SCR-VER-LIST), Xem phiên bản (SCR-VER-VIEW) và Khôi phục (SCR-VER-RESTORE). TODO(i18n): chuyển sang ARB cùng bước i18n.
abstract final class NoteVersionsStrings {
  static const chip = 'Lịch sử';
  static const back = 'Quay lại';
  static const retry = 'Thử lại';

  // Danh sách
  static const listTitle = 'Lịch sử phiên bản';
  static const loadError = 'Không tải được lịch sử phiên bản';
  static const loadErrorText = 'Kiểm tra kết nối rồi thử lại. Ở bản này lịch sử có thể chưa khả dụng.';
  static const current = 'Bản hiện tại';
  static const first = 'Bản đầu tiên';
  static const noChange = 'Không đổi nội dung';
  static const viewOnlyNote = 'Người xem và người bình luận chỉ xem, so sánh được; không khôi phục.';
  static const unknownAuthor = 'Thành viên cũ';
  static String restoredFrom(String when) => 'Khôi phục từ $when';
  static String summary({required int added, required int removed, required int changed, required bool title}) {
    final parts = [
      if (title) 'đổi tiêu đề',
      if (added > 0) 'thêm $added',
      if (removed > 0) 'xóa $removed',
      if (changed > 0) 'sửa $changed',
    ];
    return parts.isEmpty ? noChange : parts.join(', ');
  }

  static String rowLabel({required String when, required String author, required bool current, required String summary}) => '${current ? 'Bản hiện tại, ' : ''}$when, $author, $summary';

  // Xem
  static const viewTitle = 'Phiên bản';
  static const tabContent = 'Nội dung';
  static const tabDiff = 'So với hiện tại';
  static const oldBanner = 'Bạn đang xem bản cũ — chỉ đọc, ghi chú hiện tại không bị đổi.';
  static const currentBanner = 'Đây là bản hiện tại của ghi chú.';
  static const viewerNote = 'Bạn chỉ xem được bản này, không có nút khôi phục.';
  static const restore = 'Khôi phục bản này';
  static const notFoundTitle = 'Không tìm thấy phiên bản';
  static const notFoundText = 'Phiên bản này không còn trong lịch sử.';
  static const toHistory = 'Về lịch sử';
  static const untitled = 'Ghi chú không tên';
  static const emptyBlock = '(trống)';
  static const tableBlock = 'Bảng';
  static const diffNone = 'Không khác bản hiện tại.';
  static const diffTitleChanged = 'Tiêu đề đã đổi';
  static const kindChanged = 'đổi kiểu';
  static const doneChanged = 'đổi trạng thái';
  static const reordered = 'Thứ tự khối đã đổi.';
  static String diffSummary(int added, int removed, int changed) => 'So với bản hiện tại: thêm $added, xóa $removed, sửa $changed';
  static String blockAdded(String text) => 'Thêm: $text';
  static String blockRemoved(String text) => 'Xóa: $text';

  // Khôi phục
  static const restoreTitle = 'Khôi phục phiên bản';
  static const restoreHeadline = 'Khôi phục = tạo một bản mới.';
  static const restoreSafe = 'Bản hiện tại không bị xóa và lịch sử vẫn nguyên vẹn.';
  static const cardCurrent = 'Bản hiện tại';
  static const cardSource = 'Bản sẽ khôi phục';
  static const cardNew = 'Bản mới · bạn khôi phục';
  static const needsNetwork = 'Cần mạng để khôi phục. Bạn đang ngoại tuyến nên nút bị khóa tạm thời.';
  static const alreadyCurrent = 'Đây đã là bản hiện tại nên không cần khôi phục.';
  static const forbidden = 'Chỉ người chỉnh sửa trở lên mới khôi phục được. Bạn vẫn xem và so sánh được các bản.';
  static const cancel = 'Hủy';
  static const confirm = 'Khôi phục';
  static const busy = 'Đang khôi phục…';
  static const close = 'Đóng';
  static const failed = 'Chưa khôi phục được. Thử lại sau.';
  static const doneTitle = 'Đã khôi phục';
  static String doneHeadline(String when) => 'Đã tạo bản mới từ $when';
  static String doneText(String when) => 'Bản trước khi khôi phục ($when) vẫn nằm trong lịch sử. Khôi phục nhầm? Mở lịch sử và khôi phục lại bản đó.';
  static const toNote = 'Về ghi chú';
  static const seeHistory = 'Xem lịch sử';

  // Đặt tên phiên bản (SCR-VER-NAME)
  static const compareChip = 'So sánh';
  static const scrubChip = 'Dòng thời gian';
  static const notNamed = 'Chưa đặt tên';
  static const nameAdd = 'Đặt tên';
  static const nameEdit = 'Sửa tên';
  static const nameTitleNew = 'Đặt tên phiên bản';
  static const nameTitleEdit = 'Sửa tên phiên bản';
  static const nameTitleView = 'Tên phiên bản';
  static const nameHint = 'Tên (tối đa 40 ký tự)';
  static const nameSuggest = 'Gợi ý';
  static const nameSuggestions = ['Bản gửi khách', 'Trước khi họp', 'Bản chốt', '最終版', '共有用'];
  static const nameSave = 'Lưu tên';
  static const nameBusy = 'Đang lưu…';
  static const nameRemove = 'Xóa tên';
  static const nameHelp = 'Đặt tên không đổi nội dung của phiên bản.';
  static const nameViewerNote = 'Bạn thấy được tên phiên bản nhưng chỉ người chỉnh sửa trở lên mới đặt, sửa hoặc xóa được.';
  static const nameNeedsNetwork = 'Cần mạng để đặt tên. Bạn đang ngoại tuyến.';
  static const nameFailed = 'Chưa lưu được tên. Thử lại sau.';
  static const nameForbidden = 'Chỉ người chỉnh sửa trở lên mới đặt được tên.';
  static String counter(int n) => '$n/40';

  // So sánh hai phiên bản (SCR-VER-COMPARE)
  static const compareTitle = 'So sánh hai phiên bản';
  static const compareModeUnified = 'Hợp nhất theo dòng';
  static const compareModeColumns = 'Hai cột';
  static const compareFrom = 'Từ (cũ)';
  static const compareTo = 'Đến (mới)';
  static const comparePick = 'Chọn phiên bản';
  static const compareSame = 'Không có khác biệt';
  static const compareSameText = 'Hai phiên bản giống hệt nhau.';
  static const compareBefore = 'Trước';
  static const compareAfter = 'Sau';
  static const compareNeedTwo = 'Cần ít nhất hai phiên bản để so sánh.';
  static String compareSummary(int added, int removed, int changed) => '+$added thêm · −$removed xóa · ~$changed sửa';

  // Dòng thời gian (SCR-VER-SCRUB)
  static const scrubTitle = 'Dòng thời gian';
  static const scrubHint = 'Kéo để xem ghi chú ở từng thời điểm';
  static const scrubOpen = 'Xem chi tiết bản này';
  static const scrubSingle = 'Ghi chú mới có một phiên bản.';
  static String scrubPosition(int i, int n) => 'Bản $i/$n';
  static String scrubDelta(int d, bool first) => first ? 'Bản đầu tiên · $d khối' : '$d khối thay đổi';
  static const scrubSliderLabel = 'Chọn phiên bản theo thời gian';
}
