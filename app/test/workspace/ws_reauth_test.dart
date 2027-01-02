import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/fake/fake_members_repository.dart';
import 'package:best_note/data/fake/fake_workspace_admin_repository.dart';
import 'package:best_note/data/providers/account_deletion_providers.dart' show accountAuthProvider;
import 'package:best_note/data/providers/members_providers.dart';
import 'package:best_note/data/providers/reminder_providers.dart' show releaseModeProvider;
import 'package:best_note/data/providers/workspace_admin_providers.dart';
import 'package:best_note/data/repositories/auth_repository.dart';
import 'package:best_note/data/repositories/workspace_admin_repository.dart';
import 'package:best_note/data/workspace/danger_policy.dart' show DeletionPlan;
import 'package:best_note/features/workspace_admin/ws_delete_page.dart';
import 'package:best_note/features/workspace_admin/ws_transfer_confirm_page.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/test_fonts.dart';

class _Role extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

/// Máy chủ đòi đăng nhập gần đây trong [stale] lần gọi đầu.
class _Repo extends FakeWorkspaceAdminRepository {
  _Repo(this.stale) : super(now: () => _now);
  int stale;
  int transfers = 0, deletes = 0;

  void _check() {
    if (stale > 0) {
      stale--;
      throw const WorkspaceAdminException(WorkspaceAdminError.recentLoginRequired);
    }
  }

  @override
  Future<void> transferOwnership(String id, String toMemberId) async {
    transfers++;
    _check();
    return super.transferOwnership(id, toMemberId);
  }

  @override
  Future<DeletionPlan> scheduleDelete(String id, {required String typedName}) async {
    deletes++;
    _check();
    return super.scheduleDelete(id, typedName: typedName);
  }
}

class _Auth implements AccountAuth {
  _Auth(this.methods);
  final List<AuthProviderKind> methods;
  final passwords = <String>[];
  final providersUsed = <AuthProviderKind>[];
  AuthErrorCode? providerError;

  @override
  List<AuthProviderKind> get reauthMethods => methods;
  @override
  bool get appleAccessRemovedByHand => false;

  @override
  Future<void> reauthenticateWithPassword(String password) async {
    passwords.add(password);
    if (password != 'dung') throw const AuthException(AuthErrorCode.wrongCredentials);
  }

  @override
  Future<void> reauthenticateWithProvider(AuthProviderKind kind) async {
    providersUsed.add(kind);
    if (providerError != null) throw AuthException(providerError!);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final _now = DateTime.utc(2026, 12, 5, 9);
late GoRouter _router;
String get _location => _router.routerDelegate.currentConfiguration.last.matchedLocation;

Future<ProviderContainer> _pump(WidgetTester tester, {required String start, required _Repo repo, _Auth? auth, Locale locale = const Locale('vi'), double scale = 1, bool dark = false}) async {
  await tester.binding.setSurfaceSize(const Size(402, 1600));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final c = ProviderContainer(overrides: [
    currentRoleProvider.overrideWith(_Role.new),
    releaseModeProvider.overrideWithValue(false),
    clockProvider.overrideWithValue(() => _now),
    meIdProvider.overrideWithValue(FakeMembersRepository.meId),
    membersRepositoryProvider.overrideWithValue(FakeMembersRepository(FakeMembersScenario.normal)),
    workspaceAdminRepositoryProvider.overrideWithValue(repo),
    accountAuthProvider.overrideWithValue(auth),
  ]);
  addTearDown(c.dispose);
  c.listen(workspacesProvider, (_, _) {});
  c.listen(membersProvider, (_, _) {});
  _router = GoRouter(initialLocation: start, routes: [
    GoRoute(path: '/notes', builder: (_, _) => const Scaffold()),
    GoRoute(path: '/settings/workspace', builder: (_, _) => const Scaffold()),
    GoRoute(path: '/settings/workspace/transfer/confirm', builder: (_, st) => WsTransferConfirmPage(toId: st.uri.queryParameters['to'] ?? '')),
    GoRoute(path: '/settings/workspace/delete', builder: (_, _) => const WsDeletePage()),
  ]);
  addTearDown(_router.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(
    container: c,
    child: MaterialApp.router(
      routerConfig: _router,
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: buildTheme(dark ? Brightness.dark : Brightness.light),
      builder: (context, child) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)), child: child!),
    ),
  ));
  await _settle(tester);
  await _settle(tester);
  return c;
}

Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 600));
  await tester.pump(const Duration(milliseconds: 600));
}

Future<void> _hold(WidgetTester tester, String key) async {
  final f = find.byKey(Key(key));
  await tester.ensureVisible(f);
  await tester.pump();
  final g = await tester.startGesture(tester.getCenter(f));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 2100));
  await g.up();
  await _settle(tester);
}

Future<void> _tap(WidgetTester tester, String key) async {
  await tester.ensureVisible(find.byKey(Key(key)));
  await tester.pump();
  await tester.tap(find.byKey(Key(key)));
  await _settle(tester);
}

const _confirm = '/settings/workspace/transfer/confirm?to=u3';
const _sheet = Key('reauth-sheet');

void main() {
  setUpAll(loadTestFonts);

  group('chuyển quyền chủ', () {
    testWidgets('mật khẩu đúng: chạy lại đúng một lần và chuyển xong, không đăng xuất', (tester) async {
      final repo = _Repo(1), auth = _Auth([AuthProviderKind.password]);
      final c = await _pump(tester, start: _confirm, repo: repo, auth: auth);
      await _hold(tester, 'transfer-hold');
      expect(find.byKey(_sheet), findsOneWidget);
      expect(repo.transfers, 1);
      await tester.enterText(find.byKey(const Key('reauth-password')), 'dung');
      await _tap(tester, 'reauth-verify');
      expect(find.byKey(_sheet), findsNothing);
      expect(repo.transfers, 2);
      expect(c.read(currentRoleProvider), WorkspaceRole.admin);
      expect(_location, '/settings/workspace');
    });

    testWidgets('sai mật khẩu: ở lại bảng xác minh, chưa chạy lại; hủy thì giữ nguyên màn', (tester) async {
      final repo = _Repo(1), auth = _Auth([AuthProviderKind.password]);
      final c = await _pump(tester, start: _confirm, repo: repo, auth: auth);
      await _hold(tester, 'transfer-hold');
      await tester.enterText(find.byKey(const Key('reauth-password')), 'sai');
      await _tap(tester, 'reauth-verify');
      expect(find.byKey(const Key('reauth-error')), findsOneWidget);
      expect(find.byKey(_sheet), findsOneWidget);
      expect(repo.transfers, 1);
      await _tap(tester, 'reauth-cancel');
      expect(find.byKey(_sheet), findsNothing);
      expect(repo.transfers, 1);
      expect(c.read(currentRoleProvider), WorkspaceRole.owner);
      expect(_location, startsWith('/settings/workspace/transfer/confirm'));
      expect(find.byKey(const Key('danger-error')), findsOneWidget);
    });

    testWidgets('vẫn bị đòi đăng nhập sau khi xác minh: chỉ thử lại một lần rồi báo lỗi', (tester) async {
      final repo = _Repo(5), auth = _Auth([AuthProviderKind.password]);
      await _pump(tester, start: _confirm, repo: repo, auth: auth);
      await _hold(tester, 'transfer-hold');
      await tester.enterText(find.byKey(const Key('reauth-password')), 'dung');
      await _tap(tester, 'reauth-verify');
      expect(repo.transfers, 2);
      expect(find.byKey(_sheet), findsNothing);
      expect(find.byKey(const Key('danger-error')), findsOneWidget);
    });

    testWidgets('tài khoản Google: nút Google, không có ô mật khẩu; tự hủy thì im lặng', (tester) async {
      final repo = _Repo(1), auth = _Auth([AuthProviderKind.google])..providerError = AuthErrorCode.cancelled;
      await _pump(tester, start: _confirm, repo: repo, auth: auth);
      await _hold(tester, 'transfer-hold');
      expect(find.byKey(const Key('reauth-password')), findsNothing);
      await _tap(tester, 'reauth-google');
      expect(find.byKey(const Key('reauth-error')), findsNothing);
      expect(repo.transfers, 1);
      auth.providerError = null;
      await _tap(tester, 'reauth-google');
      expect(auth.providersUsed, [AuthProviderKind.google, AuthProviderKind.google]);
      expect(repo.transfers, 2);
    });

    testWidgets('tài khoản chỉ Apple trên máy không có Apple: chỉ dẫn sang thiết bị khác', (tester) async {
      await _pump(tester, start: _confirm, repo: _Repo(1), auth: _Auth(const []));
      await _hold(tester, 'transfer-hold');
      expect(find.byKey(const Key('reauth-apple-device')), findsOneWidget);
      expect(find.byKey(const Key('reauth-password')), findsNothing);
    });

    testWidgets('không có tài khoản thật: chỉ báo lỗi như cũ, không mở bảng', (tester) async {
      await _pump(tester, start: _confirm, repo: _Repo(1));
      await _hold(tester, 'transfer-hold');
      expect(find.byKey(_sheet), findsNothing);
      expect(find.byKey(const Key('danger-error')), findsOneWidget);
    });
  });

  group('hẹn xóa không gian', () {
    Future<String> typeName(WidgetTester tester, ProviderContainer c) async {
      final name = c.read(currentWorkspaceProvider)!.name;
      await tester.enterText(find.byKey(const Key('delete-name-field')), name);
      await tester.pump();
      return name;
    }

    testWidgets('xác minh xong thì hẹn xóa ngay bằng tên đã gõ', (tester) async {
      final repo = _Repo(1), auth = _Auth([AuthProviderKind.apple]);
      final c = await _pump(tester, start: '/settings/workspace/delete', repo: repo, auth: auth);
      await typeName(tester, c);
      await _hold(tester, 'delete-confirm');
      await _tap(tester, 'reauth-apple');
      expect(repo.deletes, 2);
      expect(find.byKey(const Key('delete-done')), findsOneWidget);
    });

    testWidgets('hủy: giữ nguyên tên đã gõ, không xóa', (tester) async {
      final repo = _Repo(1), auth = _Auth([AuthProviderKind.password]);
      final c = await _pump(tester, start: '/settings/workspace/delete', repo: repo, auth: auth);
      final name = await typeName(tester, c);
      await _hold(tester, 'delete-confirm');
      await _tap(tester, 'reauth-cancel');
      expect(repo.deletes, 1);
      expect(find.byKey(const Key('delete-done')), findsNothing);
      expect(tester.widget<TextField>(find.byKey(const Key('delete-name-field'))).controller!.text, name);
    });
  });

  for (final (locale, title) in [('vi', 'Xác minh lại để tiếp tục'), ('en', 'Verify it’s you to continue'), ('ja', '続けるには本人確認が必要です')]) {
    testWidgets('bảng xác minh đúng ngôn ngữ $locale, chữ 200% tối không tràn', (tester) async {
      await _pump(tester, start: _confirm, repo: _Repo(1), auth: _Auth([AuthProviderKind.password, AuthProviderKind.google]), locale: Locale(locale), scale: 2, dark: true);
      await _hold(tester, 'transfer-hold');
      expect(find.text(title), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
