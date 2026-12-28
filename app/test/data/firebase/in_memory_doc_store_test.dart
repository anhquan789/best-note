import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/firebase/doc_store.dart';
import 'package:flutter_test/flutter_test.dart';

import 'doc_store_contract.dart';

void main() {
  // Hợp đồng kho và các bài dưới đây ghi dữ liệu tùy ý (không theo hình dạng của app) nên tắt phép kiểm Rules.
  docStoreContract('trong bộ nhớ', () async => InMemoryDocStore(checked: false));

  test('đồng hồ có thể tiêm để test xác định', () async {
    final s = InMemoryDocStore(now: () => DateTime.utc(2026, 12, 16, 8), checked: false);
    await s.commit([DocWrite.set('workspaces/w/x/y', {'t': serverTimestamp})]);
    expect((await s.get('workspaces/w/x/y'))!['t'], DateTime.utc(2026, 12, 16, 8));
  });
}
