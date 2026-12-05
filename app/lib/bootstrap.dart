import 'package:flutter/foundation.dart' show kDebugMode;
import 'data/providers/privacy_center_providers.dart';
import 'package:flutter/material.dart';
import 'core/widgets/app_lock_gate.dart';
import 'core/widgets/text_scale_scope.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/env/app_env.dart';
import 'core/models/workspace_role.dart';
import 'core/router/app_router.dart';
import 'core/state/app_state.dart';
import 'core/state/prefs.dart';
import 'core/theme/app_theme.dart';

/// Điểm vào chung của mọi flavor (`main.dart`, `main_dev.dart`, `main_staging.dart`, `main_prod.dart`).
Future<void> bootstrap(AppEnv env) async {
  WidgetsFlutterBinding.ensureInitialized();
  // TODO(M0): Firebase.initializeApp(options theo env) sau khi chủ dự án gửi firebase_options.
  // Nạp tùy chọn giao diện/ngôn ngữ trước runApp để khung đầu tiên đã đúng.
  final prefs = await SharedPreferences.getInstance();
  runApp(ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      appEnvProvider.overrideWithValue(env),
      // Debug tự nâng lên chủ sở hữu để thử mọi nút; release dùng vai trò thật (mặc định ít quyền nhất).
      if (kDebugMode) currentRoleProvider.overrideWith(_DebugOwner.new),
    ],
    child: const BestNoteApp(),
  ));
}

class _DebugOwner extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

class BestNoteApp extends ConsumerWidget {
  const BestNoteApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final env = ref.watch(appEnvProvider);
    ref.watch(remoteFlagsBootProvider); // tải cờ tính năng từ xa một lần khi mở app
    return MaterialApp.router(
      title: env.appName,
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: ref.watch(themeModeProvider),
      // Chỉ áp dụng cho widget của Flutter (lịch chọn ngày, tooltip…) và nhãn lịch; chuỗi của app chờ bước i18n (ARB).
      locale: ref.watch(effectiveLocaleProvider),
      supportedLocales: [for (final c in supportedLanguageCodes) Locale(c)],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: (context, child) => TextScaleScope(child: AppLockGate(child: child ?? const SizedBox.shrink())),
      routerConfig: ref.watch(routerProvider),
    );
  }
}
