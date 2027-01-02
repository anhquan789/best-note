import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/versions/version_history.dart';
import 'package:flutter_test/flutter_test.dart';

const vn = 'Asia/Ho_Chi_Minh';
DocBlock b(String id, String text, {DocBlockKind kind = DocBlockKind.paragraph}) => DocBlock(id: id, kind: kind, text: text);
NoteDocument doc(String title, List<DocBlock> blocks, {int revision = 1}) => NoteDocument(id: 'n1', title: title, blocks: blocks, revision: revision);

final t0 = DateTime.utc(2026, 12, 1, 16); // 23:00 giờ VN, ngày 1/12

List<DocVersion> sample() => [
      DocVersion(id: 'v1', createdAt: t0, authorId: 'u1', doc: doc('Họp', [b('a', 'bản một')], revision: 1)),
      DocVersion(id: 'v2', createdAt: t0.add(const Duration(hours: 2)), authorId: 'u2', doc: doc('Họp', [b('a', 'bản một'), b('b', 'thêm'), b('c', 'nữa')], revision: 2)), // 01:00 ngày 2/12
      DocVersion(id: 'v3', createdAt: t0.add(const Duration(hours: 3)), authorId: 'u1', doc: doc('Họp kế hoạch', [b('a', 'bản ba'), b('c', 'nữa')], revision: 3), name: 'Bản gửi khách'),
    ];

void main() {
  group('normalizeVersionName', () {
    test('rỗng/khoảng trắng/null → null (không có tên)', () {
      expect(normalizeVersionName(null), isNull);
      expect(normalizeVersionName(''), isNull);
      expect(normalizeVersionName('   \n '), isNull);
    });
    test('cắt khoảng trắng hai đầu, xuống dòng thành dấu cách', () {
      expect(normalizeVersionName('  Bản chốt '), 'Bản chốt');
      expect(normalizeVersionName('Bản\nchốt'), 'Bản chốt');
    });
    test('tối đa $versionNameMax ký tự (ký tự người dùng thấy, không cắt đôi cặp thay thế)', () {
      expect(versionNameMax, 40);
      expect(normalizeVersionName('a' * 50)!.runes.length, 40);
      expect(normalizeVersionName('確' * 45)!.runes.length, 40);
      expect(normalizeVersionName('😀' * 41), '😀' * 40);
      expect(normalizeVersionName('Bản chốt cuối cùng'), 'Bản chốt cuối cùng');
    });
  });

  group('renameVersion', () {
    test('chỉ đổi tên đúng một phiên bản; nội dung, số bản, thời gian, tác giả giữ nguyên (cùng tham chiếu tài liệu)', () {
      final h = sample();
      final r = renameVersion(h, 'v2', '  Trước khi họp ')!;
      expect(r.map((v) => v.name), [null, 'Trước khi họp', 'Bản gửi khách']);
      expect(identical(r[1].doc, h[1].doc), isTrue);
      expect((r[1].doc.revision, r[1].createdAt, r[1].authorId, r[1].restoredFromId), (2, h[1].createdAt, 'u2', null));
      expect(identical(r[0], h[0]) && identical(r[2], h[2]), isTrue);
    });
    test('tên rỗng xóa tên; không sửa danh sách gốc; id lạ → null', () {
      final h = sample();
      expect(renameVersion(h, 'v3', '  ')![2].name, isNull);
      expect(h[2].name, 'Bản gửi khách');
      expect(renameVersion(h, 'khong-co', 'x'), isNull);
    });
    test('tên quá dài bị cắt còn $versionNameMax ký tự', () {
      expect(renameVersion(sample(), 'v1', 'x' * 100)![0].name!.length, 40);
    });
    test('khôi phục từ phiên bản có tên: bản mới KHÔNG thừa hưởng tên', () {
      final r = restoreVersion(sample(), 'v3', now: DateTime.utc(2026, 12, 3), newId: () => 'moi', actorId: 'u9')!;
      expect(r.restored.name, isNull);
    });
  });

  group('so sánh hai phiên bản (kể cả tiếng Nhật, bất kể thứ tự đối số)', () {
    final ja = [
      DocVersion(id: 'a', createdAt: t0, authorId: 'u1', doc: doc('会議', [b('1', '予算を決める'), b('2', '資料を送る')])),
      DocVersion(id: 'b', createdAt: t0.add(const Duration(days: 1)), authorId: 'u2', doc: doc('定例会議', [b('1', '予算を決定する'), b('3', '日程を調整する')])),
    ];
    test('thêm / xóa / đổi khối và tiêu đề', () {
      final d = compareVersions(ja, 'a', 'b')!;
      expect((d.added, d.removed, d.changed, d.titleChanged), (1, 1, 1, true));
    });
    test('đổi chỗ đối số vẫn từ cũ tới mới', () {
      final d = compareVersions(ja, 'b', 'a')!;
      expect((d.added, d.removed, d.changed), (1, 1, 1));
    });
    test('cùng một phiên bản: không khác biệt', () => expect(compareVersions(ja, 'a', 'a')!.isEmpty, isTrue));
  });

  group('scrubPoints (thang thời gian)', () {
    test('rỗng → rỗng', () => expect(scrubPoints(const [], tz: vn), isEmpty));
    test('theo thứ tự thời gian tăng dần, chỉ số liên tục, bất kể thứ tự đầu vào', () {
      final p = scrubPoints(sample().reversed.toList(), tz: vn);
      expect(p.map((x) => x.version.id), ['v1', 'v2', 'v3']);
      expect(p.map((x) => x.index), [0, 1, 2]);
    });
    test('độ lớn thay đổi: bản đầu = số khối; các bản sau = số khối thêm + xóa + đổi so với bản liền trước', () {
      final p = scrubPoints(sample(), tz: vn);
      expect(p[0].delta, 1);
      expect(p[1].delta, 2, reason: 'thêm b, c');
      expect(p[2].delta, 2, reason: 'đổi a, xóa b');
    });
    test('đánh dấu bản đầu tiên của mỗi ngày theo múi giờ người xem (23:00 và 01:00 hôm sau là hai ngày)', () {
      final p = scrubPoints(sample(), tz: vn);
      expect(p.map((x) => x.startsDay), [true, true, false]);
      final utc = scrubPoints(sample(), tz: 'UTC');
      expect(utc.map((x) => x.startsDay), [true, false, false], reason: 'theo UTC cả ba cùng một ngày');
    });
    test('mang theo tên phiên bản', () => expect(scrubPoints(sample(), tz: vn).last.version.name, 'Bản gửi khách'));
  });
}
