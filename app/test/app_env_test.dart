import 'package:best_note/core/env/app_env.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('ba môi trường có tên hiển thị và hậu tố mã app khác nhau (cài song song được)', () {
    expect({for (final f in Flavor.values) AppEnv.of(f).appName}, hasLength(3));
    expect({for (final f in Flavor.values) AppEnv.of(f).idSuffix}, hasLength(3));
    expect(AppEnv.prod.idSuffix, '');
    expect(AppEnv.dev.idSuffix, '.dev');
    expect(AppEnv.staging.idSuffix, '.staging');
    expect(AppEnv.prod.isProd, isTrue);
    expect(AppEnv.dev.isProd || AppEnv.staging.isProd, isFalse);
  });

  test('fromDefine đọc dev, staging, prod', () {
    expect(AppEnv.fromDefine('dev'), AppEnv.dev);
    expect(AppEnv.fromDefine('staging'), AppEnv.staging);
    expect(AppEnv.fromDefine('prod'), AppEnv.prod);
  });

  test('không đặt: dev ở debug; giá trị lạ ném lỗi ở debug', () {
    expect(AppEnv.fromDefine(''), AppEnv.dev);
    expect(() => AppEnv.fromDefine('production'), throwsArgumentError);
  });

  test('email hỗ trợ: bản prod không dùng địa chỉ giữ chỗ .example; dev/staging có địa chỉ thử', () {
    final prod = AppEnv.prod.supportEmail;
    expect(prod == null || !prod.endsWith('.example'), isTrue, reason: 'prod=$prod');
    for (final e in [AppEnv.dev, AppEnv.staging]) {
      expect(e.supportEmail, isNotNull);
      expect(e.supportEmail, contains('@'));
    }
  });
}
