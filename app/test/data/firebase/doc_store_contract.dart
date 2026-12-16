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
  }, skip: skip);
}
