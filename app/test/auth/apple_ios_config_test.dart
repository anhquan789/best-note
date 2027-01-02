import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Sign in with Apple: dev/staging có entitlements riêng (App ID đã bật capability), prod chưa có App ID nên không khai.
void main() {
  final pbx = File('ios/Runner.xcodeproj/project.pbxproj').readAsStringSync();

  for (final f in ['dev', 'staging']) {
    test('$f: entitlements có com.apple.developer.applesignin và mọi cấu hình build trỏ tới nó', () {
      final e = File('ios/Runner/Runner-$f.entitlements').readAsStringSync();
      expect(e, contains('com.apple.developer.applesignin'));
      final name = f == 'dev' ? 'Best Note Dev' : 'Best Note Staging';
      final m = RegExp('APP_DISPLAY_NAME = "$name";[^}]*?CODE_SIGN_ENTITLEMENTS = "Runner/Runner-$f.entitlements";').allMatches(pbx);
      expect(m.length, greaterThanOrEqualTo(3), reason: 'Debug/Release/Profile');
    });
  }

  test('prod không khai entitlements Apple; không có khóa/bí mật trong ios/', () {
    expect(RegExp(r'APP_DISPLAY_NAME = "Best Note";[^}]*?CODE_SIGN_ENTITLEMENTS').hasMatch(pbx), isFalse);
    final files = Directory('ios').listSync(recursive: true).whereType<File>().map((f) => f.path);
    expect(files.where((p) => p.endsWith('.p8') || p.endsWith('.p12') || p.endsWith('GoogleService-Info.plist')), isEmpty);
  });
}
