import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/state/app_state.dart';
import '../fake/fake_devices_gateway.dart';
import '../repositories/devices_gateway.dart';
import '../security/devices.dart';
import 'reminder_providers.dart' show releaseModeProvider;

/// Release chưa có cổng thật (TODO(chờ chủ dự án): nối máy chủ) nên null → giao diện báo "chưa khả dụng".
final devicesGatewayProvider = Provider<DevicesGateway?>(
  (ref) => ref.watch(releaseModeProvider)
      ? null
      : FakeDevicesGateway(now: ref.read(clockProvider)),
);

enum DevicesError { unavailable, needsNetwork, currentDevice, failed }

class DevicesActionException implements Exception {
  const DevicesActionException(this.error);
  final DevicesError error;
  @override
  String toString() => 'DevicesActionException($error)';
}

class DevicesState {
  const DevicesState({this.devices = const [], this.fetchedAtUtc});
  final List<SignedInDevice> devices;

  /// Lần cuối làm mới được; null nghĩa là chưa có danh sách (đang ngoại tuyến từ đầu).
  final DateTime? fetchedAtUtc;
}

/// Giữ danh sách trong phiên (không autoDispose) để ngoại tuyến vẫn xem được bản đã tải.
class DevicesNotifier extends AsyncNotifier<DevicesState> {
  DevicesGateway _gw() =>
      ref.read(devicesGatewayProvider) ??
      (throw const DevicesActionException(DevicesError.unavailable));
  DateTime get _now => ref.read(clockProvider)().toUtc();

  @override
  Future<DevicesState> build() async {
    final gw = _gw();
    if (ref.read(offlineProvider)) return const DevicesState();
    try {
      return DevicesState(
        devices: sortDevices(await gw.list()),
        fetchedAtUtc: _now,
      );
    } on DevicesException {
      throw const DevicesActionException(DevicesError.failed);
    }
  }

  void _needOnline() {
    if (ref.read(offlineProvider)) {
      throw const DevicesActionException(DevicesError.needsNetwork);
    }
  }

  /// Làm mới danh sách (cần mạng). Lỗi thì giữ danh sách cũ.
  Future<void> refresh() async {
    final gw = _gw();
    _needOnline();
    try {
      state = AsyncData(
        DevicesState(devices: sortDevices(await gw.list()), fetchedAtUtc: _now),
      );
    } on DevicesException {
      throw const DevicesActionException(DevicesError.failed);
    }
  }

  Future<void> signOut(String deviceId) async {
    final gw = _gw();
    _needOnline();
    final cur = state.value ?? const DevicesState();
    final d = cur.devices.where((x) => x.id == deviceId).firstOrNull;
    if (d == null) throw const DevicesActionException(DevicesError.failed);
    if (d.isCurrent) {
      throw const DevicesActionException(DevicesError.currentDevice);
    }
    try {
      await gw.signOut(deviceId);
    } on DevicesException {
      throw const DevicesActionException(DevicesError.failed);
    }
    state = AsyncData(
      DevicesState(
        devices: [
          for (final x in cur.devices)
            if (x.id != deviceId) x,
        ],
        fetchedAtUtc: _now,
      ),
    );
  }

  Future<void> signOutOthers() async {
    final gw = _gw();
    _needOnline();
    final cur = state.value ?? const DevicesState();
    try {
      await gw.signOutOthers();
    } on DevicesException {
      throw const DevicesActionException(DevicesError.failed);
    }
    state = AsyncData(
      DevicesState(
        devices: [
          for (final x in cur.devices)
            if (x.isCurrent) x,
        ],
        fetchedAtUtc: _now,
      ),
    );
  }
}

final devicesProvider = AsyncNotifierProvider<DevicesNotifier, DevicesState>(
  DevicesNotifier.new,
  retry: (_, _) => null,
);
