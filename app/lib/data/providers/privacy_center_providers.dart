import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/env/app_env.dart' as app_env;
import '../../core/state/app_state.dart';
import '../fake/fake_privacy_gateways.dart';
import '../privacy/crash_report.dart';
import '../privacy/privacy_state.dart' show canSendCrashReports;
import '../privacy/remote_flags.dart';
import '../repositories/privacy_gateways.dart';
import 'privacy_providers.dart';
import 'reminder_providers.dart' show releaseModeProvider;

/// Release chưa có cổng thật (TODO(chờ chủ dự án): nối máy chủ) nên null: không có cờ từ xa (mọi tính năng bật) và không gửi báo lỗi.
final remoteFlagsGatewayProvider = Provider<RemoteFlagsGateway?>(
  (ref) => ref.watch(releaseModeProvider) ? null : FakeRemoteFlagsGateway(),
);
final crashSinkProvider = Provider<CrashSink?>(
  (ref) => ref.watch(releaseModeProvider) ? null : FakeCrashSink(),
);

/// Thông tin kỹ thuật gắn vào báo lỗi.
class CrashEnv {
  const CrashEnv({
    this.appVersion = app_env.appVersion, // một nguồn duy nhất: hằng ở app_env.dart (khớp pubspec, có test canh)
    this.os = 'iOS',
    this.device = 'iPhone',
    this.anonId = 'anon',
  });
  final String appVersion, os, device, anonId;
}

final crashEnvProvider = Provider<CrashEnv>((ref) => const CrashEnv());

class RemoteFlagsNotifier extends Notifier<RemoteFlags> {
  @override
  RemoteFlags build() => RemoteFlags.none;

  /// Tải lại cờ. Ngoại tuyến, không có cổng hoặc lỗi thì GIỮ cờ hiện có (mặc định bật). Trả true nếu tải được.
  Future<bool> refresh() async {
    final gw = ref.read(remoteFlagsGatewayProvider);
    if (gw == null || ref.read(offlineProvider)) return false;
    try {
      state = await gw.fetch();
      return true;
    } catch (_) {
      return false;
    }
  }
}

final remoteFlagsProvider = NotifierProvider<RemoteFlagsNotifier, RemoteFlags>(
  RemoteFlagsNotifier.new,
);

/// Tính năng [feature] có đang bật không (cờ tắt thì false).
final featureAvailableProvider = Provider.family<bool, String>(
  (ref, feature) => ref.watch(remoteFlagsProvider).featureAvailable(feature),
);

class CrashReportsNotifier extends Notifier<List<CrashReport>> {
  @override
  List<CrashReport> build() => const [];

  /// Ghi một lỗi vào hàng đợi trên máy (đã lọc). Luôn lưu cục bộ, chưa gửi.
  void record(
    Object error,
    StackTrace stack, {
    Set<String> privateStrings = const {},
  }) {
    final env = ref.read(crashEnvProvider);
    final now = ref.read(clockProvider)();
    final report = buildCrashReport(
      id: 'r${now.microsecondsSinceEpoch}-${state.length}',
      error: error,
      stack: stack.toString(),
      appVersion: env.appVersion,
      os: env.os,
      device: env.device,
      now: now,
      anonId: env.anonId,
      privateStrings: privateStrings,
    );
    state = enqueueReport(state, report);
  }

  /// Gửi hàng đợi nếu được phép và có mạng. Trả số báo lỗi đã gửi; thất bại thì giữ nguyên hàng đợi.
  Future<int> flush() async {
    final canSend = canSendCrashReports(
      ref.read(privacyProvider),
      currentVersion: ref.read(privacyPolicyVersionProvider),
      flags: ref.read(remoteFlagsProvider),
    );
    final batch = flushable(
      state,
      canSend: canSend,
      offline: ref.read(offlineProvider),
    );
    final sink = ref.read(crashSinkProvider);
    if (batch.isEmpty || sink == null) return 0;
    try {
      await sink.send(batch);
    } catch (_) {
      return 0;
    }
    final ids = {for (final r in batch) r.id};
    state = [
      for (final r in state)
        if (!ids.contains(r.id)) r,
    ];
    return batch.length;
  }

  void clear() => state = const [];
}

final crashReportsProvider =
    NotifierProvider<CrashReportsNotifier, List<CrashReport>>(
      CrashReportsNotifier.new,
    );

/// Tải cờ từ xa một lần khi mở app (không chặn giao diện; lỗi/ngoại tuyến thì giữ mặc định bật).
final remoteFlagsBootProvider = FutureProvider<void>((ref) async {
  await ref.read(remoteFlagsProvider.notifier).refresh();
});
