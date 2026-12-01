import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../fake/fake_remote_gateway.dart';
import '../sync/remote_gateway.dart';
import '../sync/sync_coordinator.dart';
import '../sync/timer_scheduler.dart';

final remoteGatewayProvider = Provider<RemoteGateway>((ref) => FakeRemoteGateway());
final syncSchedulerProvider = Provider<SyncScheduler>((ref) => TimerSyncScheduler());
final syncJitterProvider = Provider<double Function()>((ref) => () => 1);
final syncCoordinatorProvider = Provider<SyncCoordinator>((ref) => throw UnimplementedError());
final syncStatusProvider = StreamProvider<SyncStatus>((ref) => throw UnimplementedError());
