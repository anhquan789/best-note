import 'package:best_note/core/env/app_env.dart';
import 'package:best_note/data/auth/google_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('dev và staging (cùng project best-note-cfce7) có Web client ID mặc định; prod chưa có project nên không có', () {
    expect(googleServerClientIdFor(Flavor.dev), startsWith('86276681446-'));
    expect(googleServerClientIdFor(Flavor.dev), endsWith('.apps.googleusercontent.com'));
    expect(googleServerClientIdFor(Flavor.staging), googleServerClientIdFor(Flavor.dev));
    expect(googleServerClientIdFor(Flavor.prod), isNull);
  });

  test('--dart-define=GOOGLE_SERVER_CLIENT_ID ghi đè mặc định (kể cả prod)', () {
    expect(googleServerClientIdFor(Flavor.dev, override: 'x.apps.googleusercontent.com'), 'x.apps.googleusercontent.com');
    expect(googleServerClientIdFor(Flavor.prod, override: 'x.apps.googleusercontent.com'), 'x.apps.googleusercontent.com');
    expect(googleServerClientIdFor(Flavor.dev, override: '  '), googleServerClientIdFor(Flavor.dev));
  });

  test('Web client ID khác client iOS của firebase_options (không nhầm loại client)', () {
    expect(googleServerClientIdFor(Flavor.dev), isNot(contains('lo19fjd67lbgsd160a0o2pb1vv465k9a')));
    expect(googleServerClientIdFor(Flavor.dev), isNot(contains('g1n6f2n3tb4ufubsc1ass5ti52nagd2j'))); // androidClientId
  });
}
