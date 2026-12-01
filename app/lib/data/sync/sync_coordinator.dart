import 'dart:async';

import '../db/app_database.dart';
import 'sync_engine.dart';

/// Hẹn giờ trừu tượng để test tua thời gian (không dùng `Timer` thật trong logic).
abstract class SyncScheduler {
  SyncTimer schedule(Duration delay, void Function() callback);
}

abstract class SyncTimer {
  void cancel();
}

enum SyncMode { pending, syncing, synced, offline, error }

class SyncStatus {
  const SyncStatus({required this.mode, this.pending = 0, this.conflicts = 0, this.rejected = 0, this.lastSyncedAt});
  final SyncMode mode;
  final int pending, conflicts, rejected;
  final DateTime? lastSyncedAt;
}

class SyncCoordinator {
  SyncCoordinator({required this.engine, required this.db, required this.now, required this.scheduler, required bool online});
  final SyncEngine engine;
  final AppDatabase db;
  final DateTime Function() now;
  final SyncScheduler scheduler;

  SyncStatus get status => throw UnimplementedError();
  Stream<SyncStatus> get changes => throw UnimplementedError();
  Future<void> refresh() => throw UnimplementedError();
  void onLocalWrite() => throw UnimplementedError();
  void onConnectivity(bool online) => throw UnimplementedError();
  void onAppResumed() => throw UnimplementedError();
  Future<SyncReport?> syncNow() => throw UnimplementedError();
  void dispose() => throw UnimplementedError();
}
