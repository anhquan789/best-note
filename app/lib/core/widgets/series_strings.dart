/// Chuỗi của các lần họp, so với lần trước và ghi chú sự kiện đã xóa (SCR-EVN-SERIES/PREVIOUS/DELETED, SCR-MEET-SERIES). TODO(i18n): chuyển sang ARB cùng bước i18n.
abstract final class SeriesStrings {
  static const title = 'Các lần họp';
  static const meetTitle = 'Các lần họp của chuỗi';
  static const back = 'Quay lại';
  static const offlineBanner = 'Ngoại tuyến — tạo ghi chú cho một lần vẫn được, sẽ đồng bộ sau';
  static const loadError = 'Chưa tải được chuỗi họp';
  static const retry = 'Thử lại';
  static const empty = 'Chuỗi này chưa có lần họp nào';
  static const notInEvent = 'Ghi chú này không thuộc sự kiện nào';
  static String summary(int held, int upcoming) => '$held lần đã họp · $upcoming lần sắp tới';
  static const rule = 'Mỗi lần họp một ghi chú riêng';
  static const ruleText = 'Việc chưa xong của lần trước được mang sang khi tạo ghi chú cho lần sau.';
  static String ordinal(int n) => 'Lần $n';
  static const held = 'Đã họp';
  static const upcoming = 'Sắp tới';
  static const live = 'Đang họp';
  static const thisNote = 'Ghi chú này';
  static const openNote = 'Mở ghi chú';
  static const createNote = 'Tạo ghi chú';
  static const prepareNote = 'Chuẩn bị tờ họp';
  static const noNote = 'Chưa có ghi chú';
  static const creating = 'Đang tạo…';
  static const createFailed = 'Chưa tạo được ghi chú. Thử lại sau.';
  static const allDay = 'Cả ngày';

  static const prevTitle = 'So với lần họp trước';
  static const prevBack = 'Quay lại ghi chú';
  static const tabThis = 'Lần này';
  static const tabPrev = 'Lần trước';
  static const prevNoOccurrence = 'Ghi chú này không thuộc một lần họp cụ thể nên không có lần trước để so.';
  static const prevNone = 'Chưa có ghi chú của lần họp trước';
  static const prevNoneText = 'Khi lần trước có ghi chú, bạn sẽ thấy nó ở đây và mang được việc chưa xong sang.';
  static const prevLocked = 'Ghi chú lần trước đã khóa';
  static const prevLockedText = 'Mở khóa ghi chú đó để xem nội dung và mang việc chưa xong sang.';
  static const prevUnlock = 'Mở khóa để xem';
  static const prevOffline = 'Cần mạng để tải ghi chú lần trước';
  static const prevOfflineText = 'Ghi chú lần trước chưa có trên máy. Kết nối mạng rồi thử lại.';
  static const prevError = 'Chưa mở được ghi chú lần trước';
  static const prevEmptyNote = 'Ghi chú này còn trống';
  static String carry(int n) => 'Mang $n việc chưa xong sang lần này';
  static const carryNothing = 'Không có việc chưa xong để mang sang';
  static String carried(int n) => 'Đã mang $n việc sang lần này';
  static const viewOnly = 'Bạn chỉ có quyền xem nên chưa mang việc sang được.';
  static const allSeries = 'Các lần họp';

  static const deletedTitle = 'Sự kiện đã bị xóa — ghi chú vẫn còn';
  static const deletedText = 'Ghi chú này không mất. Gắn lại vào một sự kiện khác hoặc giữ làm ghi chú độc lập.';
  static const attach = 'Gắn vào sự kiện khác';
  static const keep = 'Giữ làm ghi chú độc lập';
  static const deletedViewOnly = 'Bạn chỉ có quyền xem nên chưa thể gắn lại hay đổi ghi chú.';
  static const pickTitle = 'Chọn sự kiện';
  static const pickEmpty = 'Không có sự kiện nào chưa có ghi chú.';
  static const kept = 'Đã chuyển thành ghi chú độc lập';
  static const attached = 'Đã gắn ghi chú vào sự kiện';
  static const actionFailed = 'Chưa thực hiện được. Thử lại sau.';
}
