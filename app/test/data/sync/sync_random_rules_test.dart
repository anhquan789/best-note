@Tags(['emulator'])
library;

import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';

import '../../support/emulator_auth.dart';
import '../../support/emulator_doc_store.dart';
import '../../support/sync_world.dart';

/// Q383: bài ngẫu nhiên (xem `test/support/sync_world.dart`) trên Emulator với `firestore.rules` thật và tài khoản thật của Auth Emulator.
/// Thêm một điều kiện: Rules không từ chối lần đọc, ghi nào khi người dùng có quyền. Chạy dài: `SYNC_RULES_SEEDS=2000`; một hạt giống:
/// `SYNC_RULES_FROM=42 SYNC_RULES_SEEDS=1`.
final _from = int.tryParse(Platform.environment['SYNC_RULES_FROM'] ?? '') ?? 0;
final _seeds = int.tryParse(Platform.environment['SYNC_RULES_SEEDS'] ?? '') ?? 25;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final skip = emulatorSkipReason ?? authEmulatorSkipReason;

  test('$_seeds hạt giống trên Rules thật: các máy giống nhau, không mất chữ, không lần ghi nào bị từ chối oan', () async {
    final auth = EmulatorAuthRest();
    final admin = EmulatorDocStore();
    final opened = <EmulatorDocStore>[];
    var n = 0;

    Backend backend() {
      final tokens = <String, String>{};
      final stores = <String, EmulatorDocStore>{};
      return Backend(
        admin: admin,
        realRules: true,
        account: (label) async {
          final r = await auth.signUpWithPassword('$label-${DateTime.now().microsecondsSinceEpoch}-${n++}@x.example', 'matkhau123');
          final uid = r['localId'] as String;
          tokens[uid] = r['idToken'] as String;
          return uid;
        },
        userStore: (uid) => stores[uid] ??= (() {
          final s = EmulatorDocStore(asUid: uid, idToken: tokens[uid]);
          opened.add(s);
          return s;
        })(),
      );
    }

    try {
      for (var seed = _from; seed < _from + _seeds; seed++) {
        final log = <String>[];
        final failure = await play(script(seed), log: log, backend: backend());
        if (failure != null) fail('seed=$seed\n$failure\n--- chuỗi việc ---\n${log.join('\n')}');
        while (opened.isNotEmpty) {
          opened.removeLast().close();
        }
      }
    } finally {
      auth.close();
      admin.close();
    }
  }, skip: skip, timeout: const Timeout(Duration(minutes: 30)));
}
