import '../models/stored_texts.dart';
import '../../core/utils/text_fold.dart';
import '../../core/utils/zoned_time.dart';
import '../models/note.dart';

/// Điều kiện của thư mục thông minh. So sánh theo giá trị.
sealed class SmartRule {
  const SmartRule();
}

class TagRule extends SmartRule {
  const TagRule(this.tagId);
  final String tagId;
  @override
  bool operator ==(Object other) => other is TagRule && other.tagId == tagId;
  @override
  int get hashCode => Object.hash('tag', tagId);
}

class PinnedRule extends SmartRule {
  const PinnedRule();
  @override
  bool operator ==(Object other) => other is PinnedRule;
  @override
  int get hashCode => 1;
}

class ChecklistRule extends SmartRule {
  const ChecklistRule();
  @override
  bool operator ==(Object other) => other is ChecklistRule;
  @override
  int get hashCode => 2;
}

/// Sửa trong [days] ngày gần nhất theo lịch của người xem (tính cả hôm nay).
class EditedWithinRule extends SmartRule {
  const EditedWithinRule(this.days);
  final int days;
  @override
  bool operator ==(Object other) => other is EditedWithinRule && other.days == days;
  @override
  int get hashCode => Object.hash('within', days);
}

/// Sửa trong khoảng ngày [fromDay, toDay] (gồm hai đầu) theo lịch của người xem; chỉ phần ngày (năm, tháng, ngày) được dùng.
class EditedBetweenRule extends SmartRule {
  const EditedBetweenRule(this.fromDay, this.toDay);
  final DateTime fromDay, toDay;
  @override
  bool operator ==(Object other) => other is EditedBetweenRule && _d(other.fromDay) == _d(fromDay) && _d(other.toDay) == _d(toDay);
  @override
  int get hashCode => Object.hash('between', _d(fromDay), _d(toDay));
}

/// Ngày thuần (UTC nửa đêm) của y/m/d, để so sánh và trừ ngày không bị lệch giờ mùa hè.
DateTime _d(DateTime x) => DateTime.utc(x.year, x.month, x.day);

/// Ngày lịch của [utc] theo múi giờ người xem.
DateTime _dayIn(DateTime utc, String tz) => _d(wallTime(utc, tz));

class SmartFolder {
  const SmartFolder({
    required this.id,
    required this.name,
    required this.rules,
    this.matchAll = true,
    this.icon = 'filter',
  });
  final String id, name, icon;
  final List<SmartRule> rules;

  /// true = mọi điều kiện, false = một trong các điều kiện.
  final bool matchAll;
}

bool noteMatches(
  NoteItem n,
  SmartRule r, {
  required DateTime nowUtc,
  required String tz,
}) {
  switch (r) {
    case TagRule(:final tagId):
      return n.tagIds.contains(tagId);
    case PinnedRule():
      return n.pinned;
    case ChecklistRule():
      // Suy từ nội dung: ghi chú khóa ẩn nội dung không được lộ qua thư mục.
      return n.hasChecklist && !cardHidesContent(n);
    case EditedWithinRule(:final days):
      final at = n.updatedAtUtc;
      if (days <= 0 || at == null) return false;
      final diff = _dayIn(nowUtc, tz).difference(_dayIn(at, tz)).inDays;
      return diff <= days - 1;
    case EditedBetweenRule(:final fromDay, :final toDay):
      final at = n.updatedAtUtc;
      if (at == null) return false;
      final day = _dayIn(at, tz);
      return !day.isBefore(_d(fromDay)) && !day.isAfter(_d(toDay));
  }
}

int _byEdited(NoteItem a, NoteItem b) {
  final x = a.updatedAtUtc, y = b.updatedAtUtc;
  if (x == null && y == null) return 0;
  if (x == null) return 1;
  if (y == null) return -1;
  return y.compareTo(x);
}

/// Ghi chú khớp thư mục: không có điều kiện thì không khớp gì; sắp theo lần sửa mới nhất trước (không có giờ sửa thì cuối).
List<NoteItem> runSmartFolder(
  List<NoteItem> notes,
  SmartFolder f, {
  required DateTime nowUtc,
  required String tz,
}) {
  if (f.rules.isEmpty) return const [];
  final hit = [
    for (final n in notes)
      if (f.matchAll
          ? f.rules.every((r) => noteMatches(n, r, nowUtc: nowUtc, tz: tz))
          : f.rules.any((r) => noteMatches(n, r, nowUtc: nowUtc, tz: tz)))
        n,
  ];
  return _stableSort(hit, _byEdited);
}

List<NoteItem> _stableSort(
  List<NoteItem> l,
  int Function(NoteItem, NoteItem) cmp,
) {
  final idx = {for (var i = 0; i < l.length; i++) l[i]: i};
  final out = List.of(l);
  out.sort((a, b) {
    final c = cmp(a, b);
    return c != 0 ? c : idx[a]!.compareTo(idx[b]!);
  });
  return out;
}

enum SmartFolderIssue { noRules, nameTooLong, badRange, badDays }

const smartFolderNameMax = 40;

SmartFolderIssue? validateSmartFolder({
  required String name,
  required List<SmartRule> rules,
}) {
  if (rules.isEmpty) return SmartFolderIssue.noRules;
  if (smartFolderName(name, fallback: '').runes.length > smartFolderNameMax) {
    return SmartFolderIssue.nameTooLong;
  }
  for (final r in rules) {
    if (r is EditedWithinRule && r.days <= 0) return SmartFolderIssue.badDays;
    if (r is EditedBetweenRule && _d(r.fromDay).isAfter(_d(r.toDay))) {
      return SmartFolderIssue.badRange;
    }
  }
  return null;
}

/// Tên để lưu: bỏ khoảng trắng thừa; rỗng thì dùng [fallback].
String smartFolderName(String typed, {String? fallback}) {
  final t = typed.trim().replaceAll(RegExp(r'\s+'), ' ');
  return t.isEmpty ? (fallback ?? StoredTexts.vi.smartFolderFallback) : t;
}

/// Bật/tắt một điều kiện (không trùng); không sửa danh sách gốc.
List<SmartRule> toggleRule(List<SmartRule> rules, SmartRule r) =>
    rules.contains(r)
    ? [
        for (final x in rules)
          if (x != r) x,
      ]
    : [...rules, r];

String _ymd(DateTime x) =>
    '${x.year.toString().padLeft(4, '0')}-${x.month.toString().padLeft(2, '0')}-${x.day.toString().padLeft(2, '0')}';

Map<String, Object?> _ruleToJson(SmartRule r) => switch (r) {
  TagRule(:final tagId) => {'type': 'tag', 'tagId': tagId},
  PinnedRule() => {'type': 'pinned'},
  ChecklistRule() => {'type': 'checklist'},
  EditedWithinRule(:final days) => {'type': 'within', 'days': days},
  EditedBetweenRule(:final fromDay, :final toDay) => {
    'type': 'between',
    'from': _ymd(fromDay),
    'to': _ymd(toDay),
  },
};

SmartRule? _ruleFromJson(Object? j) {
  if (j is! Map) return null;
  switch (j['type']) {
    case 'tag':
      final t = j['tagId'];
      return t is String && t.isNotEmpty ? TagRule(t) : null;
    case 'pinned':
      return const PinnedRule();
    case 'checklist':
      return const ChecklistRule();
    case 'within':
      final d = j['days'];
      return d is int ? EditedWithinRule(d) : null;
    case 'between':
      final a = j['from'] is String
              ? DateTime.tryParse(j['from'] as String)
              : null,
          b = j['to'] is String ? DateTime.tryParse(j['to'] as String) : null;
      return a != null && b != null ? EditedBetweenRule(a, b) : null;
  }
  return null;
}

Map<String, Object?> smartFolderToJson(SmartFolder f) => {
  'id': f.id,
  'name': f.name,
  'icon': f.icon,
  'matchAll': f.matchAll,
  'rules': [for (final r in f.rules) _ruleToJson(r)],
};

/// Đọc khoan dung: điều kiện lạ hoặc hỏng bị bỏ; thư mục không còn điều kiện nào hợp lệ thì trả null.
SmartFolder? smartFolderFromJson(Object? j) {
  if (j is! Map) return null;
  final id = j['id'], name = j['name'], raw = j['rules'];
  if (id is! String || id.isEmpty || name is! String || raw is! List) {
    return null;
  }
  final rules = [for (final r in raw) ?_ruleFromJson(r)];
  if (rules.isEmpty) return null;
  final icon = j['icon'];
  return SmartFolder(
    id: id,
    name: name,
    rules: rules,
    matchAll: j['matchAll'] != false,
    icon: icon is String && icon.isNotEmpty ? icon : 'filter',
  );
}

enum GallerySort { edited, name }

List<NoteItem> sortGallery(List<NoteItem> notes, GallerySort sort) =>
    _stableSort(
      notes,
      sort == GallerySort.edited
          ? _byEdited
          : (a, b) => foldText(a.title).text.compareTo(foldText(b.title).text),
    );

enum GalleryGroupKey { today, week, older, all }

class GalleryGroup {
  const GalleryGroup(this.key, this.notes);
  final GalleryGroupKey key;
  final List<NoteItem> notes;
}

/// Gom theo thời gian sửa (hôm nay, 7 ngày qua, cũ hơn) khi sắp theo ngày sửa; sắp theo tên thì một nhóm duy nhất. Bỏ nhóm rỗng.
List<GalleryGroup> galleryGroups(
  List<NoteItem> notes, {
  required GallerySort sort,
  required DateTime nowUtc,
  required String tz,
}) {
  final sorted = sortGallery(notes, sort);
  if (sorted.isEmpty) return const [];
  if (sort == GallerySort.name) {
    return [GalleryGroup(GalleryGroupKey.all, sorted)];
  }
  final today = _dayIn(nowUtc, tz);
  final by = {
    for (final k in [
      GalleryGroupKey.today,
      GalleryGroupKey.week,
      GalleryGroupKey.older,
    ])
      k: <NoteItem>[],
  };
  for (final n in sorted) {
    final at = n.updatedAtUtc;
    final diff = at == null ? 1 << 20 : today.difference(_dayIn(at, tz)).inDays;
    by[diff <= 0
            ? GalleryGroupKey.today
            : (diff <= 7 ? GalleryGroupKey.week : GalleryGroupKey.older)]!
        .add(n);
  }
  return [
    for (final e in by.entries)
      if (e.value.isNotEmpty) GalleryGroup(e.key, e.value),
  ];
}

/// Thẻ thư viện phải che nội dung: ghi chú khóa đã bị xóa xem trước.
bool cardHidesContent(NoteItem n) => n.locked && n.preview.isEmpty;
