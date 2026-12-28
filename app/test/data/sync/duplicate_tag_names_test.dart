import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/drift/drift_tags_repository.dart';
import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/providers/tags_providers.dart' show maxTagName;
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';

import 'pull_engine_test.dart' show Device;

/// Q370: hai máy cùng tạo thẻ trùng tên khi chưa đồng bộ. Trước đây mỗi máy bỏ qua thẻ của máy kia mà không báo, ghi chú mất thẻ.
Future<String> _tag(Device d, String name, String id) async => (await DriftTagsRepository(d.db, newId: () => id, outbox: d.rec).create(name, 1)).id;

Future<Map<String, String>> _tags(AppDatabase db) async => {for (final t in await db.tags.all()) t.id: t.name};

Future<void> _settle(List<Device> devices) async {
  for (var i = 0; i < 2; i++) {
    for (final d in devices) {
      await d.sync();
      await d.pull.pull();
    }
  }
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('giữ cả hai thẻ, mã nhỏ hơn giữ tên gốc; hai máy giống nhau và ghi chú không mất thẻ', () async {
    final store = InMemoryDocStore();
    final a = Device('A', store), b = Device('B', store);
    final first = await _tag(a, 'việc', 'aaaa1111'), second = await _tag(b, 'việc', 'bbbb2222');
    final na = await a.create('Của A'), nb = await b.create('Của B');
    await a.actions.setTags(na.id, [first]);
    await b.actions.setTags(nb.id, [second]);
    for (var i = 0; i < 2; i++) {
      for (final d in [a, b]) {
        await d.sync();
        await d.pull.pull();
      }
    }
    final want = {'aaaa1111': 'việc', 'bbbb2222': 'việc (2222)'};
    expect(await _tags(a.db), want);
    expect(await _tags(b.db), want);
    for (final d in [a, b]) {
      expect((await d.db.notes.byId(na.id))!.tagIds, [first], reason: d.name);
      expect((await d.db.notes.byId(nb.id))!.tagIds, [second], reason: d.name);
    }
    // Đuôi chỉ là cách hiện trên máy: máy chủ giữ tên gốc.
    expect((await store.get('workspaces/p_u1/tags/bbbb2222'))!['name'], 'việc');
  });

  test('tên đã dài hết mức thì cắt bớt để còn chỗ cho đuôi', () async {
    final store = InMemoryDocStore();
    final a = Device('A', store), b = Device('B', store);
    final long = 'x' * maxTagName;
    await _tag(a, long, 'aaaa1111');
    await _tag(b, long, 'bbbb2222');
    await a.sync();
    await b.sync();
    await a.pull.pull();
    final names = await _tags(a.db);
    expect(names['aaaa1111'], long);
    expect(names['bbbb2222']!.runes.length, lessThanOrEqualTo(maxTagName));
    expect(names['bbbb2222'], endsWith(' (2222)'));
  });

  test('tên kèm đuôi cũng đã có thẻ dùng: đuôi dài thêm, không bỏ thẻ nào', () async {
    final store = InMemoryDocStore();
    final a = Device('A', store), b = Device('B', store), c = Device('C', store);
    await _tag(a, 'việc', 'aaaa1111');
    await _tag(a, 'việc (2222)', 'aaaa3333');
    await _tag(b, 'việc', 'bbbb2222');
    await _tag(c, 'việc', 'cccc2222');
    for (final d in [a, b, c]) {
      await d.sync();
    }
    for (final d in [a, b, c]) {
      await d.pull.pull();
      final names = await _tags(d.db);
      expect(names.keys, unorderedEquals(['aaaa1111', 'aaaa3333', 'bbbb2222', 'cccc2222']), reason: d.name);
      expect(names['aaaa1111'], 'việc', reason: d.name);
      expect(names.values.toSet(), hasLength(4), reason: d.name);
    }
  });

  /// Hai máy đều thấy "việc" và "việc (2222)".
  Future<(Device, Device)> twins() async {
    final store = InMemoryDocStore();
    final a = Device('A', store), b = Device('B', store);
    await _tag(a, 'việc', 'aaaa1111');
    await _tag(b, 'việc', 'bbbb2222');
    await _settle([a, b]);
    expect(await _tags(a.db), {'aaaa1111': 'việc', 'bbbb2222': 'việc (2222)'});
    return (a, b);
  }

  final frees = <String, Future<void> Function(DriftTagsRepository)>{
    'xóa': (r) => r.delete('aaaa1111'),
    'đổi tên': (r) => r.update('aaaa1111', name: 'nhà', colorIndex: 1),
    'gộp vào thẻ kia': (r) => r.merge('aaaa1111', 'bbbb2222'),
  };
  for (final MapEntry(key: name, value: free) in frees.entries) {
    for (final byA in [true, false]) {
      test('$name thẻ giữ tên gốc ở máy ${byA ? 'A' : 'B'}: thẻ còn lại lấy lại tên gốc trên cả hai máy, không gửi gì thêm', () async {
        final (a, b) = await twins();
        final who = byA ? a : b;
        await free(DriftTagsRepository(who.db, newId: () => 'z', outbox: who.rec));
        expect((await _tags(who.db))['bbbb2222'], 'việc', reason: 'ngay trên máy vừa làm');
        expect((await who.db.outbox.counts()).total, 1, reason: 'trả tên chỉ là cách hiện, không thành thao tác gửi đi');
        await _settle([a, b]);
        for (final d in [a, b]) {
          expect((await _tags(d.db))['bbbb2222'], 'việc', reason: d.name);
        }
      });
    }
  }

  test('ba thẻ trùng tên: xóa thẻ giữ tên gốc thì mã nhỏ kế tiếp nhận tên, thẻ thứ ba giữ đuôi', () async {
    final store = InMemoryDocStore();
    final all = [for (final n in ['A', 'B', 'C']) Device(n, store)];
    await _tag(all[0], 'việc', 'aaaa1111');
    await _tag(all[1], 'việc', 'bbbb2222');
    await _tag(all[2], 'việc', 'cccc3333');
    await _settle(all);
    await DriftTagsRepository(all[2].db, newId: () => 'z', outbox: all[2].rec).delete('aaaa1111');
    await _settle(all);
    for (final d in all) {
      expect(await _tags(d.db), {'bbbb2222': 'việc', 'cccc3333': 'việc (3333)'}, reason: d.name);
    }
  });

  test('thẻ người dùng tự đặt tên có ngoặc thì không bị đổi khi xóa thẻ khác', () async {
    final store = InMemoryDocStore();
    final a = Device('A', store);
    await _tag(a, 'việc', 'aaaa1111');
    await _tag(a, 'việc (nhà)', 'bbbb2222');
    await DriftTagsRepository(a.db, newId: () => 'z', outbox: a.rec).delete('aaaa1111');
    expect(await _tags(a.db), {'bbbb2222': 'việc (nhà)'});
  });
}
