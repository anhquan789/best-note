import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../data/errors/crash_reporter.dart';
import '../widgets/app_error_block.dart';

/// Bắt lỗi toàn cục: lỗi khung giao diện (build, callback), lỗi nền tảng; thay màn đỏ bằng khối "Có lỗi xảy ra".
/// Trình xử lý cũ vẫn được gọi (nhật ký console/test). Trả về hàm gỡ cài đặt, trả mọi thứ về như trước.
void Function() installGlobalErrorHandling(CrashReporter reporter) {
  final prevFlutter = FlutterError.onError;
  final prevPlatform = PlatformDispatcher.instance.onError;
  final prevBuilder = ErrorWidget.builder;
  FlutterError.onError = (details) {
    reporter.record(ErrorSource.flutter, details.exception, details.stack);
    (prevFlutter ?? FlutterError.presentError)(details);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    reporter.record(ErrorSource.platform, error, stack);
    return true;
  };
  ErrorWidget.builder = (_) => const AppErrorBlock();
  return () {
    FlutterError.onError = prevFlutter;
    PlatformDispatcher.instance.onError = prevPlatform;
    ErrorWidget.builder = prevBuilder;
  };
}

/// Chạy [body] trong vùng bảo vệ: lỗi không bắt của Future/Timer vào nhật ký thay vì làm sập app.
Future<void> runGuarded(CrashReporter reporter, Future<void> Function() body) async {
  try {
    await runZonedGuarded(body, (error, stack) => reporter.record(ErrorSource.zone, error, stack));
  } catch (error, stack) {
    reporter.record(ErrorSource.zone, error, stack);
  }
}
