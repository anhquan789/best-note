/// Chuỗi của màn Tìm trong ghi chú họp (SCR-MEET-FIND). TODO(i18n): chuyển sang ARB cùng bước i18n.
abstract final class MeetingFindStrings {
  static const title = 'Tìm trong ghi chú họp';
  static const back = 'Quay lại';
  static const offline = 'Ngoại tuyến — chỉ tìm trong ghi chú đã tải trên máy';
  static const hint = 'Tìm nội dung họp, ví dụ: ngân sách';
  static const field = 'Tìm trong ghi chú họp';
  static const clear = 'Xóa từ khóa';
  static const recent = 'Tìm gần đây';
  static const all = 'Tất cả ghi chú họp, mới nhất trước';
  static const emptyTitle = 'Không thấy cuộc họp nào';
  static const emptyText = 'Thử từ khóa khác hoặc nới bộ lọc. Chỉ tìm trong những cuộc họp đã có ghi chú.';
  static const noNotesTitle = 'Chưa có ghi chú họp nào';
  static const noNotesText = 'Ghi chú gắn vào cuộc họp sẽ tìm được ở đây.';
  static const clearFilters = 'Xóa bộ lọc';
  static const errorTitle = 'Chưa tải được ghi chú họp';
  static const retry = 'Thử lại';
  static const filters = 'Bộ lọc';
  static const filtersGroup = 'Bộ lọc đang bật';
  static const sheetDate = 'Thời gian';
  static const sheetPeople = 'Người tham dự';
  static const sheetTags = 'Thẻ / dự án';
  static const sheetType = 'Loại họp';
  static const recurringOnly = 'Chỉ họp lặp';
  static const recurring = 'Họp lặp';
  static const clearSheet = 'Xóa lọc';
  static const anyTime = 'Mọi lúc';
  static const days7 = '7 ngày';
  static const days30 = '30 ngày';
  static const lastWeek = 'Tuần trước';
  static const noPeople = 'Chưa có người tham dự nào được ghi trong các cuộc họp này.';
  static const noTags = 'Chưa có thẻ nào ở các ghi chú họp.';

  static String filtersWithCount(int n) => 'Bộ lọc · $n';
  static String summary(int n) => '$n cuộc họp có ghi chú khớp';
  static String show(int n) => 'Xem $n cuộc họp';
  static String removeFilter(String what) => 'Bỏ lọc $what';
  static String resultLabel(String title, String when) => '$title, $when';
}
