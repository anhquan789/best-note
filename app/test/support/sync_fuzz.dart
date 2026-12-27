import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';

import 'sync_world.dart';

/// Q370: chạy ngẫu nhiên có hạt giống cả vòng gửi và kéo với ba máy, hai người (xem `test/support/sync_world.dart`).
/// Chia bốn tệp `sync_random_devices_<n>_test.dart` để chạy song song. Chạy dài hơn: `SYNC_FUZZ_SEEDS=5000 flutter test test/data/sync/sync_random_devices_*_test.dart`;
/// một hạt giống: thêm `SYNC_FUZZ_FROM=42 SYNC_FUZZ_SEEDS=1` (chỉ một trong bốn tệp chạy nó).
final _from = int.tryParse(Platform.environment['SYNC_FUZZ_FROM'] ?? '') ?? 0;
final _seeds = int.tryParse(Platform.environment['SYNC_FUZZ_SEEDS'] ?? '') ?? 200;

const _shards = 4;

/// Bỏ dần từng bước trong khi vẫn hỏng.
Future<List<Step>> _shrink(List<Step> steps) async {
  var best = steps;
  for (var i = best.length - 1; i >= 0; i--) {
    final less = [...best]..removeAt(i);
    if (await play(less) != null) best = less;
  }
  return best;
}

/// Phần [shard] (0..[_shards]-1): các hạt giống cách nhau [_shards].
void runShard(int shard) {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('$_seeds hạt giống, phần ${shard + 1}/$_shards: các máy giống nhau, không mất chữ trong im lặng, hàng đợi rỗng hoặc có lý do', () async {
    for (var seed = _from + shard; seed < _from + _seeds; seed += _shards) {
      final steps = script(seed);
      final failure = await play(steps);
      if (failure == null) continue;
      final small = await _shrink(steps);
      final log = <String>[];
      final why = await play(small, log: log);
      fail('seed=$seed (${small.length}/${steps.length} bước)\n$why\n--- chuỗi rút gọn ---\n${log.join('\n')}');
    }
  }, timeout: const Timeout(Duration(minutes: 20)));
}
