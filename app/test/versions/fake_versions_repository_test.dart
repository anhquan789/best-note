import 'package:best_note/data/fake/fake_versions_repository.dart';
import 'package:best_note/data/repositories/versions_repository.dart';
import 'package:best_note/data/versions/version_history.dart';
import 'package:flutter_test/flutter_test.dart';

/// Hợp đồng của kho phiên bản (bản giả): lịch sử mẫu ổn định, khôi phục tạo bản mới và KHÔNG mất lịch sử.
void main() {
  final now = DateTime.utc(2026, 12, 4, 9);
  FakeVersionsRepository make() {
    var n = 0;
    return FakeVersionsRepository(now: () => now, newId: () => 'new-${n++}');
  }

  group('lịch sử mẫu', () {
    test('có 5 phiên bản, id khác nhau, thời gian tăng dần, revision tăng dần, mỗi bản có tác giả', () {
      final h = FakeVersionsRepository.sampleHistory('n1');
      expect(h, hasLength(5));
      expect(h.map((v) => v.id).toSet(), hasLength(5));
      for (var i = 1; i < h.length; i++) {
        expect(h[i].createdAt.isAfter(h[i - 1].createdAt), isTrue);
        expect(h[i].doc.revision, greaterThan(h[i - 1].doc.revision));
      }
      expect(h.every((v) => v.authorId.isNotEmpty && v.restoredFromId == null), isTrue);
    });

    test('ổn định theo ghi chú: cùng id cho cùng ghi chú, khác id cho ghi chú khác, nội dung mang id ghi chú', () {
      final a = FakeVersionsRepository.sampleHistory('n1'), b = FakeVersionsRepository.sampleHistory('n1'), c = FakeVersionsRepository.sampleHistory('n2');
      expect(a.map((v) => v.id), b.map((v) => v.id));
      expect(a.first.id, isNot(c.first.id));
      expect(a.every((v) => v.doc.id == 'n1'), isTrue);
    });

    test('các phiên bản khác nhau về nội dung (để so sánh có ý nghĩa)', () {
      final h = FakeVersionsRepository.sampleHistory('n1');
      expect(compareVersions(h, h.first.id, h.last.id)!.isEmpty, isFalse);
    });
  });

  group('history', () {
    test('trả về lịch sử mẫu cho ghi chú chưa có lịch sử', () async {
      expect(await make().history('n1'), hasLength(5));
    });
    test('dùng dữ liệu đã nạp nếu có', () async {
      final seed = FakeVersionsRepository.sampleHistory('x').take(2).toList();
      expect(await FakeVersionsRepository(seed: {'x': seed}).history('x'), hasLength(2));
    });
  });

  group('restore', () {
    test('tạo phiên bản mới mang nội dung bản cũ, đánh dấu restoredFromId, tác giả là người khôi phục, revision tăng tiếp', () async {
      final r = make();
      final before = await r.history('n1');
      final src = newestFirst(before)[3];
      final v = await r.restore('n1', src.id, actorId: 'u2');
      expect(v.id, 'new-0');
      expect((v.restoredFromId, v.authorId, v.createdAt), (src.id, 'u2', now));
      expect(v.doc.blocks.map((b) => b.text), src.doc.blocks.map((b) => b.text));
      expect(v.doc.revision, before.map((x) => x.doc.revision).reduce((a, b) => a > b ? a : b) + 1);
    });

    test('KHÔNG mất lịch sử: số bản tăng một, mọi bản cũ còn nguyên (kể cả bản hiện tại trước khi khôi phục)', () async {
      final r = make();
      final before = await r.history('n1');
      await r.restore('n1', before.first.id, actorId: 'u1');
      final after = await r.history('n1');
      expect(after, hasLength(before.length + 1));
      expect(after.map((v) => v.id), containsAll(before.map((v) => v.id)));
      expect(newestFirst(after).first.restoredFromId, before.first.id, reason: 'bản mới nhất là bản vừa khôi phục');
    });

    test('khôi phục liên tiếp hai lần tạo hai bản mới khác nhau', () async {
      final r = make();
      final h = await r.history('n1');
      final a = await r.restore('n1', h[1].id, actorId: 'u1');
      final b = await r.restore('n1', h[2].id, actorId: 'u1');
      expect(a.id, isNot(b.id));
      expect(b.doc.revision, a.doc.revision + 1);
      expect(await r.history('n1'), hasLength(h.length + 2));
    });

    test('phiên bản không tồn tại → notFound và lịch sử không đổi', () async {
      final r = make();
      await expectLater(r.restore('n1', 'khong-co', actorId: 'u1'), throwsA(isA<VersionException>().having((e) => e.error, 'error', VersionError.notFound)));
      expect(await r.history('n1'), hasLength(5));
    });

    test('lịch sử của ghi chú này không lẫn sang ghi chú khác', () async {
      final r = make();
      await r.restore('n1', (await r.history('n1')).first.id, actorId: 'u1');
      expect(await r.history('n2'), hasLength(5));
    });
  });
}
