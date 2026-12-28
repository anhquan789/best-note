// Q374: thông báo trên Android dùng biểu tượng nhỏ riêng (bóng trắng nền trong), không dùng biểu tượng launcher (hiện thành vòng tròn/khối đặc).
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final source = File('lib/data/reminders/flutter_notifications_gateway.dart').readAsStringSync();
  final icon = RegExp(r"AndroidInitializationSettings\('([^']+)'\)").firstMatch(source)?.group(1);

  test('biểu tượng nhỏ là drawable riêng, không phải mipmap launcher', () {
    expect(icon, '@drawable/ic_stat_reminder');
  });

  test('có đủ mọi mật độ, PNG có kênh alpha, đúng cỡ 24dp', () {
    const sizes = {'mdpi': 24, 'hdpi': 36, 'xhdpi': 48, 'xxhdpi': 72, 'xxxhdpi': 96};
    for (final MapEntry(key: density, value: px) in sizes.entries) {
      final f = File('android/app/src/main/res/drawable-$density/ic_stat_reminder.png');
      expect(f.existsSync(), isTrue, reason: f.path);
      final b = f.readAsBytesSync();
      int u32(int at) => b.buffer.asByteData().getUint32(at);
      expect((u32(16), u32(20)), (px, px), reason: f.path);
      expect(b[25], anyOf(4, 6), reason: 'cần alpha: ${f.path}'); // PNG color type: xám+alpha hoặc RGBA
    }
  });

  test('bản release không lược mất (chỉ được gọi bằng tên từ Dart)', () {
    final keep = File('android/app/src/main/res/raw/keep.xml');
    expect(keep.existsSync(), isTrue);
    expect(keep.readAsStringSync(), contains('@drawable/ic_stat_reminder'));
  });
}
