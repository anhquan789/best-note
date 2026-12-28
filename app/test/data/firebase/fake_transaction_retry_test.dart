import 'dart:async';

import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/firebase/doc_store.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/rules_user_store.dart';

/// Q399: giao dịch của kho giả làm như Firestore: tài liệu đã đọc bị ghi xen trước khi ghi thì chạy lại thân, có giới hạn số lần.
void main() {
  const path = 'kho/dem';

  for (final (name, make) in <(String, DocStore Function(InMemoryDocStore))>[
    ('kho chung', (s) => s),
    ('kho theo người', (s) => RulesUserStore(s, 'u')),
  ]) {
    group(name, () {
      final p = name == 'kho chung' ? path : 'users/u';
      late InMemoryDocStore base;
      late DocStore store;
      setUp(() async {
        base = InMemoryDocStore(checked: false);
        store = make(base);
        await base.seed([DocWrite.set(p, {'n': 0})]);
      });

      test('ghi xen giữa lúc đọc và lúc ghi: chạy lại thân trên bản mới, không đè mất', () async {
        var runs = 0;
        await store.runTransaction((t) async {
          final n = (await t.get(p))!['n']! as int;
          if (runs++ == 0) await base.seed([DocWrite.set(p, {'n': 10})]);
          t.set(p, {'n': n + 1});
        });
        expect((runs, (await base.get(p))!['n']), (2, 11));
      });

      test('hai giao dịch chạy cùng lúc đều được tính', () async {
        Future<void> add() => store.runTransaction((t) async {
              final n = (await t.get(p))!['n']! as int;
              await Future<void>.delayed(Duration.zero);
              t.set(p, {'n': n + 1});
            });
        await Future.wait([add(), add(), add()]);
        expect((await base.get(p))!['n'], 3);
      });

      test('tài liệu đổi mãi thì bỏ cuộc sau số lần có hạn, không ghi', () async {
        var runs = 0;
        final out = store.runTransaction((t) async {
          await t.get(p);
          await base.seed([DocWrite.set(p, {'n': ++runs})]);
          t.set(p, {'n': -1});
        });
        await expectLater(out, throwsA(isA<DocUnavailable>()));
        expect((runs, (await base.get(p))!['n']), (InMemoryDocStore.maxTransactionAttempts, InMemoryDocStore.maxTransactionAttempts));
      });
    });
  }
}
