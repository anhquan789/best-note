import 'dart:convert';

import 'package:best_note/bootstrap.dart';
import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/router/app_router.dart';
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

import '../support/test_fonts.dart';
import 'reading_order_test.dart' show readingOrder, violations;

/// Q93: THỨ TỰ ĐỌC (cùng bộ kiểm của Q75) cho các màn đổi ở Q76-Q90, ở vi và ja:
/// Ghi chú mới, Xóa không gian (nút giữ + thao tác thay thế), gợi ý thiết lập lần đầu, trang cần mạng,
/// bảng thao tác ghi chú (chủ sở hữu và người xem), Việc từ cuộc họp (có nút theo người).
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

typedef _Setup = ({String route, WorkspaceRole role, bool fresh, bool noData, bool longPressFirstNote, bool defaultFolder});

_Setup _s(String route, {WorkspaceRole role = WorkspaceRole.owner, bool fresh = false, bool noData = false, bool longPress = false, bool defaultFolder = false}) =>
    (route: route, role: role, fresh: fresh, noData: noData, longPressFirstNote: longPress, defaultFolder: defaultFolder);

final _screens = <String, _Setup>{
  'Ghi chú mới': _s('/notes/new', defaultFolder: true),
  'Xóa không gian': _s('/settings/workspace/delete'),
  'Gợi ý thiết lập lần đầu': _s('/notes', fresh: true),
  'Trang cần mạng': _s('/notes', noData: true),
  'Bảng thao tác (chủ sở hữu)': _s('/notes', longPress: true),
  'Bảng thao tác (người xem)': _s('/notes', role: WorkspaceRole.viewer, longPress: true),
  'Việc từ cuộc họp': _s('/calendar/meetings/tasks'),
};

void main() {
  setUpAll(loadTestFonts);

  for (final lang in ['vi', 'ja']) {
    for (final e in _screens.entries) {
      testWidgets('thứ tự đọc: ${e.key} ($lang)', (tester) async {
        final s = e.value;
        final handle = tester.ensureSemantics();
        var v = const ScopedValues();
        if (s.defaultFolder) v = v.set(defNotesFolder, 'f3');
        if (!s.fresh) v = markSetupOffered(v);
        SharedPreferences.setMockInitialValues({'pref.language': lang, 'pref.scoped': jsonEncode(v.toJson())});
        final sp = await SharedPreferences.getInstance();
        tester.view.physicalSize = const Size(402, 874);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(sp),
            sessionProvider.overrideWith(() => _Sess(s.fresh)),
            currentRoleProvider.overrideWith(() => _Role(s.role)),
            clockProvider.overrideWithValue(() => DateTime(2026, 12, 10, 9)),
            if (s.noData) ...[
              offlineProvider.overrideWith(_Offline.new),
              notesRepositoryProvider.overrideWithValue(const FakeNotesRepository(FakeNotesScenario.empty)),
              syncStatusProvider.overrideWith((ref) => Stream.value(const SyncStatus(mode: SyncMode.offline))),
            ],
          ],
          child: const BestNoteApp(),
        ));
        await tester.pump(const Duration(milliseconds: 500));
        ProviderScope.containerOf(tester.element(find.byType(BestNoteApp))).read(routerProvider).go(s.route);
        for (var i = 0; i < 6; i++) {
          await tester.pump(const Duration(milliseconds: 300));
        }
        if (s.longPressFirstNote) {
          await tester.longPress(find.text('Họp kế hoạch quý 4').first);
          for (var i = 0; i < 3; i++) {
            await tester.pump(const Duration(milliseconds: 300));
          }
        }
        final ns = readingOrder(tester);
        handle.dispose();
        expect(ns, isNotEmpty, reason: '[$lang] ${e.key}: không đọc được nút nào');
        expect(violations(e.key, lang, ns), isEmpty);
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 3));
      });
    }
  }
}
