import 'dart:convert';

import 'package:best_note/bootstrap.dart';
import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/router/app_router.dart' show routerProvider;
import 'package:best_note/core/router/guards.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/data/fake/fake_notes_repository.dart';
import 'package:best_note/data/providers/notes_providers.dart';
import 'package:best_note/data/providers/sync_providers.dart';
import 'package:best_note/data/settings/notes_prefs.dart';
import 'package:best_note/data/settings/setting_scopes.dart';
import 'package:best_note/data/settings/setup_flow.dart';
import 'package:best_note/data/sync/sync_coordinator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/golden_comparator.dart';
import '../support/test_fonts.dart';

/// Q91: golden cho các màn đổi giao diện ở Q76-Q89, × vi/en/ja × sáng/tối, chữ 100%, khung 300x440 như bộ Q70.
/// Chạy qua `BestNoteApp` thật, dữ liệu giả có sẵn, đồng hồ cố định.
/// Cập nhật ảnh: `cd app && flutter test --update-goldens test/golden/new_screens_golden_test.dart` (xem docs/features/golden-new-screens/README.md).
class _Sess extends SessionNotifier {
  _Sess(this.fresh);
  final bool fresh;
  @override
  SessionState build() {
    signedInThisRun = fresh;
    return const SessionState(signedIn: true, consented: true, workspaceChosen: true);
  }
}

class _Role extends CurrentRoleNotifier {
  _Role(this.r);
  final WorkspaceRole r;
  @override
  WorkspaceRole build() => r;
}

class _Offline extends OfflineNotifier {
  @override
  bool build() => true;
}

final _now = DateTime.utc(2026, 12, 10, 2);

typedef _Setup = ({String route, WorkspaceRole role, bool freshLogin, bool noData, bool defaultFolder, bool longPressFirstNote, bool offered});

final _screens = <String, _Setup>{
  'newnote': (route: '/notes/new', role: WorkspaceRole.owner, freshLogin: false, noData: false, defaultFolder: true, longPressFirstNote: false, offered: true),
  'deletews': (route: '/settings/workspace/delete', role: WorkspaceRole.owner, freshLogin: false, noData: false, defaultFolder: false, longPressFirstNote: false, offered: true),
  'setupoffer': (route: '/notes', role: WorkspaceRole.owner, freshLogin: true, noData: false, defaultFolder: false, longPressFirstNote: false, offered: false),
  'nodata': (route: '/notes', role: WorkspaceRole.owner, freshLogin: false, noData: true, defaultFolder: false, longPressFirstNote: false, offered: true),
  'actionsowner': (route: '/notes', role: WorkspaceRole.owner, freshLogin: false, noData: false, defaultFolder: false, longPressFirstNote: true, offered: true),
  'actionsviewer': (route: '/notes', role: WorkspaceRole.viewer, freshLogin: false, noData: false, defaultFolder: false, longPressFirstNote: true, offered: true),
};

/// Chiều cao khung riêng cho màn dài: nút giữ để xóa nằm cuối trang, bảng thao tác chủ sở hữu có 6 mục.
const _heights = {'deletews': 900.0, 'actionsowner': 560.0};

void main() {
  setUpAll(() async {
    await loadTestFonts();
    useTolerantGoldenComparator();
  });

  for (final lang in ['vi', 'en', 'ja']) {
    for (final entry in _screens.entries) {
      for (final dark in [false, true]) {
        final name = 'new_${entry.key}_${lang}_${dark ? 'dark' : 'light'}';
        testWidgets('golden $name', (tester) async {
          final s = entry.value;
          tester.view.physicalSize = Size(300, _heights[entry.key] ?? 440);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          SharedPreferences.setMockInitialValues({
            'pref.language': lang,
            if (dark) 'pref.themeMode': 'dark',
            'pref.scoped': jsonEncode(_scoped(s).toJson()),
          });
          final sp = await SharedPreferences.getInstance();
          await tester.pumpWidget(ProviderScope(
            overrides: [
              sharedPreferencesProvider.overrideWithValue(sp),
              sessionProvider.overrideWith(() => _Sess(s.freshLogin)),
              clockProvider.overrideWithValue(() => _now),
              currentRoleProvider.overrideWith(() => _Role(s.role)),
              if (s.noData) ...[
                offlineProvider.overrideWith(_Offline.new),
                syncBlockProvider.overrideWithValue(SyncBlock.none), // đồng bộ đang chạy: giữ câu hứa đồng bộ (chưa chạy được: sync/offline_copy_truth_test.dart)
                notesRepositoryProvider.overrideWithValue(const FakeNotesRepository(FakeNotesScenario.empty)),
                syncStatusProvider.overrideWith((ref) => Stream.value(const SyncStatus(mode: SyncMode.offline))),
              ],
            ],
            child: const BestNoteApp(),
          ));
          await tester.pump(const Duration(milliseconds: 500));
          final c = ProviderScope.containerOf(tester.element(find.byType(BestNoteApp)));
          c.read(routerProvider).go(s.route);
          for (var i = 0; i < 6; i++) {
            await tester.pump(const Duration(milliseconds: 300));
          }
          if (s.longPressFirstNote) {
            await tester.longPress(find.text('Họp kế hoạch quý 4').first);
            for (var i = 0; i < 3; i++) {
              await tester.pump(const Duration(milliseconds: 300));
            }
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

/// Cài đặt gieo sẵn: thư mục mặc định (nếu cần) và đã gợi ý thiết lập (để bảng gợi ý không che các màn khác).
ScopedValues _scoped(_Setup s) {
  var v = const ScopedValues();
  if (s.defaultFolder) v = v.set(defNotesFolder, 'f3');
  if (s.offered) v = markSetupOffered(v);
  return v;
}
