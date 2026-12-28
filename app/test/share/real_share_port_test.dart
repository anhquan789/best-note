import 'dart:async';

import 'package:best_note/core/env/app_env.dart';
import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/widgets/share_event_sheet.dart';
import 'package:best_note/core/widgets/share_note_sheet.dart';
import 'package:best_note/data/export/share_plus_port.dart';
import 'package:best_note/data/fake/fake_share_link_gateway.dart';
import 'package:best_note/data/providers/reminder_providers.dart' show releaseModeProvider;
import 'package:best_note/data/providers/share_link_providers.dart';
import 'package:best_note/data/providers/share_providers.dart' show currentWorkspaceNameProvider;
import 'package:best_note/features/members/invite_link_page.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_fonts.dart';

/// Q261: bản phát hành có cổng chia sẻ thật; nút truyền vị trí của mình; lỗi thì vẫn sao chép được.
class _Role extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

class _BrokenPort extends FakeSharePort {
  @override
  Future<bool> shareText(String text, {Rect? origin}) async => throw PlatformException(code: 'share');
}

/// Bảng chia sẻ mở lâu (người dùng chưa chọn xong).
class _HeldPort extends FakeSharePort {
  final gate = Completer<void>();
  @override
  Future<bool> shareText(String text, {Rect? origin}) async {
    final r = await super.shareText(text, origin: origin);
    await gate.future;
    return r;
  }
}

final _vi = lookupAppLocalizations(const Locale('vi'));

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 500));
  }
}

Future<void> _pump(WidgetTester tester, Widget home, FakeSharePort port) async {
  await tester.binding.setSurfaceSize(const Size(402, 1600));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(ProviderScope(
    key: UniqueKey(),
    overrides: [
      currentRoleProvider.overrideWith(_Role.new),
      appEnvProvider.overrideWithValue(AppEnv.dev),
      currentWorkspaceNameProvider.overrideWithValue('Studio Hoa Mai'),
      sharePortProvider.overrideWithValue(port),
    ],
    child: MaterialApp(theme: buildTheme(Brightness.light), home: Scaffold(body: home)),
  ));
  await _settle(tester);
}

Widget _opener(Future<void> Function(BuildContext) open) => Builder(builder: (c) => TextButton(onPressed: () => open(c), child: const Text('mở')));

/// Ba nơi gửi; mỗi nơi trả nút "Gửi" đã hiện.
final _screens = <String, Future<Finder> Function(WidgetTester, FakeSharePort)>{
  'liên kết mời': (tester, port) async {
    await _pump(tester, const InviteLinkPage(), port);
    await tester.ensureVisible(find.byKey(const Key('invite-create')));
    await tester.tap(find.byKey(const Key('invite-create')));
    await _settle(tester);
    return find.byKey(const Key('invite-send'));
  },
  'liên kết sự kiện': (tester, port) async {
    await _pump(tester, _opener((c) => showShareEventSheet(c, eventId: 'e1', eventTitle: 'Họp')), port);
    await tester.tap(find.text('mở'));
    await _settle(tester);
    return find.byKey(const Key('share-send'));
  },
  'liên kết ghi chú': (tester, port) async {
    await _pump(tester, _opener((c) => showShareNoteSheet(c, noteId: 'n1', title: 'Ghi chú')), port);
    await tester.tap(find.text('mở'));
    await _settle(tester);
    return find.widgetWithText(GestureDetector, _vi.shareSend);
  },
};

void main() {
  setUpAll(loadTestFonts);

  test('bản phát hành dùng cổng thật, còn lại dùng cổng giả', () {
    for (final release in [true, false]) {
      final c = ProviderContainer(overrides: [releaseModeProvider.overrideWithValue(release)]);
      addTearDown(c.dispose);
      expect(c.read(sharePortProvider), release ? isA<SharePlusPort>() : isA<FakeSharePort>());
    }
  });

  for (final MapEntry(key: name, value: open) in _screens.entries) {
    testWidgets('$name: Gửi truyền vị trí nút; đóng bảng chia sẻ thì không báo gì', (tester) async {
      final port = FakeSharePort();
      final send = await open(tester, port);
      await tester.ensureVisible(send.first);
      await tester.pump();
      final rect = tester.getRect(send.first);
      await tester.tap(send.first);
      await _settle(tester);
      expect(port.sent, hasLength(1));
      expect(port.origins.single, rect);
      expect(find.byType(SnackBar), findsNothing);
      expect(find.byKey(const Key('send-error')), findsNothing);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('$name: bấm Gửi hai lần khi bảng chia sẻ đang mở chỉ mở một bảng; đóng rồi thì gửi lại được (Q392)', (tester) async {
      final port = _HeldPort();
      final send = await open(tester, port);
      await tester.ensureVisible(send.first);
      await tester.pump();
      await tester.tap(send.first);
      await tester.pump(const Duration(milliseconds: 16));
      await tester.tap(send.first);
      await _settle(tester);
      expect(port.sent, hasLength(1));
      port.gate.complete();
      await _settle(tester);
      await tester.tap(send.first);
      await _settle(tester);
      expect(port.sent, hasLength(2));
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('$name: nền tảng lỗi thì hiện lỗi, nút Sao chép vẫn còn', (tester) async {
      final send = await open(tester, _BrokenPort());
      await tester.ensureVisible(send.first);
      await tester.pump();
      await tester.tap(send.first);
      await _settle(tester);
      expect(find.text(_vi.shareSendFailed), findsOneWidget);
      expect(find.ancestor(of: find.byKey(const Key('send-error')), matching: find.byWidgetPredicate((w) => w is Semantics && w.properties.liveRegion == true)), findsOneWidget, reason: 'trình đọc màn hình phải đọc lỗi');
      expect(find.textContaining('Sao chép'), findsWidgets);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 5));
    });
  }
}
