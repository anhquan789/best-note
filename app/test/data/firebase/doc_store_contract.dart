import 'package:best_note/data/firebase/doc_store.dart';
import 'package:flutter_test/flutter_test.dart';

/// Hợp đồng chung của [DocStore]: chạy cho bản trong bộ nhớ (mọi lần chạy) và bản Emulator (job CI `emulator`).
/// [fresh] trả kho mới tinh, độc lập (Emulator: dùng tiền tố đường dẫn ngẫu nhiên).
void docStoreContract(String name, Future<DocStore> Function() fresh, {Object? skip}) {
  group('DocStore hợp đồng — $name', () {
    late DocStore s;
    late String root;
    var n = 0;
    setUp(() async {
      s = await fresh();
      root = 'workspaces/w${DateTime.now().microsecondsSinceEpoch}_${n++}';
    });

    test('mảng lồng trực tiếp trong mảng bị từ chối (DocInvalid) như Firestore; mảng trong bản đồ trong mảng thì được', () async {
      await expectLater(s.commit([DocWrite.set('$root/folders/n', {'x': [[1]]})]), throwsA(isA<DocInvalid>()));
      expect(await s.get('$root/folders/n'), isNull);
      await s.commit([DocWrite.set('$root/folders/ok', {'x': [{'y': [1]}]})]);
      expect(await s.get('$root/folders/ok'), isNotNull);
    });

    test('get tài liệu chưa có: null', () async {
      expect(await s.get('$root/folders/nope'), isNull);
    });

    test('set rồi get: đủ kiểu giá trị (chuỗi, số, bool, null, mảng, bản đồ)', () async {
      await s.commit([DocWrite.set('$root/folders/a', {'name': 'Việc', 'colorIndex': 3, 'ok': true, 'none': null, 'ids': ['x', 'y'], 'm': {'k': 1}})]);
      final d = (await s.get('$root/folders/a'))!;
      expect(d['name'], 'Việc');
      expect(d['colorIndex'], 3);
      expect(d['ok'], true);
      expect(d.containsKey('none'), true);
      expect(d['none'], isNull);
      expect(d['ids'], ['x', 'y']);
      expect(d['m'], {'k': 1});
    });

    test('set merge giữ trường cũ; set không merge thay cả tài liệu', () async {
      await s.commit([DocWrite.set('$root/folders/a', {'name': 'A', 'colorIndex': 1})]);
      await s.commit([DocWrite.set('$root/folders/a', {'name': 'B'})]);
      expect(await s.get('$root/folders/a'), {'name': 'B', 'colorIndex': 1});
      await s.commit([DocWrite.set('$root/folders/a', {'name': 'C'}, merge: false)]);
      expect(await s.get('$root/folders/a'), {'name': 'C'});
    });

    test('serverTimestamp do kho đặt: là DateTime UTC gần bây giờ', () async {
      await s.commit([DocWrite.set('$root/folders/a', {'updatedAt': serverTimestamp})]);
      final t = (await s.get('$root/folders/a'))!['updatedAt'] as DateTime;
      expect(t.isUtc, true);
      expect(t.difference(DateTime.now().toUtc()).abs(), lessThan(const Duration(minutes: 2)));
    });

    test('commit nhiều ghi: áp dụng tất cả', () async {
      await s.commit([
        DocWrite.set('$root/folders/a', {'name': 'A'}),
        DocWrite.set('$root/folders/b', {'name': 'B'}),
      ]);
      expect((await s.get('$root/folders/a'))!['name'], 'A');
      expect((await s.get('$root/folders/b'))!['name'], 'B');
    });

    test('where: lọc theo bằng, kể cả null; chỉ trong đúng bộ sưu tập', () async {
      await s.commit([
        DocWrite.set('$root/notes/n1', {'folderId': 'f1'}),
        DocWrite.set('$root/notes/n2', {'folderId': 'f2'}),
        DocWrite.set('$root/notes/n3', {'folderId': 'f1'}),
        DocWrite.set('$root/notes/n4', {'folderId': null}),
        DocWrite.set('$root/folders/f1', {'folderId': 'f1'}),
      ]);
      final r = await s.where('$root/notes', 'folderId', 'f1');
      expect(r.map((e) => e.id).toList()..sort(), ['n1', 'n3']);
      expect(r.first.path, startsWith('$root/notes/'));
      expect((await s.where('$root/notes', 'folderId', null)).map((e) => e.id), ['n4']);
      expect(await s.where('$root/notes', 'folderId', 'zzz'), isEmpty);
    });

    test('pageByUpdated: duyệt hết theo (updatedAt, mã tài liệu), mọi trang liền nhau, không sót không trùng, kể cả khi nhiều tài liệu cùng giờ', () async {
      // Cùng một commit = cùng giờ máy chủ: buộc con trỏ phải phá hòa bằng mã tài liệu.
      await s.commit([for (final id in ['e', 'b', 'd', 'a', 'c']) DocWrite.set('$root/notes/$id', {'updatedAt': serverTimestamp, 'k': id})]);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      await s.commit([for (final id in ['z', 'x', 'y']) DocWrite.set('$root/notes/$id', {'updatedAt': serverTimestamp, 'k': id})]);
      await s.commit([DocWrite.set('$root/notes/khong-gio', {'k': 'thiếu updatedAt'}), DocWrite.set('$root/folders/f1', {'updatedAt': serverTimestamp})]);
      final seen = <String>[];
      DocCursor? cursor;
      var pages = 0;
      while (true) {
        final page = await s.pageByUpdated('$root/notes', after: cursor, limit: 3);
        if (page.isEmpty) break;
        pages++;
        expect(page.length, lessThanOrEqualTo(3));
        seen.addAll(page.map((e) => e.id));
        cursor = DocCursor(page.last.data['updatedAt']! as DateTime, page.last.id);
      }
      expect(seen, ['a', 'b', 'c', 'd', 'e', 'x', 'y', 'z'], reason: 'cùng giờ thì theo mã; tài liệu thiếu updatedAt và bộ sưu tập khác không lẫn vào');
      expect(pages, 3);
      expect(await s.pageByUpdated('$root/notes', after: cursor, limit: 3), isEmpty, reason: 'sau tài liệu cuối không còn gì');
    });

    test('pageByUpdated: after là LỚN HƠN hẳn con trỏ (không trả lại chính tài liệu ở con trỏ)', () async {
      await s.commit([for (final id in ['a', 'b']) DocWrite.set('$root/notes/$id', {'updatedAt': serverTimestamp})]);
      final first = (await s.pageByUpdated('$root/notes', limit: 1)).single;
      final next = await s.pageByUpdated('$root/notes', after: DocCursor(first.data['updatedAt']! as DateTime, first.id), limit: 5);
      expect(next.map((e) => e.id), ['b']);
    });

    test('list: trả các tài liệu của đúng bộ sưu tập, tối đa limit; bộ sưu tập trống trả rỗng', () async {
      await s.commit([for (final id in ['a', 'b', 'c', 'd', 'e']) DocWrite.set('$root/notes/$id', {'k': id}), DocWrite.set('$root/folders/f1', {'k': 'f'})]);
      expect((await s.list('$root/notes', limit: 100)).map((e) => e.id).toList()..sort(), ['a', 'b', 'c', 'd', 'e']);
      expect((await s.list('$root/notes', limit: 2)).length, 2);
      expect((await s.list('$root/notes', limit: 2)).first.path, startsWith('$root/notes/'));
      expect(await s.list('$root/tags', limit: 10), isEmpty);
    });

    test('pageById: duyệt hết theo mã tài liệu, không sót không trùng, không lẫn bộ sưu tập khác', () async {
      final p = s;
      if (p is! PagedDocStore) fail('kho này phải đọc được theo trang');
      await s.commit([
        for (final id in ['d', 'a', 'e', 'c', 'b']) DocWrite.set('$root/notes/$id', {'name': id}),
        DocWrite.set('$root/tags/a1', {'name': 'khác'}),
      ]);
      final pages = <List<String>>[];
      String? after;
      do {
        final page = await p.pageById('$root/notes', afterId: after, limit: 2);
        pages.add([for (final d in page) d.id]);
        after = page.length < 2 ? null : page.last.id;
      } while (after != null);
      expect(pages, [['a', 'b'], ['c', 'd'], ['e']]);
      expect(await p.pageById('$root/folders', limit: 2), isEmpty);
    });

    test('DocWrite.delete: xóa tài liệu; xóa tài liệu chưa có không lỗi; lẫn với ghi trong cùng một commit', () async {
      await s.commit([DocWrite.set('$root/notes/a', {'k': 1}), DocWrite.set('$root/notes/b', {'k': 2})]);
      await s.commit([DocWrite.delete('$root/notes/a'), DocWrite.set('$root/notes/c', {'k': 3})]);
      expect(await s.get('$root/notes/a'), isNull);
      expect((await s.get('$root/notes/b'))!['k'], 2);
      expect((await s.get('$root/notes/c'))!['k'], 3);
      await s.commit([DocWrite.delete('$root/notes/chua-co')]);
      expect(await s.list('$root/notes', limit: 10), hasLength(2));
    });

    test('transaction: đọc rồi ghi, trả giá trị của thân hàm, ghi chỉ có hiệu lực khi thân hàm xong', () async {
      await s.commit([DocWrite.set('$root/notes/n1', {'revision': 1})]);
      final out = await s.runTransaction((t) async {
        final cur = (await t.get('$root/notes/n1'))!;
        t.set('$root/notes/n1', {'revision': (cur['revision'] as int) + 1, 'at': serverTimestamp});
        return 'xong';
      });
      expect(out, 'xong');
      final d = (await s.get('$root/notes/n1'))!;
      expect(d['revision'], 2);
      expect(d['at'], isA<DateTime>());
    });

    test('transaction: thân hàm ném lỗi thì không ghi gì và lỗi được ném lại nguyên vẹn', () async {
      await s.commit([DocWrite.set('$root/notes/n1', {'revision': 1})]);
      await expectLater(
        s.runTransaction((t) async {
          await t.get('$root/notes/n1');
          t.set('$root/notes/n1', {'revision': 99});
          throw StateError('hỏng giữa chừng');
        }),
        throwsA(isA<StateError>()),
      );
      expect((await s.get('$root/notes/n1'))!['revision'], 1);
    });

    test('transaction: đọc tài liệu chưa có trả null; ghi nhiều tài liệu cùng lúc', () async {
      await s.runTransaction((t) async {
        expect(await t.get('$root/notes/moi'), isNull);
        t.set('$root/notes/moi', {'a': 1});
        t.set('$root/notes/moi2', {'a': 2});
      });
      expect((await s.get('$root/notes/moi'))!['a'], 1);
      expect((await s.get('$root/notes/moi2'))!['a'], 2);
    });

    test('transaction không ghi gì (chỉ đọc) vẫn chạy được', () async {
      expect(await s.runTransaction((t) async => (await t.get('$root/notes/khong-co')) == null), true);
    });
  }, skip: skip);
}
