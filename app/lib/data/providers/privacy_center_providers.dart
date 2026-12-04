import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../fake/fake_privacy_gateways.dart';
import '../privacy/crash_report.dart';
import '../privacy/remote_flags.dart';
import '../repositories/privacy_gateways.dart';
import 'reminder_providers.dart' show releaseModeProvider;

/// Release chưa có cổng thật (TODO M4) nên null: không có cờ từ xa (mọi tính năng bật) và không gửi báo lỗi.
final remoteFlagsGatewayProvider = Provider<RemoteFlagsGateway?>((ref) => ref.watch(releaseModeProvider) ? null : FakeRemoteFlagsGateway());
final crashSinkProvider = Provider<CrashSink?>((ref) => ref.watch(releaseModeProvider) ? null : FakeCrashSink());

/// Thông tin kỹ thuật gắn vào báo lỗi.
class CrashEnv {
  const CrashEnv({this.appVersion = '0.1.0', this.os = 'iOS', this.device = 'iPhone', this.anonId = 'anon'});
  final String appVersion, os, device, anonId;
}

final crashEnvProvider = Provider<CrashEnv>((ref) => const CrashEnv());

class RemoteFlagsNotifier extends Notifier<RemoteFlags> {
  @override
  RemoteFlags build() => RemoteFlags.none;

  /// Tải lại cờ. Ngoại tuyến, không có cổng hoặc lỗi thì GIỮ cờ hiện có (mặc định bật). Trả true nếu tải được.
  Future<bool> refresh() => throw UnimplementedError();
}

final remoteFlagsProvider = NotifierProvider<RemoteFlagsNotifier, RemoteFlags>(RemoteFlagsNotifier.new);

/// Tính năng [feature] có đang bật không (cờ tắt thì false).
final featureAvailableProvider = Provider.family<bool, String>((ref, feature) => throw UnimplementedError());

class CrashReportsNotifier extends Notifier<List<CrashReport>> {
  @override
  List<CrashReport> build() => const [];

  /// Ghi một lỗi vào hàng đợi trên máy (đã lọc). Luôn lưu cục bộ, chưa gửi.
  void record(Object error, StackTrace stack, {Set<String> privateStrings = const {}}) => throw UnimplementedError();

  /// Gửi hàng đợi nếu được phép và có mạng. Trả số báo lỗi đã gửi; thất bại thì giữ nguyên hàng đợi.
  Future<int> flush() => throw UnimplementedError();

  void clear() => throw UnimplementedError();
}

final crashReportsProvider = NotifierProvider<CrashReportsNotifier, List<CrashReport>>(CrashReportsNotifier.new);
