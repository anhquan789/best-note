import 'package:flutter/foundation.dart' show TargetPlatform, debugDefaultTargetPlatformOverride;
import 'package:flutter_test/flutter_test.dart';

import 'package:best_note/core/env/app_env.dart';
import 'package:best_note/data/firebase/firebase_init.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('dev và staging dùng chung project nhưng khác ứng dụng', () {
    final dev = firebaseOptionsFor(Flavor.dev)!;
    final staging = firebaseOptionsFor(Flavor.staging)!;
    expect(dev.projectId, 'best-note-cfce7');
    expect(staging.projectId, 'best-note-cfce7');
    expect(dev.appId, isNot(staging.appId));
  });

  test('cấu hình trỏ project mới: số project khớp appId, không còn dấu vết project cũ, bundle id đúng flavor, khóa API có dạng khóa công khai', () {
    for (final f in [Flavor.dev, Flavor.staging]) {
      final o = firebaseOptionsFor(f)!;
      expect(o.messagingSenderId, '86276681446');
      expect(o.appId, startsWith('1:86276681446:'));
      expect(o.storageBucket, 'best-note-cfce7.firebasestorage.app');
      expect(o.apiKey, matches(RegExp(r'^AIza[0-9A-Za-z_-]{35}$')));
      expect('$o ${o.asMap}', isNot(contains('teamnotes')));
      expect('$o ${o.asMap}', isNot(contains('115247716196')));
    }
  });

  test('iOS: bundle id đúng từng flavor và có client ID Google của project mới', () {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    final dev = firebaseOptionsFor(Flavor.dev)!, staging = firebaseOptionsFor(Flavor.staging)!;
    expect(dev.iosBundleId, 'com.bestnote.bestNote.dev');
    expect(staging.iosBundleId, 'com.bestnote.bestNote.staging');
    for (final o in [dev, staging]) {
      expect(o.iosClientId, startsWith('86276681446-'));
      expect(o.appId, contains(':ios:'));
    }
  });

  test('prod chưa có cấu hình Firebase nên trả null (không dùng bản của dev)', () {
    expect(firebaseOptionsFor(Flavor.prod), isNull);
  });

  test('flavor không có cấu hình thì không khởi tạo và app vẫn chạy ngoại tuyến', () async {
    var called = false;
    final ok = await initFirebase(AppEnv.prod, initializer: (_) async => called = true);
    expect(ok, isFalse);
    expect(called, isFalse);
  });

  test('khởi tạo thành công trả true và truyền đúng options', () async {
    String? project;
    final ok = await initFirebase(AppEnv.dev, initializer: (o) async => project = o.projectId);
    expect(ok, isTrue);
    expect(project, 'best-note-cfce7');
  });

  test('khởi tạo lỗi không làm sập app: trả false và báo lỗi qua onError', () async {
    Object? err;
    final ok = await initFirebase(AppEnv.staging, initializer: (_) async => throw StateError('x'), onError: (e, _) => err = e);
    expect(ok, isFalse);
    expect(err, isA<StateError>());
  });

  test('bộ khởi tạo mặc định gọi SDK thật; không có plugin (môi trường test) thì lỗi được bắt, app vẫn chạy', () async {
    Object? err;
    final ok = await initFirebase(AppEnv.dev, onError: (e, _) => err = e);
    expect(ok, isFalse);
    expect(err, isNotNull);
  });
}
