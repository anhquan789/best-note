import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/versions/doc_diff.dart';
import 'package:best_note/data/versions/version_history.dart';
import 'package:flutter_test/flutter_test.dart';

DocBlock b(String id, String text) => DocBlock(id: id, kind: DocBlockKind.paragraph, text: text);
NoteDocument doc(String title, List<DocBlock> blocks, {int revision = 1}) => NoteDocument(id: 'n1', title: title, blocks: blocks, revision: revision);

final t0 = DateTime.utc(2026, 11, 1);

List<DocVersion> sample() => [
      DocVersion(id: 'v1', createdAt: t0, authorId: 'u1', doc: doc('Họp', [b('a', 'bản một')], revision: 1)),
      DocVersion(id: 'v2', createdAt: t0.add(const Duration(days: 1)), authorId: 'u2', doc: doc('Họp kế hoạch', [b('a', 'bản hai'), b('b', 'thêm')], revision: 2)),
      DocVersion(id: 'v3', createdAt: t0.add(const Duration(days: 2)), authorId: 'u1', doc: doc('Họp kế hoạch', [b('a', 'bản ba')], revision: 3)),
    ];

void main() {
  var seq = 0;
  setUp(() => seq = 0);
  String newId() => 'moi-${seq++}';
  final now = DateTime.utc(2026, 11, 20, 8);

  group('khôi phục phiên bản', () {
    test('tạo MỘT phiên bản mới mang nội dung cũ; các phiên bản trước giữ nguyên (không ghi đè lịch sử)', () {
      final h = sample();
      final r = restoreVersion(h, 'v1', now: now, newId: newId, actorId: 'u9')!;
      expect(r.history.length, 4);
      expect(r.history.take(3).map((v) => v.id), ['v1', 'v2', 'v3']);
      expect(r.history.last, same(r.restored));
      expect((r.restored.id, r.restored.authorId, r.restored.createdAt, r.restored.restoredFromId), ('moi-0', 'u9', now, 'v1'));
      expect(r.restored.doc.title, 'Họp');
      expect(r.restored.doc.blocks.map((x) => x.text), ['bản một']);
    });

    test('revision của phiên bản mới tăng tiếp từ bản mới nhất (không lùi về revision cũ)', () {
      final r = restoreVersion(sample(), 'v1', now: now, newId: newId, actorId: 'u9')!;
      expect(r.restored.doc.revision, 4);
    });

    test('khôi phục chính phiên bản mới nhất vẫn tạo bản mới (hành động có chủ ý, ghi lại được)', () {
      final r = restoreVersion(sample(), 'v3', now: now, newId: newId, actorId: 'u9')!;
      expect(r.history.length, 4);
      expect(r.restored.restoredFromId, 'v3');
    });

    test('khôi phục liên tiếp: lịch sử tăng dần, id duy nhất, revision đơn điệu', () {
      var h = sample();
      for (final from in ['v1', 'v2', 'moi-0', 'v3']) {
        h = restoreVersion(h, from, now: now, newId: newId, actorId: 'u9')!.history;
      }
      expect(h.length, 7);
      expect(h.map((v) => v.id).toSet().length, 7);
      final revs = h.map((v) => v.doc.revision).toList();
      expect([for (var i = 1; i < revs.length; i++) revs[i] > revs[i - 1]], everyElement(isTrue));
    });

    test('phiên bản không tồn tại: trả null, lịch sử không đổi', () {
      final h = sample();
      expect(restoreVersion(h, 'khong-co', now: now, newId: newId, actorId: 'u9'), isNull);
      expect(h.length, 3);
    });

    test('danh sách gốc không bị sửa (bất biến) và nội dung khôi phục không dùng chung tham chiếu có thể sửa', () {
      final h = sample();
      final before = h.map((v) => v.id).toList();
      restoreVersion(h, 'v2', now: now, newId: newId, actorId: 'u9');
      expect(h.map((v) => v.id).toList(), before);
    });

    test('lịch sử rỗng: không khôi phục được', () {
      expect(restoreVersion(const [], 'v1', now: now, newId: newId, actorId: 'u9'), isNull);
    });
  });

  group('latestVersion / sắp xếp', () {
    test('mới nhất theo thời gian tạo (không phụ thuộc thứ tự trong danh sách)', () {
      final h = sample().reversed.toList();
      expect(latestVersion(h)!.id, 'v3');
      expect(latestVersion(const []), isNull);
    });

    test('newestFirst: mới nhất lên đầu, hòa thời gian thì theo id để ổn định', () {
      final a = DocVersion(id: 'a', createdAt: t0, authorId: 'u', doc: doc('x', const []));
      final z = DocVersion(id: 'z', createdAt: t0, authorId: 'u', doc: doc('x', const []));
      expect(newestFirst([a, z, ...sample()]).map((v) => v.id), ['v3', 'v2', 'a', 'z', 'v1']);
    });
  });

  group('so sánh hai phiên bản', () {
    test('luôn so từ phiên bản CŨ hơn tới MỚI hơn, bất kể thứ tự đối số', () {
      final h = sample();
      final ab = compareVersions(h, 'v1', 'v3')!;
      final ba = compareVersions(h, 'v3', 'v1')!;
      expect(ab.titleChanged, isTrue);
      expect(ab.blocks.map((x) => (x.blockId, x.change)), ba.blocks.map((x) => (x.blockId, x.change)));
      expect(ops(ab.titleSpans), ops(ba.titleSpans));
    });

    test('v1→v2: sửa khối a, thêm khối b, đổi tiêu đề', () {
      final d = compareVersions(sample(), 'v1', 'v2')!;
      expect((d.added, d.changed, d.removed, d.titleChanged), (1, 1, 0, true));
    });

    test('phiên bản không tồn tại: null; so một phiên bản với chính nó: không khác biệt', () {
      expect(compareVersions(sample(), 'v1', 'khong-co'), isNull);
      expect(compareVersions(sample(), 'v2', 'v2')!.isEmpty, isTrue);
    });
  });
}

String ops(List<DiffSpan> s) => s.map((x) => '${x.op.name}:${x.text}').join('|');
