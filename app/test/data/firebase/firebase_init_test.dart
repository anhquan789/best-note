import 'package:flutter_test/flutter_test.dart';

import 'package:best_note/core/env/app_env.dart';
import 'package:best_note/data/firebase/firebase_init.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('dev và staging dùng chung project nhưng khác ứng dụng', () {
    final dev = firebaseOptionsFor(Flavor.dev)!;
    final staging = firebaseOptionsFor(Flavor.staging)!;
    expect(dev.projectId, 'teamnotes-dev');
    expect(staging.projectId, 'teamnotes-dev');
    expect(dev.appId, isNot(staging.appId));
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
    expect(project, 'teamnotes-dev');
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
