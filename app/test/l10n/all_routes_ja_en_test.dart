import 'dart:convert';
import 'dart:io';

import 'package:best_note/bootstrap.dart';
import 'package:best_note/core/router/app_router.dart';
import 'package:best_note/core/router/guards.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/test_fonts.dart';

/// Q57 (+Q63: thêm vi, chỉ kiểm tràn): duyệt MỌI route của `router` ở ja, en và vi, chữ 200%, sáng/tối: không tràn, không còn chữ tiếng Việt của ARB `vi` lọt vào cây widget.
class _S extends SessionNotifier {
  _S(this.s);
  final SessionState s;
  @override
  SessionState build() => s;
}

const _sessions = [
  SessionState(signedIn: true, consented: true, workspaceChosen: true),
  SessionState(signedIn: true, consented: true),
  SessionState(signedIn: true),
  SessionState(),
];

/// Giá trị mẫu cho tham số đường dẫn (id có trong dữ liệu giả; id không có vẫn cho ra trạng thái "không tìm thấy" cần được dịch).
const _sample = {
  'id': 'n2',
  'token': 'valid',
  'opId': 'op1',
  'vid': 'n2-v2',
  'eventId': 'budget',
  'd': '20261207',
};

/// Liệt kê đường dẫn đầy đủ của mọi GoRoute trong cây route.
List<String> _paths(List<RouteBase> routes, [String base = '']) {
  final out = <String>[];
  for (final r in routes) {
    if (r is GoRoute) {
      final full = r.path.startsWith('/')
          ? r.path
          : '${base == '/' ? '' : base}/${r.path}';
      out.add(full);
      out.addAll(_paths(r.routes, full));
    } else if (r is StatefulShellRoute) {
      for (final b in r.branches) {
        out.addAll(_paths(b.routes, base));
      }
    } else {
      out.addAll(_paths(r.routes, base));
    }
  }
  return out;
}

String _fill(String path) =>
    path.replaceAllMapped(RegExp(r':(\w+)'), (m) => _sample[m.group(1)] ?? 'x');

/// Chữ KHÔNG phải chữ giao diện nên được phép còn tiếng Việt: dữ liệu mẫu của app giả (ghi chú, sự kiện, việc, thông báo, không gian),
/// tên ngôn ngữ viết bằng chính ngôn ngữ đó, nội dung ghi chú mẫu của màn thử gộp. Khung mẫu ghi chú có sẵn không còn ở đây: đã theo ngôn ngữ (Q61).
const _data = {
  'Họp kế hoạch quý 4',
  'Gửi báo giá cho Kuma',
  'Danh sách việc tuần này',
  'Gia đình',
  'Từ 15:00 sang 16:00 hôm nay',
  'Mục tiêu: ra bản beta trước 15/12.',
  'Tiếng Việt',
  'Cần cải thiện', // tiêu đề khối trong ghi chú mẫu n2 của app giả (dữ liệu), trùng chữ với mẫu Retro
};

final _viet = RegExp(r'[À-ỹ]');

/// Mẫu regex từ khóa ARB `vi` (bỏ khóa có số nhiều ICU và khóa quá ngắn) để nhận ra câu tiếng Việt của giao diện kể cả khi có tham số.
List<RegExp> _leakPatterns() {
  final vi = jsonDecode(
    File('lib/l10n/app_vi.arb').readAsStringSync(),
  ) as Map<String, dynamic>;
  final en = jsonDecode(
    File('lib/l10n/app_en.arb').readAsStringSync(),
  ) as Map<String, dynamic>;
  final ja = jsonDecode(
    File('lib/l10n/app_ja.arb').readAsStringSync(),
  ) as Map<String, dynamic>;
  final out = <RegExp>[];
  for (final e in vi.entries) {
    final v = e.value;
    if (e.key.startsWith('@') ||
        v is! String ||
        v.contains(', plural,') ||
        v.contains(', select,')) {
      continue;
    }
    if (!_viet.hasMatch(v) || v.trim().length < 6) continue;
    if (en[e.key] == v || ja[e.key] == v) {
      continue; // cùng chữ ở ngôn ngữ khác (tên riêng, mã): không tính là rò
    }
    final lit = v.replaceAll(RegExp(r'\{\w+\}'), '');
    if (lit.trim().length < 6) continue;
    final pattern =
        '^${v.split(RegExp(r'\{\w+\}')).map(RegExp.escape).join('.*')}\$';
    out.add(RegExp(pattern, dotAll: true));
  }
  return out;
}

Future<(String?, List<String>)> _visit(
  WidgetTester tester,
  String path,
  SessionState session,
  String lang, {
  required bool dark,
}) async {
  tester.view.physicalSize = const Size(402, 874);
  tester.view.devicePixelRatio = 1;
  final captured = <FlutterErrorDetails>[];
  final prevHandler = FlutterError.onError;
  FlutterError.onError = captured.add;
  addTearDown(() => FlutterError.onError = prevHandler);
  SharedPreferences.setMockInitialValues({
    'pref.language': lang,
    if (dark) 'pref.themeMode': 'dark',
    'pref.textScale': 200,
  });
  final sp = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(sp),
        sessionProvider.overrideWith(() => _S(session)),
      ],
      child: const BestNoteApp(),
    ),
  );
  await tester.pump(const Duration(milliseconds: 500));
  final router = ProviderScope.containerOf(
    tester.element(find.byType(BestNoteApp)),
  ).read(routerProvider);
  router.go(path);
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 300));
  }
  final landed = router.routerDelegate.currentConfiguration.uri.path;
  final want = Uri.parse(path).path;
  tester.takeException();
  FlutterError.onError = prevHandler;
  final texts = [
    for (final t in tester.widgetList<Text>(find.byType(Text)))
      (t.data ?? t.textSpan?.toPlainText() ?? '').trim(),
  ];
  await tester.pumpWidget(const SizedBox());
  await tester.pump(
    const Duration(seconds: 3),
  ); // để hẹn giờ của màn cũ chạy xong, không lẫn sang lần duyệt sau
  tester.takeException();
  if (landed != want) return ('REDIRECT:$landed', texts);
  if (captured.isNotEmpty) {
    final all = captured
        .map((d) => d.toDiagnosticsNode().toStringDeep())
        .join('\n');
    final frames = RegExp(r'best-note/app/(lib/[\w/]+\.dart:\d+)')
        .allMatches(all)
        .map((m) => m.group(1))
        .toSet()
        .take(5)
        .join(' ← ');
    return (
      'LỖI/TRÀN (${captured.length}) ${captured.first.exceptionAsString().split('\n').first} [$frames]',
      texts,
    );
  }
  return (null, texts);
}

void main() {
  setUpAll(loadTestFonts);

  final leaks = _leakPatterns();

  test(
    'có đủ mẫu để dò chữ Việt lọt vào giao diện',
    () => expect(leaks.length, greaterThan(500)),
  );

  for (final lang in ['ja', 'en', 'vi']) {
    testWidgets(
      'mọi route ở $lang: chữ 200%, sáng/tối, không tràn${lang == 'vi' ? '' : ', không còn chữ Việt của giao diện'}',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        final sp = await SharedPreferences.getInstance();
        final probe = ProviderContainer(
          overrides: [sharedPreferencesProvider.overrideWithValue(sp)],
        );
        addTearDown(probe.dispose);
        final paths = {
          for (final p in _paths(
            probe.read(routerProvider).configuration.routes,
          ))
            _fill(p),
        }.toList()..sort();
        expect(
          paths.length,
          greaterThan(100),
          reason: 'danh sách route lấy từ router',
        );

        final failures = <String>[];
        final skipped = <String>[];
        var visited = 0;
        for (final path in paths) {
          final s = _sessions.firstWhere(
            (s) => guardRedirect(s, Uri.parse(path)) == null,
            orElse: () => _sessions.first,
          );
          for (final dark in [false, true]) {
            final (r, texts) = await _visit(tester, path, s, lang, dark: dark);
            if (r == null) {
              visited++;
              for (final t in texts.toSet()) {
                if (lang != 'vi' && // ở vi chữ Việt là đúng; chỉ kiểm tràn
                    t.isNotEmpty &&
                    !_data.contains(t) &&
                    leaks.any((p) => p.hasMatch(t))) {
                  failures.add(
                    '[$lang ${dark ? 'tối' : 'sáng'}] $path: CHỮ VIỆT "$t"',
                  );
                }
              }
            } else if (r.startsWith('REDIRECT')) {
              skipped.add('$path → ${r.substring(9)}');
              break;
            } else {
              failures.add('[$lang ${dark ? 'tối' : 'sáng'}] $path: $r');
            }
          }
        }
        // ignore: avoid_print
        print(
          'Q57 $lang: ${paths.length} route, ${visited ~/ 2} duyệt xong ở cả sáng/tối, ${skipped.length} bị chuyển hướng: ${skipped.join('; ')}',
        );
        expect(failures, isEmpty, reason: failures.join('\n'));
      },
      timeout: const Timeout(Duration(minutes: 20)),
    );
  }
}
