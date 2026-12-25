import 'dart:io';

import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/providers/sync_providers.dart';
import 'package:best_note/data/sync/rejected_resolver.dart';
import 'package:best_note/features/sync/reject_reason.dart';
import 'package:best_note/features/sync/sync_rejected_page.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/golden_comparator.dart';
import '../support/test_fonts.dart';

final locales = [for (final c in ['vi', 'en', 'ja']) lookupAppLocalizations(Locale(c))];
final vi = locales.first;

/// Mọi mã mà cổng đẩy có thể trả, đọc THẲNG từ mã nguồn: thêm mã mới mà quên viết câu thì test đỏ.
List<String> gatewayCodes() {
  final src = File('lib/data/firebase/firestore_remote_gateway.dart').readAsStringSync();
  final raw = [for (final m in RegExp(r"PushRejected\('([^']+)'\)").allMatches(src)) m.group(1)!];
  const names = {r'${k.name}': ['note', 'event', 'task'], r'${op.entity}': ['note', 'tag', 'template', 'eventNote', 'comment'], r'${e.why}': ['not_a_json_object', 'folder_name_missing']};
  return [
    for (final code in raw)
      if (!code.contains(r'$'))
        code
      else
        for (final e in names.entries)
          if (code.contains(e.key))
            for (final v in e.value) code.replaceAll(e.key, v),
  ];
}

Future<void> pump(WidgetTester tester, String reason, {bool dark = false, bool comment = false}) async {
  tester.view.physicalSize = const Size(402, 874);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final change = comment
      ? RejectedChange(opId: 'op1', title: '', reason: reason, lines: const ['Mình nghĩ nên chốt trước thứ Sáu.'], canKeepAsNote: false, isComment: true)
      : RejectedChange(opId: 'op1', title: 'Kế hoạch quý', reason: reason, lines: const ['Chốt ngân sách trước thứ Sáu.'], canKeepAsNote: true);
  await tester.pumpWidget(ProviderScope(
    key: UniqueKey(),
    overrides: [rejectedChangeProvider('op1').overrideWith((ref) async => change)],
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildTheme(dark ? Brightness.dark : Brightness.light),
      locale: const Locale('vi'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const Scaffold(body: SyncRejectedPage(opId: 'op1')),
    ),
  ));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() async {
    useTolerantGoldenComparator();
    await loadTestFonts();
  });

  test('mọi mã của cổng đẩy có câu riêng ở cả ba ngôn ngữ, không lộ mã', () {
    final codes = gatewayCodes();
    expect(codes, containsAll(['permission_denied', 'note_locked', 'note_not_found', 'task_purged', 'note_too_large', 'bad_payload:not_a_json_object', 'unsupported_entity:tag']), reason: 'bộ quét phải thật sự đọc được mã');
    for (final l in locales) {
      for (final code in codes) {
        final text = rejectReasonText(l, code);
        expect(text, isNot(l.syncRejReasonUnknown), reason: '${l.localeName}: $code chưa có câu');
        expect(text, isNot(contains(code.split(':').first)), reason: '${l.localeName}: $code lộ mã');
      }
    }
  });

  test('mã lạ dùng câu chung; rỗng dùng câu mặc định; câu chữ sẵn có thì giữ nguyên', () {
    expect(rejectReasonText(vi, 'quota_exceeded'), vi.syncRejReasonUnknown);
    expect(rejectReasonText(vi, 'weird_thing:abc'), vi.syncRejReasonUnknown);
    expect(rejectReasonText(vi, ''), vi.syncRejDefaultReason);
    expect(rejectReasonText(vi, 'Hà Lê hạ vai trò của bạn.'), 'Hà Lê hạ vai trò của bạn.');
    expect(isRejectCode('permission_denied'), isTrue);
    expect(isRejectCode('Hà Lê hạ vai trò của bạn.'), isFalse);
  });

  testWidgets('màn hiện câu dễ hiểu; mã gốc chỉ ở dòng chi tiết kỹ thuật', (tester) async {
    await pump(tester, 'permission_denied');
    expect(find.text(rejectReasonText(vi, 'permission_denied')), findsOneWidget);
    expect(find.text('permission_denied'), findsNothing);
    expect(find.text(vi.syncRejTechDetail('permission_denied')), findsOneWidget);
  });

  testWidgets('mất quyền sửa: không khuyên bấm nút đang khóa', (tester) async {
    for (final l in locales) {
      expect(l.syncRejReasonPermission, isNot(contains(l.syncKeepMine)));
    }
    expect(vi.syncRejReasonPermission, isNot(contains('ghi chú riêng')));
  });

  testWidgets('bình luận: gọi là "Bình luận" và hiện lời đã viết', (tester) async {
    await pump(tester, 'note_locked', comment: true);
    expect(find.text(vi.syncRejTitle(vi.syncEntComment)), findsOneWidget);
    expect(find.text('Mình nghĩ nên chốt trước thứ Sáu.'), findsOneWidget);
  });

  testWidgets('câu chữ hoặc rỗng thì không có dòng chi tiết', (tester) async {
    for (final reason in ['', 'Một câu.']) {
      await pump(tester, reason);
      expect(find.byKey(const Key('rej-tech')), findsNothing, reason: reason);
    }
  });

  for (final dark in [false, true]) {
    testWidgets('ảnh: bình luận ở ghi chú khóa (${dark ? 'tối' : 'sáng'})', (tester) async {
      await pump(tester, 'note_locked', dark: dark, comment: true);
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/sync_rejected_locked_${dark ? 'dark' : 'light'}.png'));
    });
  }
}
