import 'dart:io';

import 'package:best_note/core/env/app_env.dart';
import 'package:best_note/core/env/app_link.dart';
import 'package:best_note/data/errors/redact_route.dart';
import 'package:best_note/data/workspace/cloud_invites.dart';
import 'package:flutter_test/flutter_test.dart';

/// Q194: liên kết mời dạng scheme riêng của app. Scheme theo mã định danh app (một hằng) và mỗi flavor một scheme.
void main() {
  const code = 'a.Abc_def-ghiJKLmnopQRStuvwxyz0123456789ABCDE';

  test('scheme: một hằng theo mã định danh app, mỗi flavor một scheme, hợp lệ theo RFC 3986', () {
    expect(appLinkScheme(AppEnv.prod), appLinkIdentifier);
    expect(appLinkScheme(AppEnv.dev), '$appLinkIdentifier.dev');
    expect(appLinkScheme(AppEnv.staging), '$appLinkIdentifier.staging');
    expect({appLinkScheme(AppEnv.prod), appLinkScheme(AppEnv.dev), appLinkScheme(AppEnv.staging)}.length, 3);
    for (final e in [AppEnv.prod, AppEnv.dev, AppEnv.staging]) {
      expect(RegExp(r'^[a-z][a-z0-9+.\-]*$').hasMatch(appLinkScheme(e)), isTrue, reason: appLinkScheme(e));
    }
    expect(appLinkIdentifier.contains('_'), isFalse, reason: 'dấu gạch dưới không hợp lệ trong scheme');
    expect(appLinkIdentifier.toLowerCase(), appLinkIdentifier, reason: 'không dùng tên thương hiệu chưa chốt: chỉ mã định danh');
  });

  test('inviteLink dựng liên kết; mở lại ra đúng đường dẫn /join/<mã>; dán liên kết vào ô nhập vẫn ra mã', () {
    for (final e in [AppEnv.prod, AppEnv.dev]) {
      final link = inviteLink(e, code);
      expect(link, '${appLinkScheme(e)}://join/$code');
      expect(routeForAppLink(Uri.parse(link), e), '/join/$code');
      expect(inviteCodeFrom(link), code, reason: 'nhập tay bằng cách dán liên kết cũng được');
    }
  });

  test('bản dev KHÔNG nhận liên kết của bản prod (và ngược lại): mỗi flavor chỉ nhận scheme của mình', () {
    final prodLink = Uri.parse(inviteLink(AppEnv.prod, code));
    final devLink = Uri.parse(inviteLink(AppEnv.dev, code));
    expect(routeForAppLink(prodLink, AppEnv.dev), isNull);
    expect(routeForAppLink(devLink, AppEnv.prod), isNull);
    expect(routeForAppLink(devLink, AppEnv.staging), isNull);
  });

  test('liên kết lạ bị bỏ: sai scheme, sai host, thiếu/thừa đoạn đường dẫn, mã sai ký tự hay quá dài, có userinfo/cổng', () {
    final s = appLinkScheme(AppEnv.prod);
    for (final bad in [
      'https://join/$code',
      'http://example.com/join/$code',
      'javascript://join/$code',
      '$s://notes/$code',
      '$s://join',
      '$s://join/',
      '$s://join/$code/extra',
      '$s://join/%2e%2e',
      '$s://join/a%2Fb',
      '$s://join/${'a' * 200}',
      '$s://join/co thể',
      '$s://user@join/$code',
      '$s://join:8080/$code',
      '$s:join/$code',
      '$s://join//$code',
    ]) {
      expect(routeForAppLink(Uri.parse(bad), AppEnv.prod), isNull, reason: bad);
    }
  });

  test('scheme và host không phân biệt hoa thường; query và fragment bị bỏ, không lọt vào đường dẫn', () {
    final s = appLinkScheme(AppEnv.prod).toUpperCase();
    expect(routeForAppLink(Uri.parse('$s://JOIN/$code?utm=1#x'), AppEnv.prod), '/join/$code');
  });

  test('mã được mã hóa phần trăm cho an toàn khi ghép vào đường dẫn', () {
    expect(inviteLink(AppEnv.prod, 'a b'), isNot(contains(' ')));
    expect(routeForAppLink(Uri.parse(inviteLink(AppEnv.prod, 'a b')), AppEnv.prod), isNull, reason: 'mã ngoài bộ ký tự hợp lệ không được mở');
  });

  test('nhật ký không lộ mã: đường dẫn /join/... luôn bị che', () {
    expect(redactRoute(routeForAppLink(Uri.parse(inviteLink(AppEnv.prod, code)), AppEnv.prod)!), '/join/…');
    expect(redactRoute('/join/$code?x=1'), '/join/…');
  });

  test('cấu hình gốc khớp hằng Dart: Android (mỗi flavor một scheme) và iOS dùng đúng mã định danh', () {
    final gradle = File('android/app/build.gradle.kts').readAsStringSync();
    final manifest = File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
    expect(manifest, contains('android:scheme="\${appLinkScheme}"'));
    expect(manifest, contains('android:host="join"'));
    for (final e in [AppEnv.prod, AppEnv.dev, AppEnv.staging]) {
      expect(gradle, contains('manifestPlaceholders["appLinkScheme"] = "${appLinkScheme(e)}"'), reason: e.flavor.name);
    }
    expect(File('ios/Runner/Info.plist').readAsStringSync(), contains(r'$(APP_LINK_SCHEME)'));
    // iOS có mã gói riêng cho từng flavor: MỌI cấu hình build phải mang scheme của đúng flavor đó, không thì liên kết của bản dev/staging mở nhầm hoặc không mở.
    final pbx = File('ios/Runner.xcodeproj/project.pbxproj').readAsStringSync();
    for (final e in [AppEnv.prod, AppEnv.dev, AppEnv.staging]) {
      final blocks = RegExp('APP_LINK_SCHEME = "([^"]+)";[^}]*?PRODUCT_BUNDLE_IDENTIFIER = com\\.bestnote\\.bestNote${RegExp.escape(e.idSuffix)};').allMatches(pbx).toList();
      expect(blocks.length, greaterThanOrEqualTo(3), reason: '${e.flavor.name}: Debug/Release/Profile');
      expect(blocks.map((m) => m.group(1)).toSet(), {appLinkScheme(e)}, reason: e.flavor.name);
    }
  });

  test('tắt bộ xử lý deep link mặc định của Flutter: chỉ app_links nhận liên kết (không mở trang lạ, không bỏ qua bước kiểm liên kết)', () {
    expect(File('android/app/src/main/AndroidManifest.xml').readAsStringSync(), matches(RegExp(r'flutter_deeplinking_enabled"\s+android:value="false"')));
    expect(File('ios/Runner/Info.plist').readAsStringSync(), matches(RegExp(r'<key>FlutterDeepLinkingEnabled</key>\s*<false/>')));
  });
}
