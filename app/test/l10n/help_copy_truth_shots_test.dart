import 'dart:io';
import 'dart:ui' as ui;

import 'package:best_note/bootstrap.dart';
import 'package:best_note/core/router/app_router.dart';
import 'package:best_note/core/router/guards.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/data/providers/reminder_providers.dart' show releaseModeProvider;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/route_sweep.dart';
import '../support/test_fonts.dart';

/// Ảnh cho docs/features/help-copy-truth/screenshots (chỉ khi có SHOTS_DIR): Cài đặt ở bản phát hành, sáng/tối.
void main() {
  setUpAll(loadTestFonts);
  final dir = Platform.environment['SHOTS_DIR'];
  for (final dark in [false, true]) {
    testWidgets('ảnh Cài đặt ${dark ? 'tối' : 'sáng'}', (tester) async {
      tester.view.physicalSize = const Size(402, 1500);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({'pref.themeMode': dark ? 'dark' : 'light'});
      final sp = await SharedPreferences.getInstance();
      await tester.pumpWidget(ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(sp),
          sessionProvider.overrideWith(() => FixedSession(routeSweepSessions.first)),
          releaseModeProvider.overrideWithValue(true),
        ],
        child: const BestNoteApp(),
      ));
      await tester.pump(const Duration(seconds: 1));
      ProviderScope.containerOf(tester.element(find.byType(BestNoteApp))).read(routerProvider).go('/settings');
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 400));
      }
      final boundary = tester.renderObject<RenderRepaintBoundary>(find.byType(RepaintBoundary).first);
      await tester.runAsync(() async {
        final image = await boundary.toImage(pixelRatio: 2);
        final bytes = (await image.toByteData(format: ui.ImageByteFormat.png))!;
        File('$dir/settings-${dark ? 'dark' : 'light'}.png')
          ..createSync(recursive: true)
          ..writeAsBytesSync(bytes.buffer.asUint8List());
      });
    }, skip: dir == null);
  }
}
