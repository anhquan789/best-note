import 'dart:io';

import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/db/database_file_name.dart';
import 'package:best_note/data/db/kept_copies.dart';
import 'package:best_note/data/db/set_aside.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/export_providers.dart';
import 'package:best_note/data/providers/rescue_providers.dart';
import 'package:best_note/features/settings/local_data_page.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_fonts.dart';

/// Q340: màn "Dữ liệu trên máy này" liệt kê bản giữ lại của tài khoản đang mở.
final _vi = lookupAppLocalizations(const Locale('vi'));

void main() {
  setUpAll(loadTestFonts);

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 30; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Directory temp(WidgetTester tester) {
    final dir = Directory.systemTemp.createTempSync('kept_ui');
    addTearDown(() => dir.deleteSync(recursive: true));
    return dir;
  }

  Future<Directory> open(WidgetTester tester, {List<String> accounts = const ['u1'], DeleteFile? delete}) async {
    await tester.binding.setSurfaceSize(const Size(402, 874));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final dir = temp(tester);
    await tester.runAsync(() async {
      var day = 1;
      for (final uid in accounts) {
        final name = databaseFileNameFor(uid);
        File('${dir.path}${Platform.pathSeparator}$name').writeAsBytesSync(List.filled(2048, 1));
        await setAsideDatabase(dir, name, now: DateTime.utc(2026, 12, day++, 5));
      }
    });
    await tester.pumpWidget(ProviderScope(
      overrides: [
        currentUserIdProvider.overrideWithValue('u1'),
        databaseDirProvider.overrideWithValue(() async => dir),
        exportTempDirProvider.overrideWithValue(() async => dir),
        if (delete != null) keptFileDeleteProvider.overrideWithValue(delete),
      ],
      child: MaterialApp(theme: buildTheme(Brightness.light), locale: const Locale('vi'), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales, home: const Scaffold(body: LocalDataPage())),
    ));
    await settle(tester);
    return dir;
  }

  Future<List<KeptCopy>> copies(WidgetTester tester, Directory dir) async => (await tester.runAsync(() => listKeptCopies(dir, databaseFileNameFor('u1'))))!;

  Future<void> tap(WidgetTester tester, String key) async {
    final f = find.byKey(Key(key));
    await tester.ensureVisible(f);
    await tester.pump();
    await tester.tap(f);
    await settle(tester);
  }

  testWidgets('không có bản nào thì không hiện mục', (tester) async {
    await open(tester, accounts: const []);
    expect(find.byKey(const Key('kept-head')), findsNothing);
  });

  testWidgets('chỉ liệt kê bản của tài khoản đang mở', (tester) async {
    await open(tester, accounts: const ['u1', 'u2']);
    expect(find.byKey(const Key('kept-head')), findsOneWidget);
    expect(find.byKey(const Key('kept-delete-0')), findsOneWidget);
    expect(find.byKey(const Key('kept-delete-1')), findsNothing);
    expect(find.textContaining('2,0 KB'), findsOneWidget);
  });

  testWidgets('lưu phần còn đọc được: tệp không đọc nổi thì nói rõ, bản còn nguyên', (tester) async {
    final dir = await open(tester);
    await tap(tester, 'kept-save-0');
    await settle(tester);
    expect(find.byKey(const Key('kept-result')), findsOneWidget);
    expect((await copies(tester, dir)).length, 1);
  });

  testWidgets('xóa phải xác nhận; "Giữ lại" thì không xóa, đồng ý thì mục biến mất', (tester) async {
    final dir = await open(tester);
    await tap(tester, 'kept-delete-0');
    expect(find.text(_vi.keptDeleteText), findsOneWidget);
    await tap(tester, 'kept-delete-no');
    expect((await copies(tester, dir)).length, 1);
    await tap(tester, 'kept-delete-0');
    await tap(tester, 'kept-delete-yes');
    expect(await copies(tester, dir), isEmpty);
    expect(find.byKey(const Key('kept-head')), findsNothing);
  });

  testWidgets('xóa hỏng: báo đúng, bản còn đó để thử lại', (tester) async {
    final dir = await open(tester, delete: (f) async => throw FileSystemException('hỏng', f.path));
    await tap(tester, 'kept-delete-0');
    await tap(tester, 'kept-delete-yes');
    expect(find.text(_vi.keptDeleteFail), findsOneWidget);
    expect(find.byKey(const Key('kept-delete-0')), findsOneWidget);
    expect((await copies(tester, dir)).length, 1);
  });

  testWidgets('bản đang chuyển dở: không cho xóa, nói rõ vì sao', (tester) async {
    await tester.binding.setSurfaceSize(const Size(402, 874));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final dir = temp(tester);
    final name = databaseFileNameFor('u1');
    final work = Directory('${dir.path}${Platform.pathSeparator}$name.damaged-20261201-000000.moving')..createSync();
    File('${work.path}${Platform.pathSeparator}$name').writeAsStringSync('dở');
    await tester.pumpWidget(ProviderScope(
      overrides: [currentUserIdProvider.overrideWithValue('u1'), databaseDirProvider.overrideWithValue(() async => dir)],
      child: MaterialApp(theme: buildTheme(Brightness.light), locale: const Locale('vi'), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales, home: const Scaffold(body: LocalDataPage())),
    ));
    await settle(tester);
    expect(find.text(_vi.keptMoving), findsOneWidget);
    expect(find.byKey(const Key('kept-delete-0')), findsNothing);
  });
}
