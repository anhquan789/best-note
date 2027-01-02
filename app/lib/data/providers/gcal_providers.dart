import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/state/app_state.dart';
import '../fake/fake_gcal_gateway.dart';
import '../gcal/gcal.dart' as g;
import '../gcal/gcal.dart'
    show ExternalEvent, GcalCalendar, GcalState, GcalStatus;
import '../repositories/gcal_gateway.dart';
import 'reminder_providers.dart' show releaseModeProvider;

/// Release chưa có cổng thật (TODO(chờ chủ dự án): nối máy chủ) nên null → giao diện báo "chưa khả dụng".
final gcalGatewayProvider = Provider<GcalGateway?>(
  (ref) => ref.watch(releaseModeProvider)
      ? null
      : FakeGcalGateway(now: ref.read(clockProvider)),
);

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

  DateTime get _now => ref.read(clockProvider)().toUtc();
  bool get _offline => ref.read(offlineProvider);

  GcalGateway _gw() =>
      ref.read(gcalGatewayProvider) ??
      (throw const GcalActionException(GcalActionError.unavailable));
  void _needOnline() {
    if (_offline) throw const GcalActionException(GcalActionError.needsNetwork);
  }

  GcalActionException _map(GcalFailure f) => GcalActionException(switch (f) {
    GcalFailure.cancelled => GcalActionError.cancelled,
    GcalFailure.blockedByAdmin => GcalActionError.blocked,
    GcalFailure.offline => GcalActionError.needsNetwork,
    GcalFailure.tokenExpired ||
    GcalFailure.revoked ||
    GcalFailure.server => GcalActionError.failed,
  });

  Future<List<ExternalEvent>> _fetch(GcalGateway gw, List<GcalCalendar> cals) {
    final n = _now;
    return gw.fetchEvents(
      [for (final c in cals) c.id],
      fromUtc: n.subtract(const Duration(days: 7)),
      toUtc: n.add(const Duration(days: 90)),
    );
  }

  Future<void> connect() async {
    final gw = _gw();
    _needOnline();
    try {
      final r = await gw.connect();
      final ev = await _fetch(gw, r.calendars);
      state = g.connected(
        account: r.account,
        calendars: r.calendars,
        events: ev,
        nowUtc: _now,
      );
    } on GcalException catch (e) {
      throw _map(e.failure);
    }
  }

  Future<void> reconnect() async {
    final gw = _gw();
    _needOnline();
    try {
      await gw.connect();
      final ev = await _fetch(gw, [
        for (final c in state.calendars)
          if (c.selected) c,
      ]);
      state = g.reconnected(state, events: ev, nowUtc: _now);
    } on GcalException catch (e) {
      throw _map(e.failure);
    }
  }

  /// Làm mới: lỗi token/quyền/Google thì giữ dữ liệu cũ và đánh dấu (không ném lỗi: màn hình đọc trạng thái).
  Future<void> refresh() async {
    final gw = _gw();
    _needOnline();
    if (state.status == GcalStatus.disconnected) return;
    try {
      final ev = await _fetch(gw, [
        for (final c in state.calendars)
          if (c.selected) c,
      ]);
      state = g.reconnected(state, events: ev, nowUtc: _now);
    } on GcalException catch (e) {
      switch (e.failure) {
        case GcalFailure.tokenExpired:
          state = g.markExpired(state);
        case GcalFailure.revoked:
          state = g.markRevoked(state);
        case GcalFailure.server:
          state = g.markError(state);
        case GcalFailure.offline:
          throw const GcalActionException(GcalActionError.needsNetwork);
        case GcalFailure.cancelled || GcalFailure.blockedByAdmin:
          state = g.markError(state);
      }
    }
  }

  /// Xóa dữ liệu trên máy NGAY; thu hồi ở Google khi có mạng, còn không (hoặc lỗi) thì đánh dấu chờ thu hồi.
  Future<void> disconnect() async {
    final online = !_offline;
    state = g.disconnect(state, online: online);
    final gw = ref.read(gcalGatewayProvider);
    if (!online || gw == null) return;
    try {
      await gw.revoke();
    } on GcalException {
      state = state.copyWith(revokePending: true);
    }
  }

  Future<void> retryRevoke() async {
    if (!state.revokePending) return;
    final gw = _gw();
    _needOnline();
    try {
      await gw.revoke();
      state = state.copyWith(revokePending: false);
    } on GcalException {
      throw const GcalActionException(GcalActionError.failed);
    }
  }

  void toggleCalendar(String id) => state = g.toggleCalendar(state, id);
  void setLayerVisible(bool v) => state = g.withLayerVisible(state, v);
  void setHideStale(bool v) => state = g.withHideStale(state, v);
}

final gcalProvider = NotifierProvider<GcalNotifier, GcalState>(
  GcalNotifier.new,
);
