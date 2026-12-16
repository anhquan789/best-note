@Tags(['emulator'])
library;

import 'package:flutter_test/flutter_test.dart';

import '../../support/emulator_doc_store.dart';
import 'doc_store_contract.dart';
import 'firestore_remote_gateway_contract.dart';
import 'entity_gateway_contract.dart';
import 'note_gateway_contract.dart';

/// Cùng hợp đồng với bản trong bộ nhớ, chạy trên Firestore Emulator thật (job CI `emulator`; máy dev: `cd firebase && firebase emulators:exec --only firestore --project demo-best-note "cd ../app && flutter test --tags emulator"`).
void main() {
  final skip = emulatorSkipReason;
  docStoreContract('Emulator', () async => EmulatorDocStore(), skip: skip);
  gatewayContract('Emulator', () async => EmulatorDocStore(), skip: skip);
  noteGatewayContract('Emulator', () async => EmulatorDocStore(), skip: skip);
  entityGatewayContract('Emulator', () async => EmulatorDocStore(), skip: skip);
}
