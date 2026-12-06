import '../../data/notes/note_views.dart';

/// Chuỗi của Chế độ thư viện (SCR-NOTE-GALLERY) và Thư mục thông minh (SCR-NOTE-SMART).
class NoteViewsStrings {
  static const back = 'Quay lại';
  static const retry = 'Thử lại';
  static const errorTitle = 'Chưa tải được ghi chú';
  static const locked = 'Ghi chú đã khóa';

  // Thư viện.
  static const galleryTitle = 'Chế độ thư viện';
  static const listView = 'Dạng danh sách';
  static const galleryView = 'Dạng thư viện';
  static const sortLabel = 'Sắp xếp';
  static String sortedBy(GallerySort s) => 'Sắp theo: ${sortName(s)}';
  static String sortName(GallerySort s) => s == GallerySort.edited ? 'Ngày sửa' : 'Tên (A–Z)';
  static const emptyTitle = 'Chưa có ghi chú nào';
  static const emptyText = 'Ghi chú bạn tạo sẽ hiện ở đây dưới dạng thẻ.';
  static String groupName(GalleryGroupKey k) => switch (k) {
        GalleryGroupKey.today => 'Hôm nay',
        GalleryGroupKey.week => '7 ngày qua',
        GalleryGroupKey.older => 'Cũ hơn',
        GalleryGroupKey.all => 'Tất cả',
      };
  static String pinned(String title) => '$title, đã ghim';

  // Thư mục thông minh.
  static const smartTitle = 'Thư mục thông minh';
  static const smartLead = 'Thư mục thông minh tự cập nhật theo điều kiện. Ghi chú không bị chuyển đi, chỉ được gom để xem.';
  static const smartNew = 'Tạo thư mục thông minh';
  static const smartEmptyTitle = 'Chưa có thư mục thông minh';
  static const smartEmptyText = 'Tạo thư mục để gom ghi chú theo thẻ, việc cần làm, ngày sửa…';
  static const sheetTitle = 'Thư mục thông minh mới';
  static const nameLabel = 'Tên';
  static const nameHint = 'Ví dụ: Việc cần làm';
  static const gatherHead = 'Gom các ghi chú thỏa';
  static const modeAll = 'Tất cả điều kiện';
  static const modeAny = 'Một trong các điều kiện';
  static const rulesHead = 'Điều kiện';
  static const pickRule = 'Chọn ít nhất một điều kiện';
  static String matches(int n) => '$n ghi chú khớp';
  static const cancel = 'Hủy';
  static const create = 'Tạo thư mục';
  static String created(String name) => 'Đã tạo “$name”';
  static String deleteTitle(String name) => 'Xóa “$name”?';
  static const deleteText = 'Chỉ xóa thư mục thông minh. Ghi chú vẫn còn nguyên.';
  static const delete = 'Xóa';
  static String deleteLabel(String name) => 'Xóa thư mục $name';
  static const resultEmptyTitle = 'Chưa có ghi chú nào khớp';
  static const resultEmptyText = 'Khi có ghi chú thỏa điều kiện, chúng sẽ hiện ở đây.';
  static const missingTitle = 'Không tìm thấy thư mục này';
  static const missingText = 'Thư mục thông minh có thể đã bị xóa.';
  static const backToList = 'Về danh sách';

  static String ruleLabel(SmartRule r, {String tagName = ''}) => switch (r) {
        TagRule() => tagName.isEmpty ? 'Thẻ' : '#$tagName',
        PinnedRule() => 'Đã ghim',
        ChecklistRule() => 'Có checklist',
        EditedWithinRule(:final days) => 'Sửa trong $days ngày',
        EditedBetweenRule(:final fromDay, :final toDay) => 'Sửa từ ${fromDay.day}/${fromDay.month} đến ${toDay.day}/${toDay.month}',
      };

  static const createFailed = 'Chưa tạo được thư mục. Hãy kiểm tra lại tên và điều kiện.';
}
