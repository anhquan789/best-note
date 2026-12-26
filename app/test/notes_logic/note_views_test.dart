import 'package:best_note/core/utils/note_time.dart';
import 'package:best_note/data/models/note.dart';
import 'package:best_note/data/notes/note_views.dart';
import 'package:flutter_test/flutter_test.dart';

const vn = 'Asia/Ho_Chi_Minh';
const u = NoteUser('Quân Phạm', 'Q', 0);

NoteItem n(String id, String title, {DateTime? at, bool pinned = false, List<String> tags = const [], bool check = false, bool locked = false, String preview = 'nội dung'}) => NoteItem(
    id: id, title: title, preview: preview, time: NoteTime.none, pinned: pinned, folderId: '', tagIds: tags, by: u, collab: 0, colorIndex: 0, updatedAtUtc: at, hasChecklist: check, locked: locked);

// "Bây giờ" = 2026-12-05 09:00 giờ Việt Nam = 02:00 UTC.
final now = DateTime.utc(2026, 12, 5, 2);

/// Giờ Việt Nam [h]:[m] của ngày [d] tháng 12/2026, đổi sang UTC.
DateTime vnTime(int d, int h, [int m = 0]) => DateTime.utc(2026, 12, d, h, m).subtract(const Duration(hours: 7));

/// SCR-NOTE-SMART và SCR-NOTE-GALLERY: logic thuần.
void main() {
  group('điều kiện thư mục thông minh', () {
    test('thẻ: khớp khi ghi chú có thẻ đó', () {
      expect(noteMatches(n('a', 'A', tags: ['t1', 't2']), const TagRule('t2'), nowUtc: now, tz: vn), isTrue);
      expect(noteMatches(n('a', 'A', tags: ['t1']), const TagRule('t2'), nowUtc: now, tz: vn), isFalse);
      expect(noteMatches(n('a', 'A'), const TagRule('t1'), nowUtc: now, tz: vn), isFalse);
    });
    test('ghim và checklist', () {
      expect(noteMatches(n('a', 'A', pinned: true), const PinnedRule(), nowUtc: now, tz: vn), isTrue);
      expect(noteMatches(n('a', 'A'), const PinnedRule(), nowUtc: now, tz: vn), isFalse);
      expect(noteMatches(n('a', 'A', check: true), const ChecklistRule(), nowUtc: now, tz: vn), isTrue);
      expect(noteMatches(n('a', 'A'), const ChecklistRule(), nowUtc: now, tz: vn), isFalse);
    });
    test('sửa trong 7 ngày: tính theo NGÀY LỊCH của người xem (gồm hôm nay), không theo 168 giờ', () {
      // Hôm nay 05/12; 7 ngày gần nhất = 29/11 đến 05/12.
      expect(noteMatches(n('a', 'A', at: vnTime(5, 0, 1).subtract(const Duration(days: 6))), const EditedWithinRule(7), nowUtc: now, tz: vn), isTrue, reason: '29/11 00:01 vẫn thuộc ngày thứ 7');
      expect(noteMatches(n('a', 'A', at: vnTime(5, 0, 0).subtract(const Duration(days: 6, minutes: 1))), const EditedWithinRule(7), nowUtc: now, tz: vn), isFalse, reason: '28/11 23:59 là ngày thứ 8');
      expect(noteMatches(n('a', 'A', at: vnTime(5, 8)), const EditedWithinRule(1), nowUtc: now, tz: vn), isTrue);
      expect(noteMatches(n('a', 'A', at: vnTime(4, 23, 59)), const EditedWithinRule(1), nowUtc: now, tz: vn), isFalse);
    });
    test('múi giờ quyết định ngày: 23:30 UTC ngày 4/12 là 06:30 ngày 5/12 ở Việt Nam nhưng vẫn là 4/12 ở UTC', () {
      final at = DateTime.utc(2026, 12, 4, 23, 30);
      expect(noteMatches(n('a', 'A', at: at), const EditedWithinRule(1), nowUtc: now, tz: vn), isTrue);
      expect(noteMatches(n('a', 'A', at: at), const EditedWithinRule(1), nowUtc: now, tz: 'UTC'), isFalse);
    });
    test('khoảng ngày: gồm cả hai đầu theo lịch người xem', () {
      final r = EditedBetweenRule(DateTime(2026, 12, 1), DateTime(2026, 12, 3));
      expect(noteMatches(n('a', 'A', at: vnTime(1, 0, 0)), r, nowUtc: now, tz: vn), isTrue);
      expect(noteMatches(n('a', 'A', at: vnTime(3, 23, 59)), r, nowUtc: now, tz: vn), isTrue);
      expect(noteMatches(n('a', 'A', at: vnTime(4, 0, 0)), r, nowUtc: now, tz: vn), isFalse);
      expect(noteMatches(n('a', 'A', at: vnTime(30, 12).subtract(const Duration(days: 30))), r, nowUtc: now, tz: vn), isFalse);
    });
    test('không có giờ sửa thì không khớp điều kiện theo ngày', () {
      expect(noteMatches(n('a', 'A'), const EditedWithinRule(7), nowUtc: now, tz: vn), isFalse);
      expect(noteMatches(n('a', 'A'), EditedBetweenRule(DateTime(2026, 1, 1), DateTime(2026, 12, 31)), nowUtc: now, tz: vn), isFalse);
    });
    test('điều kiện so sánh theo giá trị', () {
      expect(const TagRule('t1') == const TagRule('t1'), isTrue);
      expect(const TagRule('t1') == const TagRule('t2'), isFalse);
      expect(const EditedWithinRule(7) == const EditedWithinRule(7), isTrue);
      expect(const PinnedRule() == const ChecklistRule(), isFalse);
      expect(EditedBetweenRule(DateTime(2026, 12, 1), DateTime(2026, 12, 3)) == EditedBetweenRule(DateTime(2026, 12, 1), DateTime(2026, 12, 3)), isTrue);
    });
  });

  group('chạy thư mục thông minh', () {
    final all = [
      n('a', 'A', tags: ['t1'], pinned: true, at: vnTime(5, 8), check: true),
      n('b', 'B', tags: ['t1'], at: vnTime(1, 8)),
      n('c', 'C', pinned: true, at: vnTime(4, 9)),
      n('d', 'D', check: true),
    ];
    List<String> ids(SmartFolder f) => runSmartFolder(all, f, nowUtc: now, tz: vn).map((e) => e.id).toList();
    SmartFolder f(List<SmartRule> r, {bool all = true}) => SmartFolder(id: 'f', name: 'F', rules: r, matchAll: all);

    test('tất cả điều kiện (AND): thẻ t1 và ghim', () => expect(ids(f(const [TagRule('t1'), PinnedRule()])), ['a']));
    test('một trong các điều kiện (OR): thẻ t1 hoặc ghim; sắp theo lần sửa mới nhất, không có giờ sửa thì cuối', () => expect(ids(f(const [TagRule('t1'), PinnedRule()], all: false)), ['a', 'c', 'b']));
    test('không có điều kiện: không khớp gì (kể cả OR)', () {
      expect(ids(f(const [])), isEmpty);
      expect(ids(f(const [], all: false)), isEmpty);
    });
    test('một điều kiện không khớp ghi chú nào: rỗng', () => expect(ids(f(const [TagRule('khong-co')])), isEmpty));
    test('ghi chú không bị chuyển đi, danh sách gốc không đổi', () {
      final before = all.map((e) => e.id).toList();
      runSmartFolder(all, f(const [PinnedRule()]), nowUtc: now, tz: vn);
      expect(all.map((e) => e.id).toList(), before);
    });
    test('ghi chú khóa ẩn nội dung KHÔNG khớp điều kiện suy từ nội dung (checklist) — không lộ qua thư mục', () {
      final locked = n('l', 'Bí mật', locked: true, preview: '', check: false);
      expect(noteMatches(locked, const ChecklistRule(), nowUtc: now, tz: vn), isFalse);
    });
    test('ghi chú khóa vẫn khớp điều kiện không đọc nội dung (ghim, thẻ) nhưng thẻ xem trước vẫn bị che', () {
      final locked = n('l', 'Bí mật', locked: true, preview: '', pinned: true);
      final r = runSmartFolder([locked], f(const [PinnedRule()]), nowUtc: now, tz: vn);
      expect(r.length, 1);
      expect(cardHidesContent(r.first), isTrue);
      expect(r.first.preview, isEmpty);
    });
  });

  group('kiểm tra khi tạo thư mục', () {
    test('thiếu điều kiện: noRules', () => expect(validateSmartFolder(name: 'X', rules: const []), SmartFolderIssue.noRules));
    test('tên quá 40 ký tự (sau khi bỏ khoảng trắng): nameTooLong; đúng 40 thì được', () {
      expect(validateSmartFolder(name: 'a' * 41, rules: const [PinnedRule()]), SmartFolderIssue.nameTooLong);
      expect(validateSmartFolder(name: '  ${'a' * 40}  ', rules: const [PinnedRule()]), isNull);
    });
    test('tên rỗng vẫn hợp lệ (dùng tên mặc định)', () {
      expect(validateSmartFolder(name: '   ', rules: const [PinnedRule()]), isNull);
      expect(smartFolderName('   '), 'Thư mục thông minh');
      expect(smartFolderName('  Việc   cần làm '), 'Việc cần làm');
    });
    test('khoảng ngày ngược (từ sau đến) và số ngày không dương: badRange, badDays', () {
      expect(validateSmartFolder(name: 'X', rules: [EditedBetweenRule(DateTime(2026, 12, 5), DateTime(2026, 12, 1))]), SmartFolderIssue.badRange);
      expect(validateSmartFolder(name: 'X', rules: const [EditedWithinRule(0)]), SmartFolderIssue.badDays);
      expect(validateSmartFolder(name: 'X', rules: const [EditedWithinRule(-3)]), SmartFolderIssue.badDays);
    });
    test('bật/tắt điều kiện: không trùng, không sửa danh sách gốc', () {
      const base = <SmartRule>[PinnedRule()];
      final added = toggleRule(base, const TagRule('t1'));
      expect(added.length, 2);
      expect(base.length, 1);
      expect(toggleRule(added, const TagRule('t1')).length, 1);
      expect(toggleRule(toggleRule(const [], const PinnedRule()), const PinnedRule()), isEmpty);
    });
  });

  group('lưu và đọc thư mục thông minh', () {
    test('khứ hồi đủ mọi loại điều kiện', () {
      final f = SmartFolder(id: 's1', name: 'Việc', rules: [const TagRule('t1'), const PinnedRule(), const ChecklistRule(), const EditedWithinRule(7), EditedBetweenRule(DateTime(2026, 12, 1), DateTime(2026, 12, 3))], matchAll: false, icon: 'checklist');
      final back = smartFolderFromJson(smartFolderToJson(f))!;
      expect((back.id, back.name, back.matchAll, back.icon), ('s1', 'Việc', false, 'checklist'));
      expect(back.rules, f.rules);
    });
    test('điều kiện lạ bị bỏ, còn lại giữ; không còn điều kiện nào thì null', () {
      final j = {'id': 'x', 'name': 'X', 'matchAll': true, 'rules': [{'type': 'pinned'}, {'type': 'la-hoang'}, 'rac', {'type': 'tag'}]};
      final f = smartFolderFromJson(j)!;
      expect(f.rules, const [PinnedRule()], reason: 'thẻ thiếu mã cũng bị bỏ');
      expect(smartFolderFromJson({'id': 'x', 'name': 'X', 'rules': [{'type': 'la'}]}), isNull);
    });
    test('dữ liệu hỏng: null, không sập', () {
      for (final bad in [null, 5, 'x', <Object?>[], {'id': 1}, {'id': 'a', 'name': 'b'}]) {
        expect(smartFolderFromJson(bad), isNull, reason: '$bad');
      }
    });
  });

  group('chế độ thư viện', () {
    final all = [
      n('a', 'Zeta', at: vnTime(5, 8)),
      n('b', 'đào', at: vnTime(3, 8)),
      n('c', 'Alpha', at: vnTime(4, 8)),
      n('d', 'Cũ', at: vnTime(5, 8).subtract(const Duration(days: 40))),
      n('e', 'Không giờ'),
    ];
    test('sắp theo ngày sửa: mới nhất trước, không có giờ cuối', () => expect(sortGallery(all, GallerySort.edited).map((e) => e.id).toList(), ['a', 'c', 'b', 'd', 'e']));
    test('sắp theo tên A–Z không phân biệt dấu và hoa thường', () => expect(sortGallery(all, GallerySort.name).map((e) => e.title).toList(), ['Alpha', 'Cũ', 'đào', 'Không giờ', 'Zeta']));
    test('không đổi danh sách gốc', () {
      final before = all.map((e) => e.id).toList();
      sortGallery(all, GallerySort.name);
      expect(all.map((e) => e.id).toList(), before);
    });
    test('nhóm theo thời gian: hôm nay, 7 ngày qua, cũ hơn (kể cả không có giờ); bỏ nhóm rỗng', () {
      final g = galleryGroups(all, sort: GallerySort.edited, nowUtc: now, tz: vn);
      expect(g.map((e) => e.key).toList(), [GalleryGroupKey.today, GalleryGroupKey.week, GalleryGroupKey.older]);
      expect(g[0].notes.map((e) => e.id).toList(), ['a']);
      expect(g[1].notes.map((e) => e.id).toList(), ['c', 'b']);
      expect(g[2].notes.map((e) => e.id).toList(), ['d', 'e']);
    });
    test('ranh giới "hôm nay" theo múi giờ người xem', () {
      final edge = [n('x', 'X', at: DateTime.utc(2026, 12, 4, 23, 30)), n('y', 'Y', at: DateTime.utc(2026, 12, 4, 16, 59))];
      final g = galleryGroups(edge, sort: GallerySort.edited, nowUtc: now, tz: vn);
      expect(g.first.key, GalleryGroupKey.today);
      expect(g.first.notes.map((e) => e.id).toList(), ['x']);
      expect(g.last.key, GalleryGroupKey.week);
    });
    test('sắp theo tên: một nhóm duy nhất', () {
      final g = galleryGroups(all, sort: GallerySort.name, nowUtc: now, tz: vn);
      expect(g.length, 1);
      expect(g.single.key, GalleryGroupKey.all);
      expect(g.single.notes.length, 5);
    });
    test('không có ghi chú: không có nhóm', () => expect(galleryGroups(const [], sort: GallerySort.edited, nowUtc: now, tz: vn), isEmpty));
    test('thẻ của ghi chú khóa ẩn xem trước phải che nội dung; ghi chú thường không', () {
      expect(cardHidesContent(n('l', 'L', locked: true, preview: '')), isTrue);
      expect(cardHidesContent(n('l', 'L', locked: true, preview: 'cho xem')), isFalse);
      expect(cardHidesContent(n('l', 'L')), isFalse);
    });
  });
}
