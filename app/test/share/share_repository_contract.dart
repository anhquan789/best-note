import 'package:best_note/data/repositories/share_repository.dart';
import 'package:flutter_test/flutter_test.dart';

/// Bộ test hợp đồng cho mọi cài đặt `ShareRepository` (bản giả, sau này Firestore/Cloud Function): hai bản phải cư xử giống nhau.
void shareRepositoryContract(String name, ShareRepository Function() make) {
  group('ShareRepository hợp đồng — $name', () {
    test('trạng thái ban đầu: chưa có liên kết nào, không bị chặn', () async {
      final s = await make().load('n1');
      expect((s.member, s.public, s.blocked), (null, null, null));
    });

    test('createMemberLink idempotent: gọi lại trả cùng mã; load phản ánh', () async {
      final r = make();
      final a = await r.createMemberLink('n1');
      final b = await r.createMemberLink('n1');
      expect(a.code, b.code);
      expect(a.isPublic, isFalse);
      expect((await r.load('n1')).member!.code, a.code);
    });

    test('mã thành viên và công khai đủ mạnh (>= 22 ký tự) và khác nhau', () async {
      final r = make();
      final m = await r.createMemberLink('n1');
      final p = await r.enablePublic('n1');
      expect(m.code.length, greaterThanOrEqualTo(22));
      expect(p.code.length, greaterThanOrEqualTo(22));
      expect(p.isPublic, isTrue);
      expect(p.code, isNot(m.code));
    });

    test('enablePublic idempotent: đang bật thì trả lại đúng liên kết hiện có, không sinh mã mới', () async {
      final r = make();
      final a = await r.enablePublic('n1');
      final b = await r.enablePublic('n1');
      expect(b.code, a.code);
      expect((await r.load('n1')).public!.code, a.code);
    });

    test('tắt rồi bật lại ra mã MỚI; mã cũ chết (revoked), mã mới còn dùng được', () async {
      final r = make();
      final first = await r.enablePublic('n1');
      expect(await r.resolve(first.code), ShareResolve.active);
      await r.disablePublic('n1');
      expect((await r.load('n1')).public, isNull);
      expect(await r.resolve(first.code), ShareResolve.revoked);
      final second = await r.enablePublic('n1');
      expect(second.code, isNot(first.code));
      expect(await r.resolve(second.code), ShareResolve.active);
      expect(await r.resolve(first.code), ShareResolve.revoked, reason: 'mã đã thu hồi không bao giờ sống lại');
    });

    test('tắt khi đang tắt là không làm gì', () async {
      final r = make();
      await r.disablePublic('n1');
      expect((await r.load('n1')).public, isNull);
    });

    test('tắt công khai không động đến liên kết thành viên', () async {
      final r = make();
      final m = await r.createMemberLink('n1');
      await r.enablePublic('n1');
      await r.disablePublic('n1');
      expect(await r.resolve(m.code), ShareResolve.active);
      expect((await r.load('n1')).member!.code, m.code);
    });

    test('mã không tồn tại: notFound', () async {
      expect(await make().resolve('A' * 22), ShareResolve.notFound);
    });

    test('mỗi ghi chú một bộ liên kết riêng, mã không trùng giữa các ghi chú', () async {
      final r = make();
      final a = await r.enablePublic('n1');
      final b = await r.enablePublic('n2');
      expect(a.code, isNot(b.code));
      await r.disablePublic('n1');
      expect(await r.resolve(b.code), ShareResolve.active);
      expect((await r.load('n2')).public!.code, b.code);
    });

    test('nhiều lần bật/tắt liên tiếp: mọi mã đã thu hồi đều revoked và mọi mã khác nhau', () async {
      final r = make();
      final seen = <String>[];
      for (var i = 0; i < 25; i++) {
        seen.add((await r.enablePublic('n1')).code);
        await r.disablePublic('n1');
      }
      expect(seen.toSet().length, 25);
      for (final c in seen) {
        expect(await r.resolve(c), ShareResolve.revoked);
      }
    });
  });
}
