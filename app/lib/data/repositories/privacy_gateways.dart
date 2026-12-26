import '../privacy/crash_report.dart';
import '../privacy/remote_flags.dart';

/// Cờ tính năng từ xa (Remote Config). M4: bản thật đọc Firebase Remote Config; lỗi mạng thì giữ cờ cũ, mặc định bật.
abstract class RemoteFlagsGateway {
  Future<RemoteFlags> fetch();
}

/// Nơi nhận báo lỗi đã lọc (Crashlytics hoặc máy chủ). Chỉ gọi khi người dùng đã đồng ý và người vận hành chưa tắt.
abstract class CrashSink {
  Future<void> send(List<CrashReport> reports);
}
