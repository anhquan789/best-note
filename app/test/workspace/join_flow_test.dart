import 'dart:async';

import 'package:best_note/core/router/app_router.dart';
import 'package:best_note/core/router/guards.dart';
import 'package:best_note/data/fake/fake_workspace_repository.dart';
import 'package:best_note/features/workspace/providers.dart';
import 'package:best_note/bootstrap.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_fonts.dart';

class StubRepo extends FakeWorkspaceRepository {
  StubRepo({this.gate});
  final Completer<void>? gate;
  int loads = 0;
  @override
  Future<Invite> loadInvite(String token, {required bool signedIn}) async {
    loads++;
    if (gate != null) await gate!.future;
    return super.loadInvite(token, signedIn: signedIn);
  }
}

Future<ProviderContainer> pumpApp(WidgetTester tester, StubRepo repo) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final c = ProviderContainer(overrides: [workspaceRepositoryProvider.overrideWithValue(repo)]);
  addTearDown(c.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(container: c, child: const BestNoteApp()));
  await tester.pumpAndSettle();
  return c;
}

void main() {
  setUpAll(loadTestFonts);

  testWidgets('đang tải: hiện khung xương, tải xong hiện lời mời', (tester) async {
    final gate = Completer<void>();
    final c = await pumpApp(tester, StubRepo(gate: gate));
    c.read(routerProvider).go('/join/abc');
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.bySemanticsLabel('Đang tải lời mời'), findsOneWidget);
    gate.complete();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(find.text('Studio Hoa Mai'), findsOneWidget);
  });

  testWidgets('lỗi mạng: hiện thông báo, thử lại gọi tải lần nữa', (tester) async {
    final repo = StubRepo();
    final c = await pumpApp(tester, repo);
    c.read(routerProvider).go('/join/error');
    await tester.pump(); // dựng trang trước để timer tải bắt đầu
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(find.text('Không tải được lời mời'), findsOneWidget);
    final before = repo.loads;
    await tester.tap(find.text('Thử lại'));
    await tester.pump(const Duration(seconds: 1));
    expect(repo.loads, greaterThan(before));
  });

  testWidgets('mã không tồn tại: hiện trạng thái không tìm thấy', (tester) async {
    final c = await pumpApp(tester, StubRepo());
    c.read(routerProvider).go('/join/invalid');
    await tester.pump(); // dựng trang trước để timer tải bắt đầu
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(find.text('Không tìm thấy lời mời'), findsOneWidget);
  });

  testWidgets('deep link lúc chưa đăng nhập: đăng nhập, đồng ý rồi quay lại đúng lời mời', (tester) async {
    final c = await pumpApp(tester, StubRepo());
    c.read(routerProvider).go('/join/abc');
    await tester.pump(); // dựng trang trước để timer tải bắt đầu
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(find.text('Tiếp tục với Google'), findsOneWidget, reason: 'cần đăng nhập');

    await tester.tap(find.text('Tiếp tục với Google'));
    await tester.pumpAndSettle();
    expect(find.text('Đăng nhập bằng Google'), findsOneWidget);

    await tester.tap(find.text('Đăng nhập bằng Google'));
    await tester.pumpAndSettle();
    expect(find.text('Bạn có muốn giúp cải thiện Best Note Dev?'), findsOneWidget);

    await tester.tap(find.text('Đồng ý'));
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Trượt để tham gia Studio Hoa Mai'), findsOneWidget, reason: 'đã quay lại lời mời');
  });

  createFlowTests();

  testWidgets('chưa đồng ý thì không vào được /notes dù đã đăng nhập', (tester) async {
    final c = await pumpApp(tester, StubRepo());
    c.read(sessionProvider.notifier).signIn();
    c.read(routerProvider).go('/notes');
    await tester.pumpAndSettle();
    expect(find.text('Bạn có muốn giúp cải thiện Best Note Dev?'), findsOneWidget);
  });
}

void createFlowTests() {
  testWidgets('tạo không gian từ màn Chọn: hiện màn hoàn tất, không bị đẩy sang /notes', (tester) async {
    final c = await pumpApp(tester, StubRepo());
    c.read(sessionProvider.notifier)
      ..signIn()
      ..consent();
    final router = c.read(routerProvider)..go('/choose');
    await tester.pumpAndSettle();
    router.push('/workspace/create');
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Studio Hoa Mai');
    await tester.tap(find.text('Tạo không gian làm việc').last);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(find.text('Không gian trống và sẵn sàng. Bạn là Chủ sở hữu.'), findsOneWidget);
    await tester.tap(find.text('Để sau, vào ghi chú'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Ghi chú'), findsWidgets);
    expect(c.read(sessionProvider).workspaceChosen, isTrue);
  });

  testWidgets('tham gia xong hiện màn chào mừng rồi mới vào ghi chú', (tester) async {
    final c = await pumpApp(tester, StubRepo());
    c.read(sessionProvider.notifier)
      ..signIn()
      ..consent();
    final router = c.read(routerProvider)..go('/join/abc');
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('Trượt hoặc chạm để tham gia'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
    expect(find.text('Chào mừng đến Studio Hoa Mai!'), findsOneWidget);
    expect(router.state.uri.path, '/join/abc');
    await tester.tap(find.text('Mở ghi chú'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 1));
    expect(router.state.uri.path, '/notes');
    expect(c.read(sessionProvider).workspaceChosen, isTrue);
  });
}
