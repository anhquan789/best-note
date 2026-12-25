import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'peer.dart';
import 'random_ops.dart';

const rounds = 4, opsPerRound = 25;

/// Cách giao bản cập nhật giữa hai máy.
enum Delivery {
  /// Trực tuyến: trễ, ĐẢO thứ tự, thỉnh thoảng lặp.
  shuffled,

  /// Trực tuyến: trễ và thỉnh thoảng lặp nhưng ĐÚNG thứ tự của máy gửi.
  fifo,

  /// Ngoại tuyến rồi gộp: đổi phần còn thiếu theo state vector.
  offline,
}

Future<String?> runCase(int seed, Peer a, Peer b, {required Delivery mode}) async {
  final online = mode != Delivery.offline;
  final fifo = mode == Delivery.fifo;
  final rng = Random(seed);
  var ids = 0;
  // Nội dung chung ban đầu do MỘT máy dựng (xem R4-DESIGN §9.1) rồi chuyển sang máy kia.
  for (var i = 0; i < 3; i++) {
    await a.op({'t': 'addBlock', 'at': i, 'id': 'base$i', 'text': 'Đoạn gốc $i 😀'});
  }
  await a.drain();
  await b.apply(await a.diff(null));
  final peers = [a, b];
  final inbox = [<Uint8List>[], <Uint8List>[]];
  for (var round = 0; round < rounds; round++) {
    for (var k = 0; k < opsPerRound; k++) {
      final who = rng.nextInt(2);
      final p = peers[who];
      await p.op(randomOp(rng, await p.canon(), () => 's$seed-$who-${ids++}'));
      if (!online) continue;
      inbox[1 - who].addAll(await p.drain());
      // Trực tuyến: giao trễ, đảo thứ tự, thỉnh thoảng giao lặp (giống listener Firestore nối lại).
      final other = rng.nextInt(2);
      if (inbox[other].isNotEmpty && rng.nextBool()) {
        final i = fifo ? 0 : rng.nextInt(inbox[other].length);
        final u = inbox[other][i];
        if (rng.nextInt(10) != 0) inbox[other].removeAt(i);
        await peers[other].apply(u);
      }
    }
    if (online) {
      // Giao đến khi lặng: nhận từ xa có thể sinh thêm bản cập nhật cục bộ (Yjs tự dọn định dạng thừa).
      do {
        for (var i = 0; i < 2; i++) {
          final batch = [...inbox[i]];
          if (!fifo) batch.shuffle(rng);
          inbox[i].clear();
          for (final u in batch) {
            await peers[i].apply(u);
          }
        }
        for (var i = 0; i < 2; i++) {
          inbox[1 - i].addAll(await peers[i].drain());
        }
      } while (inbox[0].isNotEmpty || inbox[1].isNotEmpty);
    } else {
      // Ngoại tuyến rồi gộp: đổi phần còn thiếu theo state vector.
      await a.drain();
      await b.drain();
      final ab = await a.diff(await b.stateVector());
      final ba = await b.diff(await a.stateVector());
      await b.apply(ab);
      await a.apply(ba);
      // Chuyển nốt bản dọn sinh ra khi nhận.
      final fa = await a.drain(), fb = await b.drain();
      for (final u in fa) {
        await b.apply(u);
      }
      for (final u in fb) {
        await a.apply(u);
      }
    }
    final ca = jsonEncode(await a.canon()), cb = jsonEncode(await b.canon());
    if (ca != cb) return 'vòng $round lệch\n  A=$ca\n  B=$cb';
  }
  return null;
}

typedef PeerFactory = Future<Peer> Function(int client);

/// Chạy [cases] seed cố định (1..cases) cho từng cặp máy, cả trực tuyến và ngoại tuyến.
Future<void> runPairs(List<(String, PeerFactory, PeerFactory)> pairs, int cases) async {
  for (final (name, makeA, makeB) in pairs) {
    for (final mode in Delivery.values) {
      var fails = 0;
      String? first;
      final sw = Stopwatch()..start();
      for (var seed = 1; seed <= cases; seed++) {
        final a = await makeA(1000 + seed), b = await makeB(5000 + seed);
        String? err;
        try {
          err = await runCase(seed, a, b, mode: mode);
        } catch (e, st) {
          err = 'ngoại lệ $e\n${'$st'.split('\n').take(6).join('\n')}';
        }
        if (err != null) {
          fails++;
          first ??= 'seed $seed: ${err.length > 900 ? err.substring(0, 900) : err}';
        }
        await a.dispose();
        await b.dispose();
      }
      print('$name ${const {Delivery.shuffled: 'trực-tuyến-đảo-thứ-tự', Delivery.fifo: 'trực-tuyến-đúng-thứ-tự', Delivery.offline: 'ngoại-tuyến'}[mode]}: ${cases - fails}/$cases hội tụ (${sw.elapsed.inSeconds}s)');
      if (first != null) print('  lỗi đầu tiên: $first');
    }
  }
}
