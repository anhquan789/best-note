import 'data/providers/export_providers.dart';
import 'data/providers/write_failure_provider.dart';
import 'core/error/write_failure.dart';
import 'package:flutter/foundation.dart' show TargetPlatform, debugPrint, defaultTargetPlatform, kDebugMode, kIsWeb, kReleaseMode;
import 'data/providers/recent_notes_providers.dart';
import 'data/providers/privacy_center_providers.dart';
import 'package:flutter/material.dart';
import 'core/widgets/a11y_scope.dart';
import 'core/widgets/app_shortcuts.dart';
import 'core/widgets/day_watcher.dart';
import 'core/widgets/trash_auto_purge.dart';
import 'core/widgets/app_lock_gate.dart';
import 'core/widgets/database_gate.dart';
import 'core/widgets/text_scale_scope.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:shared_preferences/shared_preferences.dart';

import 'core/env/app_env.dart';
import 'core/error/global_errors.dart';
import 'core/models/workspace_role.dart';
import 'core/router/app_router.dart';
import 'core/state/app_state.dart';
import 'core/state/prefs.dart';
import 'core/theme/app_theme.dart';
import 'l10n/app_localizations.dart';
import 'data/errors/crash_reporter.dart';
import 'data/errors/error_log.dart';
import 'data/errors/redact_route.dart';
import 'data/auth/apple_provider_sign_in.dart';
import 'data/auth/google_config.dart';
import 'data/auth/google_provider_sign_in.dart';
import 'data/auth/plugin_apple_sign_in_client.dart';
import 'data/auth/plugin_google_sign_in_client.dart';
import 'data/auth/provider_sign_in.dart' show ProviderSignIn;
import 'data/repositories/auth_repository.dart' show AuthProviderKind;
import 'data/firebase/firebase_init.dart';
import 'data/providers/analytics_providers.dart';
import 'data/providers/auth_providers.dart' show LocalModeRoleNotifier, authControllerProvider, firebaseInitErrorProvider, firebaseReadyProvider, providerSignInsProvider;
import 'data/providers/database_providers.dart' show dataModeOverrides, dbOnDiskProvider;
import 'data/providers/cloud_workspace_providers.dart' show cloudAdminUidProvider, profileNameRetryProvider;
import 'data/sync/sync_coordinator.dart' show describeSyncError;
import 'data/providers/error_providers.dart';
import 'data/providers/account_deletion_providers.dart' show accountDeletionResumeProvider;
import 'data/providers/sync_providers.dart' show syncBootProvider;
import 'data/providers/workspace_guard_providers.dart';
import 'core/widgets/workspace_notice_host.dart';
import 'data/providers/reminder_providers.dart' show reminderAutoSyncProvider;
import 'data/providers/app_link_providers.dart';
import 'data/providers/reminder_tap_providers.dart';
import 'l10n/formats.dart';
import 'package:path_provider/path_provider.dart' show getApplicationDocumentsDirectory;
import 'data/storage/local_file_picker.dart' show attachmentsStoreDir;
import 'data/storage/orphan_attachment_sweeper.dart';

/// Điểm vào chung của mọi flavor (`main.dart`, `main_dev.dart`, `main_staging.dart`, `main_prod.dart`).
Future<void> bootstrap(AppEnv env) async {
  // Mọi thứ chạy trong một vùng bảo vệ: lỗi chưa bắt vào nhật ký cục bộ (không nội dung người dùng) thay vì làm sập app.
  void Function(Object) onWriteFailure = (_) {}; // nối vào giao diện sau khi có container (Q356)
  CrashReporter reporter = AnnouncingReporter(LocalCrashReporter(log: ErrorLog(), now: DateTime.now), (e) => onWriteFailure(e));
  await runGuarded(reporter, () async {
    WidgetsFlutterBinding.ensureInitialized();
    // Firebase theo flavor; lỗi hoặc thiếu cấu hình (prod) thì app vẫn chạy ngoại tuyến.
    String? firebaseInitError;
    final firebaseReady = await initFirebase(env, onError: (e, s) {
      reporter.record(ErrorSource.platform, e, s);
      // Console (đầy đủ) + Trung tâm đồng bộ: nói rõ vì sao chưa có tài khoản thật thay vì thông báo chung.
      firebaseInitError = describeSyncError(e);
      if (!kReleaseMode) debugPrint('[initFirebase] ${env.flavor.name}: Firebase init failed: ${describeSyncError(e, redact: false)}\n$s');
    });
    if (!firebaseReady && firebaseInitError == null && !env.isProd && !kReleaseMode) {
      debugPrint('[initFirebase] ${env.flavor.name}: no Firebase options for this flavor');
    }
    // Nạp tùy chọn giao diện/ngôn ngữ trước runApp để khung đầu tiên đã đúng.
    final prefs = await SharedPreferences.getInstance();
    await initFormats();
    final log = ErrorLog.fromJson(prefs.getString(_errorLogKey));
    late final ProviderContainer container;
    reporter = AnnouncingReporter(
      LocalCrashReporter(
        log: log,
        now: DateTime.now,
        currentScreen: () => redactRoute(container.read(routerProvider).routerDelegate.currentConfiguration.uri.toString()),
        onChanged: (l) => prefs.setString(_errorLogKey, l.toJson()),
      ),
      (e) => onWriteFailure(e),
    );
    installGlobalErrorHandling(reporter);
    container = ProviderContainer(overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      appEnvProvider.overrideWithValue(env),
      firebaseReadyProvider.overrideWithValue(firebaseReady), // đăng nhập thật chỉ khi Firebase khởi tạo được (dev/staging)
      firebaseInitErrorProvider.overrideWithValue(firebaseInitError),
      if (firebaseReady) providerSignInsProvider.overrideWithValue(_providerSignIns(env)),
      // Dev/staging dùng dữ liệu thật (Drift + outbox + đồng bộ) kể cả ở debug; bản giả chỉ khi --dart-define=FAKE_DATA=true.
      ...dataModeOverrides(env),
      errorLogProvider.overrideWithValue(log),
      crashReporterProvider.overrideWithValue(reporter),
      // Debug tự nâng lên chủ sở hữu để thử mọi nút; release dùng vai trò thật (mặc định ít quyền nhất).
      bootRoleOverride(),
    ]);
    onWriteFailure = (e) => container.read(writeFailureProvider.notifier).report(e);
    // Đọc múi giờ máy trước khung đầu tiên để giờ không nhảy sau khi mở.
    await container.read(deviceTzProvider.notifier).refreshForBoot();
    runApp(UncontrolledProviderScope(container: container, child: const BestNoteApp()));
    // Dọn một lần tệp đính kèm mồ côi (Q232), hẹn sau khi mở app để không làm chậm khung đầu. Chỉ khi dùng dữ liệu thật trên đĩa.
    if (container.read(dbOnDiskProvider)) {
      final docs = await getApplicationDocumentsDirectory();
      scheduleOrphanSweep(prefs, () async => OrphanAttachmentSweeper(docsDir: docs, storeDir: await attachmentsStoreDir()).sweep());
    }
  });
}

/// Vai trò lúc khởi động: debug tự nâng lên chủ sở hữu để thử mọi nút; release dùng [LocalModeRoleNotifier] (chủ sở hữu khi chạy
/// cục bộ, ít quyền nhất khi có đăng nhập thật tới khi nối vai trò thành viên). Tách riêng để test smoke dùng đúng cách nối này.
Override bootRoleOverride({bool debug = kDebugMode}) => debug ? currentRoleProvider.overrideWith(_DebugOwner.new) : currentRoleProvider.overrideWith(LocalModeRoleNotifier.new);

const _errorLogKey = 'pref.errorLog';

class _DebugOwner extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() {
    ref.watch(cloudAdminUidProvider); // như bản release: đổi tài khoản thì bỏ vai của không gian chung
    return WorkspaceRole.owner;
  }
}

class BestNoteApp extends ConsumerWidget {
  const BestNoteApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final env = ref.watch(appEnvProvider);
    ref.watch(remoteFlagsBootProvider); // tải cờ tính năng từ xa một lần khi mở app
    ref.watch(authControllerProvider); // khôi phục phiên có sẵn (cục bộ) khi mở lại app
    ref.watch(reminderAutoSyncProvider); // lịch/việc đổi → lập lại lịch nhắc của hệ điều hành
    ref.watch(accountDeletionResumeProvider); // xóa tài khoản dở dang lần trước thì chạy tiếp (chỉ khi máy này có dấu)
    ref.watch(profileNameRetryProvider); // tên hồ sơ đổi lúc ngoại tuyến: đẩy lại khi mở app hoặc có mạng
    ref.watch(workspaceGuardProvider); // bị đuổi/không gian bị xóa khi đang mở: về không gian cá nhân có thông báo
    ref.watch(syncBootProvider); // đồng bộ chỉ chạy khi đủ điều kiện (đăng nhập thật + đã đồng ý + đã bật)
    ref.watch(appLinkBootProvider); // liên kết mời (scheme riêng) → màn xem trước /join/<mã> (chỉ release)
    ref.watch(reminderTapBootProvider); // chạm thông báo nhắc → mở đúng màn (chỉ release)
    ref.watch(recentNotesCleanupProvider); // đăng xuất thì xóa danh sách "Mở gần đây"
    ref.watch(exportCleanupProvider); // mở app, đăng xuất: xóa tệp xuất còn sót trong thư mục tạm
    ref.watch(analyticsBootProvider); // đo lường: chỉ ghi khi đã đồng ý (xem AnalyticsSink)
    final highContrast = ref.watch(highContrastProvider);
    return MaterialApp.router(
      title: env.appName,
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light, highContrast: highContrast),
      darkTheme: buildTheme(Brightness.dark, highContrast: highContrast),
      // Hệ điều hành bật "tăng tương phản" thì dùng hai bộ này dù công tắc trong app tắt.
      highContrastTheme: buildTheme(Brightness.light, highContrast: true),
      highContrastDarkTheme: buildTheme(Brightness.dark, highContrast: true),
      themeMode: ref.watch(themeModeProvider),
      // Chuỗi của app nằm trong ARB (lib/l10n); các nhóm chưa di chuyển vẫn là tiếng Việt cho tới các lát i18n sau.
      locale: ref.watch(effectiveLocaleProvider),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
      builder: (context, child) => DayWatcher(child: TrashAutoPurge(child: AppShortcutsHost(router: () => ref.read(routerProvider), child: A11yScope(child: TextScaleScope(child: AppLockGate(child: DatabaseGate(onImport: () => ref.read(routerProvider).go('/settings/import'), child: WorkspaceNoticeHost(child: child ?? const SizedBox.shrink())))))))),
      routerConfig: ref.watch(routerProvider),
    );
  }
}


/// Ghi đè Web client ID lúc build (tùy chọn): `--dart-define=GOOGLE_SERVER_CLIENT_ID=...`. Mặc định theo flavor ở `google_config.dart`.
const _googleServerClientIdOverride = String.fromEnvironment('GOOGLE_SERVER_CLIENT_ID');

/// Cổng nhà cung cấp thật. Google: cấu hình theo flavor (iosClientId từ firebase_options); Apple: chỉ iOS (nonce), nền tảng khác nút nêu lý do.
Map<AuthProviderKind, ProviderSignIn> _providerSignIns(AppEnv env) {
  final target = kIsWeb
      ? GoogleTarget.other
      : switch (defaultTargetPlatform) {
          TargetPlatform.iOS => GoogleTarget.ios,
          TargetPlatform.android => GoogleTarget.android,
          _ => GoogleTarget.other,
        };
  return {
    AuthProviderKind.google: GoogleProviderSignIn(
      client: PluginGoogleSignInClient(),
      target: target,
      iosClientId: firebaseOptionsFor(env.flavor)?.iosClientId,
      serverClientId: googleServerClientIdFor(env.flavor, override: _googleServerClientIdOverride),
    ),
    AuthProviderKind.apple: AppleProviderSignIn(client: PluginAppleSignInClient(), target: !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS ? AppleTarget.ios : AppleTarget.other),
  };
}
