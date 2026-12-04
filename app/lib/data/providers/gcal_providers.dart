import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../fake/fake_gcal_gateway.dart';
import '../gcal/gcal.dart';
import '../repositories/gcal_gateway.dart';
import 'reminder_providers.dart' show releaseModeProvider;

/// Release chưa có cổng thật (TODO M4) nên null → giao diện báo "chưa khả dụng".
final gcalGatewayProvider = Provider<GcalGateway?>((ref) => ref.watch(releaseModeProvider) ? null : FakeGcalGateway());

enum GcalActionError { unavailable, needsNetwork, cancelled, blocked, failed }

class GcalActionException implements Exception {
  const GcalActionException(this.error);
  final GcalActionError error;
  @override
  String toString() => 'GcalActionException($error)';
}

class GcalNotifier extends Notifier<GcalState> {
  @override
  GcalState build() => const GcalState();

  /// Chỉ cho test: đặt thẳng trạng thái.
  @visibleForTesting
  void debugSet(GcalState s) => state = s;

  Future<void> connect() => throw UnimplementedError();
  Future<void> reconnect() => throw UnimplementedError();
  Future<void> refresh() => throw UnimplementedError();
  Future<void> disconnect() => throw UnimplementedError();
  Future<void> retryRevoke() => throw UnimplementedError();
  void toggleCalendar(String id) => throw UnimplementedError();
  void setLayerVisible(bool v) => throw UnimplementedError();
  void setHideStale(bool v) => throw UnimplementedError();
}

final gcalProvider = NotifierProvider<GcalNotifier, GcalState>(GcalNotifier.new);
