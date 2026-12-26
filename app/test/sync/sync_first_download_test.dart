import 'dart:async';

import 'package:best_note/core/widgets/sync_text.dart';
import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/fake/fake_remote_gateway.dart';
import 'package:best_note/data/sync/sync_coordinator.dart';
import 'package:best_note/data/sync/sync_engine.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../data/db/db_helper.dart';
import '../data/sync/sync_coordinator_test.dart' show FakeScheduler;

/// Q303: máy mới cài hay máy thứ hai đang tải toàn bộ dữ liệu về thì màn đồng bộ phải nói rõ, không ghi "đang gửi" hay "đã đồng bộ hết".
void main() {
  final now = DateTime.utc(2026, 12, 27, 8);
  late AppDatabase db;
  late SyncCoordinator coord;
  late List<bool> duringPull;
  var fail = false;

  void build({DateTime? lastSyncedAt}) {
    duringPull = [];
    coord = SyncCoordinator(
      engine: SyncEngine(db: db, gateway: FakeRemoteGateway(), now: () => now, jitter: () => 1),
      db: db,
      now: () => now,
      scheduler: FakeScheduler(),
      online: true,
      lastSyncedAt: lastSyncedAt,
      pull: () async {
        duringPull.add(coord.status.firstDownload);
        if (fail) throw StateError('đứt mạng');
      },
    );
    addTearDown(() => coord.dispose());
  }

  setUp(() {
    db = memoryDb();
    fail = false;
  });
  tearDown(() => db.close());

  test('lần tải đầu: báo đang tải, xong thì thôi, lần sau không báo nữa', () async {
    build();
    await coord.syncNow();
    expect((duringPull, coord.status.firstDownload), ([true], false));
    await coord.syncNow();
    expect(duringPull, [true, false]);
  });

  test('tải đầu bị đứt giữa chừng: thử lại vẫn là lần tải đầu', () async {
    build();
    fail = true;
    await coord.syncNow();
    expect((coord.status.mode, coord.status.firstDownload), (SyncMode.error, false));
    fail = false;
    await coord.syncNow();
    expect(duringPull, [true, true]);
  });

  test('máy đã đồng bộ từ trước (mở lại app) không báo tải lần đầu', () async {
    build(lastSyncedAt: DateTime.utc(2026, 12, 26));
    await coord.syncNow();
    expect(duringPull, [false]);
  });

  test('tiêu đề hai màn đồng bộ khi đang tải lần đầu, ở cả ba ngôn ngữ', () {
    const s = SyncStatus(mode: SyncMode.syncing, firstDownload: true);
    for (final (code, title) in [('vi', 'Đang tải dữ liệu lần đầu'), ('en', 'Downloading your data'), ('ja', '初回のダウンロード中')]) {
      final l = lookupAppLocalizations(Locale(code));
      expect(syncHeadline(l, s).title, title);
      expect(pendingHeadline(l, s).title, title);
    }
    final l = lookupAppLocalizations(const Locale('vi'));
    expect(syncHeadline(l, const SyncStatus(mode: SyncMode.syncing)).title, l.syncSyncingBtn);
    expect(s.withShared(rejected: 1).firstDownload, isTrue);
  });
}
