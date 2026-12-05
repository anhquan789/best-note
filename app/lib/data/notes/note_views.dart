import '../models/note.dart';

/// Điều kiện của thư mục thông minh. So sánh theo giá trị.
sealed class SmartRule {
  const SmartRule();
}

class TagRule extends SmartRule {
  const TagRule(this.tagId);
  final String tagId;
}

class PinnedRule extends SmartRule {
  const PinnedRule();
}

class ChecklistRule extends SmartRule {
  const ChecklistRule();
}

/// Sửa trong [days] ngày gần nhất theo lịch của người xem (tính cả hôm nay).
class EditedWithinRule extends SmartRule {
  const EditedWithinRule(this.days);
  final int days;
}

/// Sửa trong khoảng ngày [fromDay, toDay] (gồm hai đầu) theo lịch của người xem; chỉ phần ngày (năm, tháng, ngày) được dùng.
class EditedBetweenRule extends SmartRule {
  const EditedBetweenRule(this.fromDay, this.toDay);
  final DateTime fromDay, toDay;
}

class SmartFolder {
  const SmartFolder({required this.id, required this.name, required this.rules, this.matchAll = true, this.icon = 'filter'});
  final String id, name, icon;
  final List<SmartRule> rules;

  /// true = mọi điều kiện, false = một trong các điều kiện.
  final bool matchAll;
}

bool noteMatches(NoteItem n, SmartRule r, {required DateTime nowUtc, required String tz}) => throw UnimplementedError();

/// Ghi chú khớp thư mục: không có điều kiện thì không khớp gì; sắp theo lần sửa mới nhất trước (không có giờ sửa thì cuối).
List<NoteItem> runSmartFolder(List<NoteItem> notes, SmartFolder f, {required DateTime nowUtc, required String tz}) => throw UnimplementedError();

enum SmartFolderIssue { noRules, nameTooLong, badRange, badDays }

const smartFolderNameMax = 40;

SmartFolderIssue? validateSmartFolder({required String name, required List<SmartRule> rules}) => throw UnimplementedError();

/// Tên để lưu: bỏ khoảng trắng thừa; rỗng thì dùng [fallback].
String smartFolderName(String typed, {String fallback = 'Thư mục thông minh'}) => throw UnimplementedError();

/// Bật/tắt một điều kiện (không trùng); không sửa danh sách gốc.
List<SmartRule> toggleRule(List<SmartRule> rules, SmartRule r) => throw UnimplementedError();

Map<String, Object?> smartFolderToJson(SmartFolder f) => throw UnimplementedError();

/// Đọc khoan dung: điều kiện lạ hoặc hỏng bị bỏ; thư mục không còn điều kiện nào hợp lệ thì trả null.
SmartFolder? smartFolderFromJson(Object? j) => throw UnimplementedError();

enum GallerySort { edited, name }

List<NoteItem> sortGallery(List<NoteItem> notes, GallerySort sort) => throw UnimplementedError();

enum GalleryGroupKey { today, week, older, all }

class GalleryGroup {
  const GalleryGroup(this.key, this.notes);
  final GalleryGroupKey key;
  final List<NoteItem> notes;
}

/// Gom theo thời gian sửa (hôm nay, 7 ngày qua, cũ hơn) khi sắp theo ngày sửa; sắp theo tên thì một nhóm duy nhất. Bỏ nhóm rỗng.
List<GalleryGroup> galleryGroups(List<NoteItem> notes, {required GallerySort sort, required DateTime nowUtc, required String tz}) => throw UnimplementedError();

/// Thẻ thư viện phải che nội dung: ghi chú khóa đã bị xóa xem trước.
bool cardHidesContent(NoteItem n) => n.locked && n.preview.isEmpty;
