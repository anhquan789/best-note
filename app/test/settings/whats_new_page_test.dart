import 'package:best_note/l10n/l10n.dart' show viLocalizations;
import 'package:best_note/l10n/app_localizations.dart';
import 'package:best_note/core/env/app_env.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/features/settings/release_notes.dart';
import 'package:best_note/features/settings/settings_catalog.dart';
import 'package:best_note/features/settings/whats_new_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_fonts.dart';

Future<void> open(WidgetTester tester, {required String version, double scale = 1}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(ProviderScope(
    overrides: [appInfoProvider.overrideWithValue(AppInfo(version: version, build: '1', platform: 'iOS'))],
    child: MaterialApp(
      theme: buildTheme(Brightness.light),
      builder: (ctx, w) => MediaQuery(data: MediaQuery.of(ctx).copyWith(textScaler: TextScaler.linear(scale)), child: w!),
      home: const Scaffold(body: WhatsNewPage()),
    ),
  ));
  await tester.pump();
}

void main() {
  setUpAll(loadTestFonts);

  test('mục "Có gì mới" dẫn tới màn thật và không cần đăng nhập', () {
    final item = [for (final g in settingsGroups) ...g.items].firstWhere((i) => i.id == 'whatsnew');
    expect(item.route, '/settings/whatsnew');
    expect(item.needsAuth, isFalse);
  });

  test('dữ liệu ghi chú phát hành: có bản, mới nhất đứng đầu, phiên bản không trùng, mỗi bản có mục', () {
    expect(releaseNotes, isNotEmpty);
    final versions = [for (final r in releaseNotes) r.version];
    expect(versions.toSet().length, versions.length);
    for (var i = 1; i < releaseNotes.length; i++) {
      expect(releaseNotes[i - 1].date.isAfter(releaseNotes[i].date), isTrue, reason: 'bản ${releaseNotes[i - 1].version} phải mới hơn ${releaseNotes[i].version}');
    }
    for (final r in releaseNotes) {
      expect(r.items(viLocalizations()), isNotEmpty);
    }
  });

  test('bản 0.1.0 có 5 đến 8 câu ngắn ở cả vi/en/ja, không hứa chức năng chưa có (Q220)', () {
    final r = releaseNotes.singleWhere((r) => r.version == '0.1.0');
    final banned = {
      'vi': ['đính kèm', 'thời gian thực', 'cùng sửa', 'lịch sử phiên bản'],
      'en': ['attachment', 'real time', 'real-time', 'version history'],
      'ja': ['添付', 'リアルタイム', '共同編集', 'バージョン履歴'],
    };
    for (final lang in banned.keys) {
      final items = r.items(lookupAppLocalizations(Locale(lang)));
      expect(items.length, inInclusiveRange(5, 8), reason: lang);
      expect(items.toSet().length, items.length, reason: lang);
      for (final i in items) {
        expect(i.length, lessThanOrEqualTo(120), reason: '$lang: $i');
        for (final word in banned[lang]!) {
          expect(i.toLowerCase(), isNot(contains(word)), reason: lang);
        }
      }
    }
  });

  testWidgets('hiện từng bản với số phiên bản và các mục thay đổi', (tester) async {
    await open(tester, version: '0.0.1');
    for (final r in releaseNotes) {
      await tester.scrollUntilVisible(find.byKey(Key('whatsnew-${r.version}')), 200, scrollable: find.byType(Scrollable).first);
      expect(find.byKey(Key('whatsnew-${r.version}')), findsOneWidget);
      expect(find.text(r.items(viLocalizations()).first), findsOneWidget);
    }
  });

  testWidgets('chỉ bản đang dùng có nhãn "Bạn đang dùng"', (tester) async {
    await open(tester, version: releaseNotes.first.version);
    expect(find.text('Bạn đang dùng'), findsOneWidget);
    expect(find.descendant(of: find.byKey(Key('whatsnew-${releaseNotes.first.version}')), matching: find.text('Bạn đang dùng')), findsOneWidget);
  });

  testWidgets('phiên bản không có trong danh sách thì không gắn nhãn nào', (tester) async {
    await open(tester, version: '0.0.1');
    expect(find.text('Bạn đang dùng'), findsNothing);
  });

  testWidgets('chữ 200% không tràn', (tester) async {
    await open(tester, version: releaseNotes.first.version, scale: 2);
    expect(tester.takeException(), isNull);
  });
}
