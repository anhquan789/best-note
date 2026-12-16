import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:flutter_test/flutter_test.dart';

import 'note_gateway_contract.dart';

void main() {
  noteGatewayContract('kho trong bộ nhớ', () async => InMemoryDocStore());
}
