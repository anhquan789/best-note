import 'dart:io';

import 'package:best_note/core/env/app_env.dart';
import 'package:best_note/firebase_options_dev.dart' as dev;
import 'package:best_note/firebase_options_staging.dart' as staging;
import 'package:flutter_test/flutter_test.dart';

/// URL scheme của Google Sign-In trong Info.plist đi qua biến build `GOOGLE_REVERSED_CLIENT_ID` theo từng cấu hình; mỗi flavor phải trỏ đúng iosClientId của firebase_options (lệch là đăng nhập iOS không quay lại được app).
void main() {
  final pbx = File('ios/Runner.xcodeproj/project.pbxproj').readAsStringSync();
  String reversed(String iosClientId) => 'com.googleusercontent.apps.${iosClientId.replaceFirst('.apps.googleusercontent.com', '')}';

  test('Info.plist dùng biến GOOGLE_REVERSED_CLIENT_ID làm URL scheme', () {
    final plist = File('ios/Runner/Info.plist').readAsStringSync();
    expect(plist, contains('CFBundleURLSchemes'));
    expect(plist, contains(r'$(GOOGLE_REVERSED_CLIENT_ID)'));
  });

  for (final f in [Flavor.dev, Flavor.staging]) {
    test('${f.name}: mọi cấu hình build của flavor có scheme đảo ngược của iosClientId', () {
      final id = (f == Flavor.dev ? dev.DefaultFirebaseOptions.ios : staging.DefaultFirebaseOptions.ios).iosClientId!;
      final name = f == Flavor.dev ? 'Best Note Dev' : 'Best Note Staging';
      final blocks = RegExp('APP_DISPLAY_NAME = "$name";[^}]*?GOOGLE_REVERSED_CLIENT_ID = "([^"]+)";').allMatches(pbx).toList();
      expect(blocks.length, greaterThanOrEqualTo(3), reason: 'Debug/Release/Profile');
      for (final m in blocks) {
        expect(m.group(1), reversed(id));
      }
    });
  }

  test('prod chưa có project: scheme giữ chỗ, không trùng của flavor khác', () {
    final prod = RegExp('APP_DISPLAY_NAME = "Best Note";[^}]*?GOOGLE_REVERSED_CLIENT_ID = "([^"]+)";').allMatches(pbx);
    expect(prod, isNotEmpty);
    for (final m in prod) {
      expect(m.group(1), isNot(startsWith('com.googleusercontent.apps.')));
    }
  });
}
