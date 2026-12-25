import 'package:best_note/bootstrap.dart';
import 'package:best_note/core/router/app_router.dart' show routerProvider;
import 'package:best_note/core/router/guards.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/data/fake/fake_notification_inbox_repository.dart';
import 'package:best_note/data/providers/inbox_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/golden_comparator.dart';
import '../support/test_fonts.dart';

/// Q70: golden 8 màn chính × vi/en/ja × sáng/tối, chữ 100%: khóa bố cục theo ngôn ngữ (Q57/Q63 đã duyệt tràn nhưng chưa khóa bằng ảnh).
/// Chạy qua `BestNoteApp` thật (router, theme, ngôn ngữ như app), dữ liệu giả có sẵn và đồng hồ cố định để ảnh ổn định.
/// Cập nhật ảnh: `cd app && flutter test --update-goldens test/golden/key_screens_multilang_test.dart` (xem docs/features/golden-multilang-key-screens/README.md).
class _Sess extends SessionNotifier {
  @override
  SessionState build() => const SessionState(signedIn: true, consented: true, workspaceChosen: true);
}

/// Thứ Năm 10/12/2026 09:00 giờ Việt Nam.
final _now = DateTime.utc(2026, 12, 10, 2);

const _screens = {
  'notes': '/notes',
  'editor': '/notes/edit/n2',
  'day': '/calendar/day',
  'event': '/calendar/event/e1',
  'search': '/notes/search',
  'settings': '/settings',
  'plan': '/settings/plan',
  'notifications': '/notifications',
};

void main() {
  setUpAll(() async {
    await loadTestFonts();
    useTolerantGoldenComparator();
  });

  for (final lang in ['vi', 'en', 'ja']) {
    for (final entry in _screens.entries) {
      for (final dark in [false, true]) {
        final name = 'key_${entry.key}_${lang}_${dark ? 'dark' : 'light'}';
        testWidgets('golden $name', (tester) async {
          // Khung nhỏ (300x440) để tổng dung lượng ảnh vừa ngân sách; vẫn đủ rộng để lộ chữ dài của từng ngôn ngữ.
          tester.view.physicalSize = const Size(300, 440);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          SharedPreferences.setMockInitialValues({'pref.language': lang, if (dark) 'pref.themeMode': 'dark'});
          final sp = await SharedPreferences.getInstance();
          await tester.pumpWidget(ProviderScope(
            overrides: [
              sharedPreferencesProvider.overrideWithValue(sp),
              sessionProvider.overrideWith(_Sess.new),
              clockProvider.overrideWithValue(() => _now),
              // Kho thông báo giả mặc định lấy giờ máy: ghim cùng đồng hồ để ảnh không đổi theo giờ chạy.
              inboxRepositoryProvider.overrideWithValue(FakeNotificationInboxRepository(FakeInboxScenario.normal, _now)),
            ],
            child: const BestNoteApp(),
          ));
          await tester.pump(const Duration(milliseconds: 500));
          ProviderScope.containerOf(tester.element(find.byType(BestNoteApp))).read(routerProvider).go(entry.value);
          for (var i = 0; i < 6; i++) {
            await tester.pump(const Duration(milliseconds: 300));
          }
          expect(tester.takeException(), isNull, reason: 'không lỗi dựng/tràn ở $name');
          await expectLater(find.byType(MaterialApp), matchesGoldenFile('$name.png'));
          await tester.pumpWidget(const SizedBox());
          await tester.pump(const Duration(seconds: 3));
        });
      }
    }
  }
}
