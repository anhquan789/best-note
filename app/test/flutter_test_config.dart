import 'dart:async';
import 'dart:ui';

import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/l10n/formats.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/rules_check.dart';

const _connectivityMethod = MethodChannel('dev.fluttercommunity.plus/connectivity');
const _connectivityEvents = MethodChannel('dev.fluttercommunity.plus/connectivity_status');

/// Máy thử mặc định en_US; app theo ngôn ngữ máy khi được hỗ trợ, nên cố định tiếng Việt để mọi test (và golden) ổn định.
/// Mạng: plugin connectivity_plus không có trên máy chạy test, nên giả lập "đang có Wi-Fi" cho mọi test (test nào cần mất mạng
/// thì ghi đè `connectivityServiceProvider` hoặc `offlineProvider`).
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  // Q393, Q395: mọi kho trong bộ nhớ kiểm như Rules. Dựng dữ liệu máy chủ thì dùng `seed`; bài cố ý ghi dữ liệu sai dùng `checked: false`.
  InMemoryDocStore.defaultCheck = RulesCheck.load().check;
  setUp(() {
    final b = TestWidgetsFlutterBinding.ensureInitialized();
    b.platformDispatcher.localesTestValue = const [Locale('vi', 'VN')];
    b.platformDispatcher.localeTestValue = const Locale('vi', 'VN');
    final m = b.defaultBinaryMessenger;
    m.setMockMethodCallHandler(_connectivityMethod, (c) async => c.method == 'check' ? <String>['wifi'] : null);
    m.setMockMethodCallHandler(_connectivityEvents, (c) async => null);
    addTearDown(() {
      b.platformDispatcher.clearLocalesTestValue();
      b.platformDispatcher.clearLocaleTestValue();
      m.setMockMethodCallHandler(_connectivityMethod, null);
      m.setMockMethodCallHandler(_connectivityEvents, null);
    });
  });
  await initFormats(); // dữ liệu ngày của intl cho vi/en/ja, như lúc khởi động app
  await testMain();
}
