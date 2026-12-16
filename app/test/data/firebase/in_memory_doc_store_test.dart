import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/firebase/doc_store.dart';
import 'package:flutter_test/flutter_test.dart';

import 'doc_store_contract.dart';

void main() {
  docStoreContract('trong bộ nhớ', () async => InMemoryDocStore());

  test('đồng hồ có thể tiêm để test xác định', () async {
    final s = InMemoryDocStore(now: () => DateTime.utc(2026, 12, 16, 8));
    await s.commit([DocWrite.set('workspaces/w/x/y', {'t': serverTimestamp})]);
    expect((await s.get('workspaces/w/x/y'))!['t'], DateTime.utc(2026, 12, 16, 8));
  });
}
