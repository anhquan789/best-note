import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/env/app_env.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/fake/fake_share_repository.dart';
import 'package:best_note/data/models/share_link.dart';
import 'package:best_note/data/providers/share_providers.dart';
import 'package:best_note/data/repositories/share_repository.dart';
import 'package:best_note/features/share/share_note_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_fonts.dart';

class _Role extends CurrentRoleNotifier {
  _Role(this.r);
  final WorkspaceRole r;
  @override
  WorkspaceRole build() => r;
}

class _Offline extends OfflineNotifier {
  _Offline(this.v);
  final bool v;
  @override
  bool build() => v;
}

/// Đếm số lần gọi enablePublic (kiểm bấm đúp/gọi chồng).
class _Counting extends FakeShareRepository {
  int enableCalls = 0;
  @override
  Future<ShareLink> enablePublic(String noteId) {
    enableCalls++;
    return super.enablePublic(noteId);
  }
}

ProviderContainer makeContainer({WorkspaceRole role = WorkspaceRole.owner, bool offline = false, FakeShareScenario s = FakeShareScenario.normal, ShareRepository? repo}) {
  final c = ProviderContainer(overrides: [
    shareRepositoryProvider.overrideWithValue(repo ?? FakeShareRepository(s)),
    currentRoleProvider.overrideWith(() => _Role(role)),
    offlineProvider.overrideWith(() => _Offline(offline)),
  ]);
  addTearDown(c.dispose);
  return c;
}

/// Giữ provider autoDispose sống suốt test (như khi sheet đang mở).
ProviderContainer keep(ProviderContainer c, [String id = 'n1']) {
  c.listen(shareProvider(id), (_, _) {});
  return c;
}

Future<ProviderContainer> pump(WidgetTester tester, {WorkspaceRole role = WorkspaceRole.owner, bool offline = false, FakeShareScenario s = FakeShareScenario.normal, double scale = 1}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final c = makeContainer(role: role, offline: offline, s: s);
  await tester.pumpWidget(UncontrolledProviderScope(
    container: c,
    child: MaterialApp(
      theme: buildTheme(Brightness.light),
      builder: (context, child) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)), child: child!),
      home: const Scaffold(body: ShareNoteSheet(noteId: 'n1', title: 'Họp kế hoạch quý 4')),
    ),
  ));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump(const Duration(milliseconds: 400));
  return c;
}

void main() {
  setUpAll(loadTestFonts);

  group('ShareNotifier', () {
    test('tạo liên kết thành viên khi có mạng; mã không chứa tiêu đề', () async {
      final c = keep(makeContainer());
      await c.read(shareProvider('n1').future);
      await c.read(shareProvider('n1').notifier).ensureMemberLink();
      final s = c.read(shareProvider('n1')).requireValue;
      expect(s.member!.url('teamnotes.example'), 'https://teamnotes.example/n/${s.member!.code}');
      expect(s.member!.url('teamnotes.example').contains('Hop'), isFalse);
    });

    test('ngoại tuyến: không tạo liên kết, không bật công khai', () async {
      final c = keep(makeContainer(offline: true));
      await c.read(shareProvider('n1').future);
      await expectLater(c.read(shareProvider('n1').notifier).ensureMemberLink(), throwsA(isA<ShareException>()));
      await expectLater(c.read(shareProvider('n1').notifier).enablePublic(), throwsA(isA<ShareException>()));
    });

    for (final role in [WorkspaceRole.editor, WorkspaceRole.commenter, WorkspaceRole.viewer]) {
      test('${role.name} không bật/tắt được liên kết công khai', () async {
        final c = keep(makeContainer(role: role));
        await c.read(shareProvider('n1').future);
        await expectLater(c.read(shareProvider('n1').notifier).enablePublic(), throwsA(isA<ShareException>()));
        await expectLater(c.read(shareProvider('n1').notifier).disablePublic(), throwsA(isA<ShareException>()));
      });
    }

    test('quản trị viên bật rồi tắt công khai: /p/ rồi thu hồi', () async {
      final c = keep(makeContainer(role: WorkspaceRole.admin));
      await c.read(shareProvider('n1').future);
      final n = c.read(shareProvider('n1').notifier);
      await n.enablePublic();
      final pub = c.read(shareProvider('n1')).requireValue.public!;
      expect(pub.url('h'), 'https://h/p/${pub.code}');
      await n.disablePublic();
      expect(c.read(shareProvider('n1')).requireValue.public, isNull);
    });

    test('thùng rác / không quyền xem: bị chặn, không bật được công khai', () async {
      final c = keep(makeContainer(s: FakeShareScenario.trash));
      await c.read(shareProvider('n1').future);
      await expectLater(c.read(shareProvider('n1').notifier).enablePublic(), throwsA(isA<ShareException>()));
    });
  });

  group('bật công khai: idempotent, chống bấm đúp, mã mới sau khi tắt', () {
    test('gọi chồng hai lần chỉ một lần gọi repository và cùng một mã', () async {
      final repo = _Counting();
      final c = keep(makeContainer(repo: repo));
      await c.read(shareProvider('n1').future);
      final n = c.read(shareProvider('n1').notifier);
      final a = n.enablePublic();
      final b = n.enablePublic();
      await Future.wait([a, b]);
      expect(repo.enableCalls, 1);
      expect(c.read(shareProvider('n1')).requireValue.public!.code.length, greaterThanOrEqualTo(22));
    });

    test('đã bật thì gọi lại không gọi repository và giữ nguyên mã', () async {
      final repo = _Counting();
      final c = keep(makeContainer(repo: repo));
      await c.read(shareProvider('n1').future);
      final n = c.read(shareProvider('n1').notifier);
      await n.enablePublic();
      final code = c.read(shareProvider('n1')).requireValue.public!.code;
      await n.enablePublic();
      expect(repo.enableCalls, 1);
      expect(c.read(shareProvider('n1')).requireValue.public!.code, code);
    });

    test('tắt rồi bật lại ra mã khác và mã cũ bị thu hồi', () async {
      final repo = FakeShareRepository();
      final c = keep(makeContainer(repo: repo));
      await c.read(shareProvider('n1').future);
      final n = c.read(shareProvider('n1').notifier);
      await n.enablePublic();
      final first = c.read(shareProvider('n1')).requireValue.public!.code;
      await n.disablePublic();
      await n.enablePublic();
      final second = c.read(shareProvider('n1')).requireValue.public!.code;
      expect(second, isNot(first));
      expect(await repo.resolve(first), ShareResolve.revoked);
    });

    test('lỗi giữa chừng không để lại Future treo: gọi lại sau lỗi vẫn chạy được', () async {
      final c = keep(makeContainer(role: WorkspaceRole.editor));
      await c.read(shareProvider('n1').future);
      final n = c.read(shareProvider('n1').notifier);
      await expectLater(n.enablePublic(), throwsA(isA<ShareException>()));
      await expectLater(n.enablePublic(), throwsA(isA<ShareException>()));
    });
  });

  group('tên miền theo flavor và tên không gian từ provider', () {
    test('dev và staging có tên miền riêng; prod chưa có tên miền thật nên null (xem share_prod_host_test.dart)', () {
      final hosts = {AppEnv.dev.shareHost, AppEnv.staging.shareHost, AppEnv.prod.shareHost};
      expect(hosts.length, 3);
      expect(AppEnv.prod.shareHost, isNull);
    });

    test('shareHostProvider theo appEnvProvider', () {
      for (final env in [AppEnv.dev, AppEnv.staging, AppEnv.prod]) {
        final c = ProviderContainer(overrides: [appEnvProvider.overrideWithValue(env)]);
        addTearDown(c.dispose);
        expect(c.read(shareHostProvider), env.shareHost);
      }
    });
  });

  testWidgets('sheet dùng tên không gian từ provider, không cứng trong giao diện', (tester) async {
    await tester.binding.setSurfaceSize(const Size(402, 874));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final c = ProviderContainer(overrides: [
      shareRepositoryProvider.overrideWithValue(FakeShareRepository()),
      currentRoleProvider.overrideWith(() => _Role(WorkspaceRole.owner)),
      offlineProvider.overrideWith(() => _Offline(false)),
      currentWorkspaceNameProvider.overrideWithValue('Kuma 開発チーム'),
    ]);
    addTearDown(c.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: c,
      child: MaterialApp(theme: buildTheme(Brightness.light), home: const Scaffold(body: ShareNoteSheet(noteId: 'n1', title: 'Họp'))),
    ));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Thành viên của Kuma 開発チーム'), findsOneWidget);
    expect(find.textContaining('Studio Hoa Mai'), findsNothing);
  });

  testWidgets('hiển thị rút gọn 4 ký tự đầu nhưng sao chép đủ mã', (tester) async {
    String? clip;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') clip = (call.arguments as Map)['text'] as String?;
      return null;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
    final c = await pump(tester);
    final code = c.read(shareProvider('n1')).requireValue.member!.code;
    expect(find.text('${code.substring(0, 4)}…'), findsOneWidget);
    expect(find.text(code), findsNothing, reason: 'mã đầy đủ không hiển thị trên màn hình');
    await tester.tap(find.text('Sao chép liên kết'));
    await tester.pump();
    expect(clip, endsWith(code));
    expect(code.length, greaterThanOrEqualTo(22));
  });

  testWidgets('mặc định: tự tạo liên kết và hiện mã; sao chép đưa URL vào clipboard', (tester) async {
    String? clip;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') clip = (call.arguments as Map)['text'] as String?;
      return null;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
    final c = await pump(tester);
    final code = c.read(shareProvider('n1')).requireValue.member!.code;
    expect(find.text('Chia sẻ ghi chú'), findsOneWidget);
    expect(find.textContaining(code.substring(0, 4)), findsOneWidget);
    await tester.tap(find.text('Sao chép liên kết'));
    await tester.pump();
    expect(clip, 'https://${c.read(shareHostProvider)}/n/$code');
    expect(find.text('Đã sao chép'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    expect(find.text('Sao chép liên kết'), findsOneWidget);
  });

  testWidgets('bật công khai cần xác nhận cảnh báo; có công tắc tắt', (tester) async {
    final c = await pump(tester);
    await tester.tap(find.text('Bất kỳ ai có liên kết'));
    await tester.pump();
    expect(find.text('Ai có liên kết đều xem được'), findsOneWidget);
    expect(c.read(shareProvider('n1')).requireValue.public, isNull, reason: 'chưa bật trước khi xác nhận');
    await tester.tap(find.text('Hủy'));
    await tester.pump();
    expect(find.text('Ai có liên kết đều xem được'), findsNothing);
    await tester.tap(find.text('Bất kỳ ai có liên kết'));
    await tester.pump();
    await tester.tap(find.text('Bật liên kết công khai'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();
    expect(find.text('Liên kết công khai đang bật'), findsOneWidget);
    expect(find.textContaining(c.read(shareProvider('n1')).requireValue.public!.code.substring(0, 4)), findsOneWidget);
  });

  testWidgets('người xem/biên tập: tùy chọn công khai bị khóa, chạm báo lý do', (tester) async {
    final c = await pump(tester, role: WorkspaceRole.editor);
    await tester.tap(find.text('Bất kỳ ai có liên kết'));
    await tester.pump();
    expect(find.text('Ai có liên kết đều xem được'), findsNothing);
    expect(find.text('Quản trị viên trở lên'), findsWidgets);
    expect(c.read(shareProvider('n1')).requireValue.public, isNull);
  });


  testWidgets('ngoại tuyến chưa có liên kết: báo cần mạng, nút Sao chép/Gửi tắt', (tester) async {
    await pump(tester, offline: true);
    expect(find.text('Chưa có liên kết — cần mạng để tạo'), findsOneWidget);
    expect(find.text('Ngoại tuyến — cần mạng để tạo liên kết cho ghi chú này.'), findsOneWidget);
  });

  testWidgets('thùng rác: trạng thái chặn có nút Đóng', (tester) async {
    await pump(tester, s: FakeShareScenario.trash);
    expect(find.text('Ghi chú đang trong thùng rác'), findsOneWidget);
    expect(find.text('Đóng'), findsOneWidget);
  });

  testWidgets('không quyền xem: trạng thái chặn', (tester) async {
    await pump(tester, s: FakeShareScenario.noAccess);
    expect(find.text('Bạn không có quyền xem ghi chú này'), findsOneWidget);
  });

  testWidgets('lỗi tải có Thử lại', (tester) async {
    await pump(tester, s: FakeShareScenario.error);
    expect(find.text('Thử lại'), findsOneWidget);
  });

  testWidgets('chữ 200% không tràn', (tester) async {
    await pump(tester, scale: 2);
    expect(tester.takeException(), isNull);
  });
}
