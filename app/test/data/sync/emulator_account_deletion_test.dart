@Tags(['emulator'])
library;

import 'package:best_note/data/firebase/doc_store.dart';
import 'package:best_note/data/sync/account_deletion.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/emulator_doc_store.dart';

/// Q163: xóa tài khoản chạy trên Firestore Emulator thật (lô nhiều tài liệu, dừng giữa chừng rồi chạy tiếp). Rules được kiểm riêng ở
/// firebase/rules-tests/account-delete.test.mjs (Emulator qua REST ở đây bỏ qua Rules).
class _StopAt extends EmulatorDocStore {
  _StopAt(this.stopAt);
  final int stopAt;
  var commits = 0;
  @override
  Future<void> commit(List<DocWrite> writes) async {
    if (++commits == stopAt) throw const DocUnavailable();
    return super.commit(writes);
  }
}

void main() {
  final skip = emulatorSkipReason;
  var n = 0;
  String uid() => 'del${DateTime.now().microsecondsSinceEpoch}_${n++}';

  Future<void> seed(DocStore s, String u, {int notes = 8}) => s.commit([
        DocWrite.set('users/$u', {'name': 'Lan'}),
        DocWrite.set('workspaces/p_$u', {'name': 'Nhà'}),
        DocWrite.set('workspaces/p_$u/members/$u', {'role': 'owner'}),
        for (var i = 0; i < notes; i++) DocWrite.set('workspaces/p_$u/notes/n$i', {'title': '$i', 'purged': i.isEven}),
        DocWrite.set('workspaces/p_$u/folders/f1', {'name': 'f'}),
        DocWrite.set('workspaces/p_$u/tags/g1', {'name': 'g'}),
      ]);

  Future<int> left(DocStore s, String u) async {
    var k = 0;
    for (final c in AccountDeletionService.collections) {
      k += (await s.list('workspaces/p_$u/$c', limit: 100)).length;
    }
    k += (await s.list('workspaces/p_$u/members', limit: 10)).length;
    k += [await s.get('workspaces/p_$u'), await s.get('users/$u')].whereType<Map>().length;
    return k;
  }

  test('xóa sạch trên Emulator qua nhiều lô (cỡ lô 3 với 8 ghi chú, kể cả tombstone)', () async {
    final s = EmulatorDocStore();
    final u = uid(), other = uid();
    await seed(s, u);
    await seed(s, other, notes: 2);
    await AccountDeletionService(store: s, uid: u, batchSize: 3).run();
    expect(await left(s, u), 0);
    expect(await left(s, other), greaterThan(0), reason: 'không đụng tài khoản khác');
  }, skip: skip);

  test('dừng giữa chừng ở từng lô rồi chạy lại: xóa sạch', () async {
    final u = uid();
    for (var stop = 2; stop <= 9; stop++) {
      final base = EmulatorDocStore();
      await seed(base, u);
      try {
        await AccountDeletionService(store: _StopAt(stop), uid: u, batchSize: 3).run();
      } on DocUnavailable {
        // dừng giữa chừng
      }
      await AccountDeletionService(store: base, uid: u, batchSize: 3).run();
      expect(await left(base, u), 0, reason: 'dừng ở commit $stop');
    }
  }, skip: skip);
}
