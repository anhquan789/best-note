import 'package:best_note/data/fake/in_memory_doc_store.dart';

import 'entity_gateway_contract.dart';

void main() {
  entityGatewayContract('kho trong bộ nhớ', () async => InMemoryDocStore());
}
