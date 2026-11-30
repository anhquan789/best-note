import 'dart:async';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';

/// Máy thử mặc định en_US; app theo ngôn ngữ máy khi được hỗ trợ, nên cố định tiếng Việt để mọi test (và golden) ổn định.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  setUp(() {
    final b = TestWidgetsFlutterBinding.ensureInitialized();
    b.platformDispatcher.localesTestValue = const [Locale('vi', 'VN')];
    b.platformDispatcher.localeTestValue = const Locale('vi', 'VN');
    addTearDown(() {
      b.platformDispatcher.clearLocalesTestValue();
      b.platformDispatcher.clearLocaleTestValue();
    });
  });
  await testMain();
}
